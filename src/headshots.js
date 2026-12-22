const fs = require('node:fs');
const path = require('node:path');
const os = require('node:os');
const crypto = require('node:crypto');

const PLACEHOLDER_SHA256 = 'f217ca7f1b67bad8b3ce58a8eab7cf88f5f249ad6bc3bbcbb99bd67724a74fb3';

// Reuse the existing Node database connection, including on machines that only
// have the private skill configuration installed. Never copy credentials.
function loadEnvironment(root) {
	require('dotenv').config({ path: path.join(root, '.env') });
	if (['HOST', 'USER', 'PASSWORD', 'DATABASE'].every(key => process.env['MYSQL_' + key])) return;
	const filename = process.env.ATP_TENNIS_ENV_FILE || path.join(os.homedir(), '.config/atp-tennis/.env');
	const settings = require('dotenv').parse(fs.readFileSync(filename));
	for (const [target, source] of Object.entries({ HOST: 'HOST', USER: 'USER', PASSWORD: 'PASSWORD', DATABASE: 'NAME', PORT: 'PORT' })) {
		if (settings['DB_' + source]) process.env['MYSQL_' + target] = settings['DB_' + source];
	}
}

function validateImage(image) {
	const signature = Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]);
	if (!Buffer.isBuffer(image) || image.length < 33 || !image.subarray(0, 8).equals(signature) ||
		image.toString('ascii', 12, 16) !== 'IHDR' || image.readUInt32BE(16) === 0 || image.readUInt32BE(20) === 0 || image.length > 16777215) {
		throw new Error('Headshot must be a PNG with valid dimensions and fit MEDIUMBLOB.');
	}
	return crypto.createHash('sha256').update(image).digest('hex') === PLACEHOLDER_SHA256;
}

async function saveImage(mysql, player, image, refresh = false) {
	if (!/^[a-z0-9]+$/i.test(player)) throw new Error('Invalid ATP player ID.');
	const placeholder = validateImage(image);
	const result = await mysql.query({
		sql: `INSERT INTO headshots (player, image, is_placeholder, updated_at)
			SELECT id, ?, ?, UTC_TIMESTAMP() FROM players WHERE id = ?
			${refresh ? '' : 'AND NOT EXISTS (SELECT 1 FROM headshots WHERE player = ?)'}
			ON DUPLICATE KEY UPDATE ${refresh ? 'image = VALUES(image), is_placeholder = VALUES(is_placeholder), updated_at = VALUES(updated_at)' : 'player = VALUES(player)'}`,
		format: [image, Number(placeholder), player.toUpperCase(), ...(refresh ? [] : [player.toUpperCase()])]
	});
	return { changed: result.affectedRows > 0, is_placeholder: placeholder };
}

function createHandler(mysql, log = console.error) {
	return async (request, response) => {
		const id = String(request.params.id || '').trim().replace(/[^a-z0-9]/gi, '').toUpperCase();
		if (!id) return response.status(400).json({ error: 'Player id is required.' });
		try {
			const rows = await mysql.query({ sql: 'SELECT image FROM headshots WHERE player = ?', format: [id] });
			if (!rows.length) return response.status(404).json({ error: 'Player headshot is not available.' });
			response.type('image/png');
			response.setHeader('Content-Disposition', `inline; filename="${id}.png"`);
			response.setHeader('Cache-Control', 'public, max-age=86400');
			return response.send(rows[0].image);
		} catch (error) {
			log('Headshot database read failed.');
			return response.status(500).json({ error: 'Unable to load player headshot.' });
		}
	};
}

module.exports = { loadEnvironment, validateImage, saveImage, createHandler, PLACEHOLDER_SHA256 };
