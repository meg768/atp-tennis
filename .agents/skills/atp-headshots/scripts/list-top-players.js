#!/usr/bin/env node

const fs = require('fs');
const path = require('path');

const repositoryRoot = process.cwd();
const args = process.argv.slice(2);
const refresh = args.includes('--refresh');
const unknownOptions = args.filter(argument => argument.startsWith('--') && argument !== '--refresh');
const countArguments = args.filter(argument => !argument.startsWith('--'));
const count = Number(countArguments[0] ?? 20);

if (unknownOptions.length > 0 || countArguments.length > 1) {
	console.error('Usage: list-top-players.js [count] [--refresh]');
	process.exit(1);
}

if (!Number.isInteger(count) || count < 1 || count > 500) {
	console.error('Count must be an integer between 1 and 500.');
	process.exit(1);
}

if (!fs.existsSync(path.join(repositoryRoot, 'src/mysql.js')) ||
	!fs.existsSync(path.join(repositoryRoot, 'package.json'))) {
	console.error('Run this script from the atp-tennis repository root.');
	process.exit(1);
}

require(path.join(repositoryRoot, 'src/headshots')).loadEnvironment(repositoryRoot);

const mysql = require(path.join(repositoryRoot, 'src/mysql'));
mysql.log = () => {};
mysql.error = () => {};

async function main() {
	let players;
	let stored;

	try {
		await mysql.connect();
		players = await mysql.query({
			sql: `
				SELECT id, name, \`rank\`
				FROM players
				WHERE \`rank\` IS NOT NULL
				ORDER BY \`rank\` ASC, id ASC
				LIMIT ?
			`,
			format: [count]
		});
		stored = await mysql.query('SELECT player FROM headshots');
	} finally {
		await mysql.disconnect();
	}

	if (players.length !== count) {
		throw new Error(`Database returned ${players.length} ranked players; expected ${count}.`);
	}

	const existing = new Set(stored.map(row => String(row.player).toUpperCase()));
	const missingPlayers = players.filter(player => !existing.has(String(player.id).toUpperCase()));
	const selectedPlayers = refresh ? players : missingPlayers;

	console.log(JSON.stringify({
		requestedCount: count,
		refresh,
		skippedExisting: refresh ? 0 : count - missingPlayers.length,
		selectedCount: selectedPlayers.length,
		players: selectedPlayers
	}, null, 2));
}

main().catch(error => {
	console.error(error.message);
	process.exitCode = 1;
});
