const express = require('express');
const router = express.Router();
const { authenticateToken, requireAdmin } = require('../middleware/auth');
const pool = require('../db');
const { fmt } = require('../routes/users'); // fmt is defined in users; export it

// Helper to format dates is inline below
function fmtDate(d) {
  if (!d) return null;
  return d.toISOString ? d.toISOString().split('T')[0] : String(d).slice(0, 10);
}

// GET /api/playoffs
router.get('/', async (req, res, next) => {
  try {
    const result = await pool.query(
      `SELECT p.*,
        (SELECT COUNT(*) FROM plays ps WHERE ps.phase_id = p.id) AS matches_count,
        (SELECT COUNT(*) FROM players pl JOIN plays p2 ON pl.play_id = p2.id WHERE p2.phase_id = p.id) AS players_count
       FROM playoff_phases p
       WHERE p.tournament_id = $1
       ORDER BY p.position ASC`,
      [req.query.tournamentId]
    );
    res.json(result.rows);
  } catch (err) {
    next(err);
  }
});

// GET /api/playoffs/:id
router.get('/:id', async (req, res, next) => {
  try {
    const phase = (await pool.query('SELECT * FROM playoff_phases WHERE id = $1', [req.params.id])).rows[0];
    if (!phase) return res.status(404).json({ error: 'Fase não encontrada' });

    const matches = (await pool.query('SELECT * FROM plays WHERE phase_id = $1 ORDER BY id ASC', [req.params.id])).rows;
    const players = (await pool.query(
      `SELECT pl.* FROM players pl JOIN plays ps ON pl.play_id = ps.id WHERE ps.phase_id = $1`,
      [req.params.id]
    )).rows;

    res.json({ phase, matches, players });
  } catch (err) {
    next(err);
  }
});

// POST /api/playoffs — create new phase (admin)
router.post('/', authenticateToken, requireAdmin, async (req, res, next) => {
  try {
    const { tournamentId, position, name } = req.body;
    if (!tournamentId || position === undefined || position === null) {
      return res.status(400).json({ error: 'tournamentId e position são obrigatórios' });
    }
    const result = await pool.query(
      `INSERT INTO playoff_phases (tournament_id, position, name) VALUES ($1, $2, $3) RETURNING *`,
      [tournamentId, position, name || `Fase ${position}`]
    );
    res.status(201).json(result.rows[0]);
  } catch (err) {
    next(err);
  }
});

// PATCH /api/playoffs/:id — update phase (admin)
router.patch('/:id', authenticateToken, requireAdmin, async (req, res, next) => {
  try {
    const { name, position } = req.body;
    const result = await pool.query(
      `UPDATE playoff_phases SET name = COALESCE($1, name), position = COALESCE($2, position) WHERE id = $1 RETURNING *`,
      [name, position, req.params.id]
    );
    if (!result.rows.length) return res.status(404).json({ error: 'Fase não encontrada' });
    res.json(result.rows[0]);
  } catch (err) {
    next(err);
  }
});

// DELETE /api/playoffs/:id — delete phase (admin)
router.delete('/:id', authenticateToken, requireAdmin, async (req, res, next) => {
  try {
    const result = await pool.query('DELETE FROM playoff_phases WHERE id = $1 RETURNING id', [req.params.id]);
    if (!result.rows.length) return res.status(404).json({ error: 'Fase não encontrada' });
    res.json({ message: 'Fase removida' });
  } catch (err) {
    next(err);
  }
});

module.exports = router;
