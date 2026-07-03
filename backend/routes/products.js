const express = require('express');
const db = require('../db');

const router = express.Router();

// GET all products (dengan optional search & filter kategori)
router.get('/', (req, res) => {
  const { search, category_id } = req.query;

  let query = `
    SELECT p.*, c.name as category_name
    FROM products p
    LEFT JOIN categories c ON p.category_id = c.id
    WHERE 1=1
  `;
  const params = [];

  if (search) {
    query += ' AND p.name LIKE ?';
    params.push(`%${search}%`);
  }
  if (category_id) {
    query += ' AND p.category_id = ?';
    params.push(category_id);
  }

  query += ' ORDER BY p.created_at DESC';

  const products = db.prepare(query).all(...params);
  res.json({ success: true, data: products });
});

// GET all categories
router.get('/categories/all', (req, res) => {
  const categories = db.prepare('SELECT * FROM categories ORDER BY name').all();
  res.json({ success: true, data: categories });
});

// GET single product
router.get('/:id', (req, res) => {
  const product = db
    .prepare(`
      SELECT p.*, c.name as category_name
      FROM products p
      LEFT JOIN categories c ON p.category_id = c.id
      WHERE p.id = ?
    `)
    .get(req.params.id);

  if (!product) {
    return res.status(404).json({ success: false, message: 'Produk tidak ditemukan.' });
  }
  res.json({ success: true, data: product });
});

module.exports = router;
