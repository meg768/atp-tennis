#!/usr/bin/env node
const fs = require('node:fs');
const path = require('node:path');
const root = path.resolve(__dirname, '..');
const { loadEnvironment, saveImage } = require('../src/headshots');
const mysql = require('../src/mysql');

async function main() {
	const args = process.argv.slice(2);
	const refresh = args.includes('--refresh');
	const playerIndex = args.indexOf('--player');
	let player;
	if (playerIndex !== -1) {
		player = args[playerIndex + 1];
		if (!player || player.startsWith('--')) throw new Error('--player requires an ATP ID.');
		args.splice(playerIndex, 2);
	}
	const paths = args.filter(arg => arg !== '--refresh');
	if (paths.some(arg => arg.startsWith('--'))) throw new Error('Usage: import-headshots.js [file|directory ...] [--player ID] [--refresh]');
	if (player && paths.length !== 1) throw new Error('--player requires exactly one image file.');
	if (!paths.length) {
		console.error('Usage: import-headshots.js <file|directory ...> [--player ID] [--refresh]');
		process.exitCode = 1;
		return;
	}
	const files = paths.flatMap(filename =>
		fs.statSync(filename).isDirectory() ? fs.readdirSync(filename).filter(name => /\.png$/i.test(name)).sort().map(name => path.join(filename, name)) : [filename]);
	if (player && files.length !== 1) throw new Error('--player requires exactly one image file.');
	loadEnvironment(root);
	mysql.log = () => {};
	mysql.error = () => {};
	const summary = { imported: 0, skipped: 0, placeholders: 0, failed: [] };
	try {
		await mysql.connect();
		await mysql.query('SELECT player FROM avatar LIMIT 0');
		await mysql.query('START TRANSACTION');
		const players = new Set((await mysql.query('SELECT id FROM players')).map(row => row.id.toUpperCase()));
		for (const filename of files) {
			const id = player || path.basename(filename, path.extname(filename));
			try {
				if (!players.has(id.toUpperCase())) throw new Error('Unknown ATP player ID.');
				const result = await saveImage(mysql, id, fs.readFileSync(filename), refresh);
				if (result.changed) { summary.imported++; if (result.placeholder) summary.placeholders++; }
				else summary.skipped++;
			} catch (error) { summary.failed.push({ player: id, error: 'Image validation or database write failed.' }); }
		}
		if (summary.failed.length) {
			await mysql.query('ROLLBACK');
			summary.rolledBack = true;
			summary.imported = 0;
			summary.placeholders = 0;
			process.exitCode = 1;
		} else await mysql.query('COMMIT');
		console.log(JSON.stringify(summary, null, 2));
	} finally { await mysql.disconnect(); }
}

main().catch(() => { console.error('Headshot import failed; check images, schema and private database configuration.'); process.exitCode = 1; });
