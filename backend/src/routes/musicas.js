const express = require('express');
const { authenticateToken } = require('../middleware/auth');
const pool = require('../db');
const redis = require('../redis/connection');

const router = express.Router();

// Listar músicas (com busca e paginação)
router.get('/', authenticateToken, async (req, res) => {
  try {
    const { q, genero, page = 1, limit = 20 } = req.query;
    const offset = (parseInt(page) - 1) * parseInt(limit);

    let query = 'SELECT * FROM musicas';
    const params = [];
    const conditions = [];

    if (q) {
      conditions.push(`(titulo ILIKE $${params.length + 1} OR artista ILIKE $${params.length + 2})`);
      params.push(`%${q}%`, `%${q}%`);
    }
    if (genero) {
      conditions.push(`genero = $${params.length + 1}`);
      params.push(genero);
    }

    if (conditions.length) {
      query += ' WHERE ' + conditions.join(' AND ');
    }

    query += ` ORDER BY id LIMIT $${params.length + 1} OFFSET $${params.length + 2}`;
    params.push(parseInt(limit), offset);

    const result = await pool.query(query, params);

    res.json({
      musicas: result.rows,
      page: parseInt(page),
      limit: parseInt(limit),
    });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Erro ao buscar músicas' });
  }
});

// Detalhes de uma música
router.get('/:id', authenticateToken, async (req, res) => {
  try {
    const { id } = req.params;
    const result = await pool.query('SELECT * FROM musicas WHERE id = $1', [id]);

    if (!result.rows.length) {
      return res.status(404).json({ error: 'Música não encontrada' });
    }

    res.json(result.rows[0]);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Erro ao buscar música' });
  }
});

// Rankings
router.get('/rankings/top', authenticateToken, async (req, res) => {
  try {
    const { pais = 'brasil', limite = 50 } = req.query;
    const cacheKey = `ranking:${pais}:${limite}`;

    const cached = await redis.get(cacheKey);
    if (cached) {
      return res.json(JSON.parse(cached));
    }

    const result = await pool.query(
      `SELECT m.*, r.posicao, r.pontos
       FROM rankings r
       JOIN musicas m ON m.id = r.musica_id
       WHERE r.pais = $1
       ORDER BY r.posicao ASC
       LIMIT $2`,
      [pais, parseInt(limite)]
    );

    await redis.setex(cacheKey, 300, JSON.stringify(result.rows));
    res.json(result.rows);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Erro ao buscar ranking' });
  }
});

// Gêneros disponíveis
router.get('/generos/lista', authenticateToken, async (req, res) => {
  try {
    const result = await pool.query(
      'SELECT DISTINCT genero FROM musicas ORDER BY genero'
    );
    res.json(result.rows.map(r => r.genero));
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Erro ao buscar gêneros' });
  }
});

module.exports = router;
