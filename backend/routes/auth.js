const express = require('express');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const db = require('../db');
const authMiddleware = require('../middleware/auth');

const router = express.Router();

// REGISTER
router.post('/register', (req, res) => {
  try {
    const { name, email, password, phone, address } = req.body;

    if (!name || !email || !password) {
      return res.status(400).json({ success: false, message: 'Nama, email, dan password wajib diisi.' });
    }
    if (password.length < 6) {
      return res.status(400).json({ success: false, message: 'Password minimal 6 karakter.' });
    }

    const existing = db.prepare('SELECT id FROM users WHERE email = ?').get(email);
    if (existing) {
      return res.status(409).json({ success: false, message: 'Email sudah terdaftar.' });
    }

    const hashed = bcrypt.hashSync(password, 10);
    const result = db
      .prepare('INSERT INTO users (name, email, password, phone, address) VALUES (?, ?, ?, ?, ?)')
      .run(name, email, hashed, phone || null, address || null);

    const user = db.prepare('SELECT id, name, email, phone, address FROM users WHERE id = ?').get(result.lastInsertRowid);
    const token = jwt.sign({ userId: user.id }, process.env.JWT_SECRET, { expiresIn: process.env.JWT_EXPIRES_IN });

    res.status(201).json({ success: true, message: 'Registrasi berhasil.', data: { user, token } });
  } catch (err) {
    console.error(err);
    res.status(500).json({ success: false, message: 'Terjadi kesalahan server.' });
  }
});

// LOGIN
router.post('/login', (req, res) => {
  try {
    const { email, password } = req.body;
    if (!email || !password) {
      return res.status(400).json({ success: false, message: 'Email dan password wajib diisi.' });
    }

    const user = db.prepare('SELECT * FROM users WHERE email = ?').get(email);
    if (!user) {
      return res.status(401).json({ success: false, message: 'Email atau password salah.' });
    }

    const match = bcrypt.compareSync(password, user.password);
    if (!match) {
      return res.status(401).json({ success: false, message: 'Email atau password salah.' });
    }

    const token = jwt.sign({ userId: user.id }, process.env.JWT_SECRET, { expiresIn: process.env.JWT_EXPIRES_IN });
    delete user.password;

    res.json({ success: true, message: 'Login berhasil.', data: { user, token } });
  } catch (err) {
    console.error(err);
    res.status(500).json({ success: false, message: 'Terjadi kesalahan server.' });
  }
});

// GET PROFILE (protected)
router.get('/profile', authMiddleware, (req, res) => {
  const user = db.prepare('SELECT id, name, email, phone, address FROM users WHERE id = ?').get(req.userId);
  if (!user) return res.status(404).json({ success: false, message: 'User tidak ditemukan.' });
  res.json({ success: true, data: user });
});

// UPDATE PROFILE (protected)
router.put('/profile', authMiddleware, (req, res) => {
  const { name, phone, address } = req.body;
  db.prepare('UPDATE users SET name = COALESCE(?, name), phone = COALESCE(?, phone), address = COALESCE(?, address) WHERE id = ?')
    .run(name, phone, address, req.userId);
  const user = db.prepare('SELECT id, name, email, phone, address FROM users WHERE id = ?').get(req.userId);
  res.json({ success: true, message: 'Profil berhasil diperbarui.', data: user });
});

module.exports = router;
