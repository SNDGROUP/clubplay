const express = require('express');
const { authenticateToken } = require('../middleware/auth');
const pool = require('../db');

const router = express.Router();

// Listar playlists do usuário
router.get('/', authenticateToken, async (req, res) => {
  try {
    const userId = req.user.id;
    const result = await pool.query(
      `SELECT p.*,
        (SELECT COUNT(*) FROM playlist_musicas pm WHERE pm.playlist_id = p.id) as total_musicas
       FROM playlists p
       WHERE p.user_id = $1
       ORDER BY p.created_at DESC`,
      [userId]
    );
    res.json(result.rows);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Erro ao buscar playlists' });
  }
});

// Criar playlist
router.post('/', authenticateToken, async (req, res) => {
  try {
    const { nome, descricao } = req.body;
    const userId = req.user.id;

    if (!nome) {
      return res.status(400).json({ error: 'Nome é obrigatório' });
    }

    const result = await pool.query(
      'INSERT INTO playlists (user_id, nome, descricao) VALUES ($1, $2, $3) RETURNING *',
      [userId, nome, descricao || null]
    );
    res.status(201).json(result.rows[0]);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Erro ao criar playlist' });
  }
});

// Obter playlist com músicas
router.get('/:id', authenticateToken, async (req, res) => {
  try {
    const { id } = req.params;
    const playlist = await pool.query(
      'SELECT * FROM playlists WHERE id = $1',
      [id]
    );

    if (!playlist.rows.length) {
      return res.status(404).json({ error: 'Playlist não encontrada' });
    }

    const musicas = await pool.query(
      `SELECT m.* FROM musicas m
       JOIN playlist_musicas pm ON pm.musica_id = m.id
       WHERE pm.playlist_id = $1
       ORDER BY pm.position ASC`,
      [id]
    );

    res.json({ playlist: playlist.rows[0], musicas: musicas.rows });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Erro ao buscar playlist' });
  }
});

// Adicionar música à playlist
router.post('/:id/musicas/:musicaId', authenticateToken, async (req, res) => {
  try {
    const { id, musicaId } = req.params;
    await pool.query(
      'INSERT INTO playlist_musicas (playlist_id, musica_id) VALUES ($1, $2) ON CONFLICT DO NOTHING',
      [id, musicaId]
    );
    res.status(201).json({ message: 'Música adicionada' });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Erro ao adicionar música' });
  }
});

// Remover música da playlist
router.delete('/:id/musicas/:musicaId', authenticateToken, async (req, res) => {
  try {
    const { id, musicaId } = req.params;
    await pool.query(
      'DELETE FROM playlist_musicas WHERE playlist_id = $1 AND musica_id = $2',
      [id, musicaId]
    );
    res.json({ message: 'Música removida' });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Erro ao remover música' });
  }
});

// Atualizar playlist
router.put('/:id', authenticateToken, async (req, res) => {
  try {
    const { id } = req.params;
    const { nome, descricao } = req.body;
    const result = await pool.query(
      'UPDATE playlists SET nome = $1, descricao = $2 WHERE id = $3 RETURNING *',
      [nome, descricao, id]
    );
    if (!result.rows.length) {
      return res.status(404).json({ error: 'Playlist não encontrada' });
    }
    res.json(result.rows[0]);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Erro ao atualizar playlist' });
  }
});

// Excluir playlist
router.delete('/:id', authenticateToken, async (req, res) => {
  try {
    const { id } = req.params;
    await pool.query('DELETE FROM playlists WHERE id = $1', [id]);
    res.json({ message: 'Playlist excluída' });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Erro ao excluir playlist' });
  }
});

module.exports = router;
