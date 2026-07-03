const express = require('express');
const db = require('../db');
const authMiddleware = require('../middleware/auth');

const router = express.Router();
router.use(authMiddleware);

// POST checkout -> membuat order dari isi keranjang (simulasi pembayaran)
router.post('/checkout', (req, res) => {
  const { payment_method, shipping_address } = req.body;

  if (!payment_method || !shipping_address) {
    return res.status(400).json({ success: false, message: 'payment_method dan shipping_address wajib diisi.' });
  }

  const cartItems = db
    .prepare(`
      SELECT ci.quantity, p.id as product_id, p.name, p.price, p.stock
      FROM cart_items ci
      JOIN products p ON ci.product_id = p.id
      WHERE ci.user_id = ?
    `)
    .all(req.userId);

  if (cartItems.length === 0) {
    return res.status(400).json({ success: false, message: 'Keranjang kosong.' });
  }

  // Cek stok
  for (const item of cartItems) {
    if (item.quantity > item.stock) {
      return res.status(400).json({ success: false, message: `Stok "${item.name}" tidak mencukupi.` });
    }
  }

  const total = cartItems.reduce((sum, item) => sum + item.price * item.quantity, 0);

  const createOrder = db.transaction(() => {
    const orderResult = db
      .prepare('INSERT INTO orders (user_id, total, status, payment_method, shipping_address) VALUES (?, ?, ?, ?, ?)')
      .run(req.userId, total, 'paid', payment_method, shipping_address);

    const orderId = orderResult.lastInsertRowid;

    const insertOrderItem = db.prepare(`
      INSERT INTO order_items (order_id, product_id, product_name, price, quantity)
      VALUES (?, ?, ?, ?, ?)
    `);
    const updateStock = db.prepare('UPDATE products SET stock = stock - ? WHERE id = ?');

    for (const item of cartItems) {
      insertOrderItem.run(orderId, item.product_id, item.name, item.price, item.quantity);
      updateStock.run(item.quantity, item.product_id);
    }

    db.prepare('DELETE FROM cart_items WHERE user_id = ?').run(req.userId);

    return orderId;
  });

  try {
    const orderId = createOrder();
    const order = db.prepare('SELECT * FROM orders WHERE id = ?').get(orderId);
    const items = db.prepare('SELECT * FROM order_items WHERE order_id = ?').all(orderId);

    res.status(201).json({
      success: true,
      message: 'Pembayaran berhasil, pesanan dibuat.',
      data: { ...order, items },
    });
  } catch (err) {
    console.error(err);
    res.status(500).json({ success: false, message: 'Gagal memproses pesanan.' });
  }
});

// GET riwayat pesanan user
router.get('/', (req, res) => {
  const orders = db.prepare('SELECT * FROM orders WHERE user_id = ? ORDER BY created_at DESC').all(req.userId);
  const withItems = orders.map((order) => ({
    ...order,
    items: db.prepare('SELECT * FROM order_items WHERE order_id = ?').all(order.id),
  }));
  res.json({ success: true, data: withItems });
});

// GET detail 1 pesanan
router.get('/:id', (req, res) => {
  const order = db.prepare('SELECT * FROM orders WHERE id = ? AND user_id = ?').get(req.params.id, req.userId);
  if (!order) return res.status(404).json({ success: false, message: 'Pesanan tidak ditemukan.' });
  const items = db.prepare('SELECT * FROM order_items WHERE order_id = ?').all(order.id);
  res.json({ success: true, data: { ...order, items } });
});

module.exports = router;
