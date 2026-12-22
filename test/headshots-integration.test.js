const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { loadEnvironment, saveImage } = require('../src/headshots');

test('MariaDB avatar migration preserves images, flags and timestamps; imports preserve, refresh and roll back', { skip: process.env.ATP_HEADSHOTS_INTEGRATION !== '1' }, async () => {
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
		const portrait = fs.readFileSync(path.join(root, 'test/fixtures/avatar/S0AG.png'));
		const silhouette = fs.readFileSync(path.join(root, 'test/fixtures/avatar/A007.png'));
		await mysql.query({sql: "INSERT INTO headshots (player, image, is_placeholder, updated_at) VALUES (?, ?, 0, '2026-12-01 12:34:56')", format: ['S0AG', portrait]});
		await mysql.query(fs.readFileSync(path.join(root, 'database/migrations/022_rename_headshots_to_avatar.sql'), 'utf8'));
		const [migrated] = await mysql.query("SELECT image, placeholder, DATE_FORMAT(`timestamp`, '%Y-%m-%d %H:%i:%s') AS saved_time FROM avatar");
		assert.deepEqual(migrated.image, portrait);
		assert.equal(migrated.placeholder, 0);
		assert.equal(migrated.saved_time, '2026-12-01 12:34:56');
		await mysql.query('DELETE FROM avatar');
		assert.equal((await saveImage(mysql, 's0ag', portrait)).changed, true);
		assert.equal((await saveImage(mysql, 'S0AG', silhouette)).changed, false);
		let [row] = await mysql.query('SELECT image, placeholder FROM avatar');
		assert.deepEqual(row.image, portrait);
		assert.equal(row.placeholder, 0);
		await mysql.query('START TRANSACTION');
		await saveImage(mysql, 'S0AG', silhouette, true);
		[row] = await mysql.query('SELECT image, placeholder FROM avatar');
		assert.deepEqual(row.image, silhouette);
		assert.equal(row.placeholder, 1);
		await mysql.query('ROLLBACK');
		[row] = await mysql.query('SELECT image, placeholder FROM avatar');
		assert.deepEqual(row.image, portrait);
		assert.equal(row.placeholder, 0);
	} finally { await mysql.disconnect(); }
});
