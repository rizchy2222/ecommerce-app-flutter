const express = require('express');
const db = require('../db');
const authMiddleware = require('../middleware/auth');

const router = express.Router();
router.use(authMiddleware); // semua route cart butuh login

// GET isi keranjang
router.get('/', (req, res) => {
  const items = db
    .prepare(`
      SELECT ci.id as cart_item_id, ci.quantity, p.*
      FROM cart_items ci
      JOIN products p ON ci.product_id = p.id
      WHERE ci.user_id = ?
      ORDER BY ci.created_at DESC
    `)
    .all(req.userId);

  const total = items.reduce((sum, item) => sum + item.price * item.quantity, 0);
  res.json({ success: true, data: { items, total } });
});

// POST tambah ke keranjang
router.post('/', (req, res) => {
  const { product_id, quantity } = req.body;
  if (!product_id) {
    return res.status(400).json({ success: false, message: 'product_id wajib diisi.' });
  }
  const qty = quantity && quantity > 0 ? quantity : 1;

  const product = db.prepare('SELECT * FROM products WHERE id = ?').get(product_id);
  if (!product) return res.status(404).json({ success: false, message: 'Produk tidak ditemukan.' });

  const existing = db.prepare('SELECT * FROM cart_items WHERE user_id = ? AND product_id = ?').get(req.userId, product_id);

  if (existing) {
    db.prepare('UPDATE cart_items SET quantity = quantity + ? WHERE id = ?').run(qty, existing.id);
  } else {
    db.prepare('INSERT INTO cart_items (user_id, product_id, quantity) VALUES (?, ?, ?)').run(req.userId, product_id, qty);
  }

  res.status(201).json({ success: true, message: 'Produk ditambahkan ke keranjang.' });
});

// PUT update jumlah item keranjang
router.put('/:cartItemId', (req, res) => {
  const { quantity } = req.body;
  if (!quantity || quantity < 1) {
    return res.status(400).json({ success: false, message: 'quantity harus lebih dari 0.' });
  }

  const item = db.prepare('SELECT * FROM cart_items WHERE id = ? AND user_id = ?').get(req.params.cartItemId, req.userId);
  if (!item) return res.status(404).json({ success: false, message: 'Item keranjang tidak ditemukan.' });

  db.prepare('UPDATE cart_items SET quantity = ? WHERE id = ?').run(quantity, req.params.cartItemId);
  res.json({ success: true, message: 'Jumlah item diperbarui.' });
});

// DELETE hapus item dari keranjang
router.delete('/:cartItemId', (req, res) => {
  const result = db.prepare('DELETE FROM cart_items WHERE id = ? AND user_id = ?').run(req.params.cartItemId, req.userId);
  if (result.changes === 0) {
    return res.status(404).json({ success: false, message: 'Item keranjang tidak ditemukan.' });
  }
  res.json({ success: true, message: 'Item dihapus dari keranjang.' });
});

// DELETE kosongkan keranjang
router.delete('/', (req, res) => {
  db.prepare('DELETE FROM cart_items WHERE user_id = ?').run(req.userId);
  res.json({ success: true, message: 'Keranjang dikosongkan.' });
});

module.exports = router;
