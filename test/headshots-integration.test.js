const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { loadEnvironment, saveImage } = require('../src/headshots');

test('MariaDB headshots preserve existing bytes, refresh explicitly and roll back', { skip: process.env.ATP_HEADSHOTS_INTEGRATION !== '1' }, async () => {
	const root = path.resolve(__dirname, '..');
	loadEnvironment(root);
	const mysql = require('../src/mysql');
	mysql.log = () => {};
	mysql.error = () => {};
	try {
		await mysql.connect();
		await mysql.query('CREATE TEMPORARY TABLE players (id VARCHAR(32) PRIMARY KEY)');
		await mysql.query("INSERT INTO players VALUES ('S0AG')");
		await mysql.query(fs.readFileSync(path.join(root, 'database/migrations/021_create_headshots.sql'), 'utf8').replace('CREATE TABLE IF NOT EXISTS', 'CREATE TEMPORARY TABLE'));
		const portrait = fs.readFileSync(path.join(root, 'headshots/S0AG.png'));
		const silhouette = fs.readFileSync(path.join(root, 'headshots/A007.png'));
		assert.equal((await saveImage(mysql, 's0ag', portrait)).changed, true);
		assert.equal((await saveImage(mysql, 'S0AG', silhouette)).changed, false);
		let [row] = await mysql.query('SELECT image, is_placeholder FROM headshots');
		assert.deepEqual(row.image, portrait);
		assert.equal(row.is_placeholder, 0);
		await mysql.query('START TRANSACTION');
		await saveImage(mysql, 'S0AG', silhouette, true);
		[row] = await mysql.query('SELECT image, is_placeholder FROM headshots');
		assert.deepEqual(row.image, silhouette);
		assert.equal(row.is_placeholder, 1);
		await mysql.query('ROLLBACK');
		[row] = await mysql.query('SELECT image, is_placeholder FROM headshots');
		assert.deepEqual(row.image, portrait);
		assert.equal(row.is_placeholder, 0);
	} finally { await mysql.disconnect(); }
});
