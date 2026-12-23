const express = require('express');
const bcrypt = require('bcryptjs');
const { authenticateToken, requireAdmin } = require('../middleware/auth');
const pool = require('../db');

const router = express.Router();

// Listar todos os usuários (admin)
router.get('/', authenticateToken, requireAdmin, async (req, res) => {
  try {
    const result = await pool.query(
      `SELECT u.id, u.name, u.email, u.role, u.created_at,
              COALESCE(l.status, 'prova') AS status
       FROM users u
       LEFT JOIN licencas l ON l.user_id = u.id AND l.ativa = true
       ORDER BY u.created_at DESC`
    );
    res.json(result.rows);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Erro ao listar usuários' });
  }
});

// Obter usuário logado
router.get('/me', authenticateToken, async (req, res) => {
  try {
    const result = await pool.query(
      `SELECT id, name, email, role, created_at FROM users WHERE id = $1`,
      [req.user.id]
    );
    if (!result.rows.length) return res.status(404).json({ error: 'Usuário não encontrado' });
    res.json(result.rows[0]);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Erro ao obter usuário' });
  }
});

// Atualizar usuário (admin)
router.put('/:id', authenticateToken, requireAdmin, async (req, res) => {
  try {
    const { name, email, role, status } = req.body;
    const updates = [];
    const values = [];

    if (name) { values.push(name); updates.push(`name = $${values.length}`); }
    if (email) { values.push(email); updates.push(`email = $${values.length}`); }
    if (role) { values.push(role); updates.push(`role = $${values.length}`); }

    values.push(req.params.id);
    const result = await pool.query(
      `UPDATE users SET ${updates.join(', ')}, updated_at = NOW()
       WHERE id = $${values.length}
       RETURNING id, name, email, role`,
      values
    );

    if (!result.rows.length) return res.status(404).json({ error: 'Usuário não encontrado' });
    res.json(result.rows[0]);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Erro ao atualizar usuário' });
  }
});

module.exports = router;
