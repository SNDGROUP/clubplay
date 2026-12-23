const { Pool } = require('pg');

const pool = new Pool({
  host: process.env.DB_HOST || 'localhost',
  port: process.env.DB_PORT || 5432,
  user: process.env.DB_USER || 'spotmusic',
  password: process.env.DB_PASSWORD || 'spotmusic',
  database: process.env.DB_NAME || 'spotmusic',
});

pool.on('connect', () => {
  console.log('Conectado ao PostgreSQL');
});

pool.on('error', (err) => {
  console.error('Erro inesperado no cliente idle do PostgreSQL', err);
  process.exit(-1);
});

module.exports = { pool };
