const express = require('express');
const { authenticateToken } = require('../middleware/auth');
const pool = require('../db');

const router = express.Router();

// Verificar status da licença do usuário
router.get('/status', authenticateToken, async (req, res) => {
  try {
    const userId = req.user.id;
    const result = await pool.query(
      `SELECT l.*, u.email, u.name
       FROM licencas l
       JOIN users u ON u.id = l.user_id
       WHERE l.user_id = $1 AND l.ativa = true
       ORDER BY l.created_at DESC
       LIMIT 1`,
      [userId]
    );

    if (!result.rows.length) {
      return res.json({ ativa: false, mensagem: 'Nenhuma licença ativa' });
    }

    res.json({ ativa: true, ...result.rows[0] });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Erro ao verificar licença' });
  }
});

// Ativar licença por código
router.post('/ativar', authenticateToken, async (req, res) => {
  try {
    const { codigo } = req.body;
    const userId = req.user.id;

    if (!codigo) {
      return res.status(400).json({ error: 'Código de ativação é obrigatório' });
    }

    const result = await pool.query(
      `SELECT * FROM codigos_licenca
       WHERE codigo = $1 AND usado = false AND expira_em > NOW()`,
      [codigo]
    );

    if (!result.rows.length) {
      return res.status(404).json({ error: 'Código inválido ou já utilizado' });
    }

    const codigoRow = result.rows[0];

    await pool.query(
      `INSERT INTO licencas (user_id, codigo_id, tipo, expira_em, ativa)
       VALUES ($1, $2, $3, $4, true)`,
      [userId, codigoRow.id, codigoRow.tipo, codigoRow.expira_em]
    );

    await pool.query(
      'UPDATE codigos_licenca SET usado = true WHERE id = $1',
      [codigoRow.id]
    );

    res.json({ mensagem: 'Licença ativada com sucesso', tipo: codigoRow.tipo });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Erro ao ativar licença' });
  }
});

// Gerar código de licença (admin)
router.post('/gerar-codigo', authenticateToken, async (req, res) => {
  try {
    const { tipo, expira_em } = req.body;

    const codigo = Math.random().toString(36).substring(2, 10).toUpperCase();

    const result = await pool.query(
      `INSERT INTO codigos_licenca (codigo, tipo, expira_em)
       VALUES ($1, $2, $3) RETURNING *`,
      [codigo, tipo || 'vitalicia', expira_em || null]
    );

    res.status(201).json(result.rows[0]);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Erro ao gerar código' });
  }
});

module.exports = router;
