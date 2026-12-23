require('dotenv').config();
const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const { pool } = require('./db/connection');
const redis = require('./redis/connection');

const app = express();
const PORT = process.env.PORT || 3000;

// Middlewares
app.use(helmet());
app.use(cors());
app.use(express.json());

// Health check
app.get('/health', (req, res) => {
  res.json({ status: 'ok', timestamp: new Date().toISOString() });
});

// Rotas
app.use('/api/auth', require('./routes/auth'));
app.use('/api/musicas', require('./routes/musicas'));
app.use('/api/playlists', require('./routes/playlists'));
app.use('/api/licenca', require('./routes/licenca'));
app.use('/api/usuario', require('./routes/usuario'));

// Tratamento de erros
app.use((err, req, res, next) => {
  console.error(err.stack);
  res.status(500).json({ error: 'Erro interno do servidor' });
});

// Inicializar banco e subir servidor
async function start() {
  try {
    // Testar conexão com PostgreSQL
    await pool.query('SELECT 1');
    console.log('PostgreSQL conectado com sucesso');

    // Testar conexão com Redis
    await redis.ping();
    console.log('Redis conectado com sucesso');

    app.listen(PORT, () => {
      console.log(`Spot Music API rodando na porta ${PORT}`);
    });
  } catch (err) {
    console.error('Erro ao iniciar servidor:', err);
    process.exit(1);
  }
}

start();

module.exports = app;
