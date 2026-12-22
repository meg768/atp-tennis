const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const express = require('express');
const { validateImage, createHandler } = require('../src/headshots');

test('validates PNG dimensions and identifies the ATP silhouette', () => {
	const portrait = fs.readFileSync(require.resolve('./fixtures/avatar/S0AG.png'));
	assert.equal(validateImage(portrait), false);
	assert.equal(validateImage(fs.readFileSync(require.resolve('./fixtures/avatar/A007.png'))), true);
	assert.throws(() => validateImage(Buffer.from('not PNG')));
	const wrongSize = Buffer.from(portrait);
	wrongSize.writeUInt32BE(0, 16);
	assert.throws(() => validateImage(wrongSize));
});

test('headshot HTTP endpoint serves database bytes, cache headers, 404 and safe errors', async () => {
	const image = fs.readFileSync(require.resolve('./fixtures/avatar/S0AG.png'));
	const mysql = { query: async ({ format }) => {
		if (format[0] === 'ERROR') throw new Error('private database details');
		return format[0] === 'S0AG' ? [{ image }] : [];
	} };
	const app = express();
	app.get('/api/player/:id/headshot', createHandler(mysql, () => {}));
	const server = app.listen(0, '127.0.0.1');
	await new Promise(resolve => server.once('listening', resolve));
	const base = `http://127.0.0.1:${server.address().port}/api/player/`;
	try {
		const response = await fetch(base + 's0ag/headshot');
		assert.equal(response.status, 200);
		assert.match(response.headers.get('content-type'), /image\/png/);
		assert.equal(response.headers.get('cache-control'), 'public, max-age=86400');
		assert.deepEqual(Buffer.from(await response.arrayBuffer()), image);
		assert.equal((await fetch(base + 'missing/headshot')).status, 404);
		assert.equal((await fetch(base + '---/headshot')).status, 400);
		const failed = await fetch(base + 'error/headshot');
		assert.equal(failed.status, 500);
		assert.doesNotMatch(await failed.text(), /private database details/);
	} finally { await new Promise(resolve => server.close(resolve)); }
});
