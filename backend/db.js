const Database = require('better-sqlite3');
const path = require('path');
const bcrypt = require('bcryptjs');

const db = new Database(path.join(__dirname, 'ecommerce.db'));
db.pragma('journal_mode = WAL');
db.pragma('foreign_keys = ON');

// ---------- SCHEMA ----------
db.exec(`
CREATE TABLE IF NOT EXISTS users (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  email TEXT UNIQUE NOT NULL,
  password TEXT NOT NULL,
  phone TEXT,
  address TEXT,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS categories (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS products (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  description TEXT,
  price REAL NOT NULL,
  stock INTEGER NOT NULL DEFAULT 0,
  image_url TEXT,
  category_id INTEGER,
  rating REAL DEFAULT 4.5,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (category_id) REFERENCES categories(id)
);

CREATE TABLE IF NOT EXISTS cart_items (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER NOT NULL,
  product_id INTEGER NOT NULL,
  quantity INTEGER NOT NULL DEFAULT 1,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
  UNIQUE(user_id, product_id)
);

CREATE TABLE IF NOT EXISTS orders (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER NOT NULL,
  total REAL NOT NULL,
  status TEXT NOT NULL DEFAULT 'pending',
  payment_method TEXT NOT NULL,
  shipping_address TEXT NOT NULL,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id)
);

CREATE TABLE IF NOT EXISTS order_items (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  order_id INTEGER NOT NULL,
  product_id INTEGER NOT NULL,
  product_name TEXT NOT NULL,
  price REAL NOT NULL,
  quantity INTEGER NOT NULL,
  FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
  FOREIGN KEY (product_id) REFERENCES products(id)
);
`);

// ---------- SEED DATA (hanya jika kosong) ----------
const productCount = db.prepare('SELECT COUNT(*) as c FROM products').get().c;

if (productCount === 0) {
  const insertCategory = db.prepare('INSERT INTO categories (name) VALUES (?)');
  const categories = ['Elektronik', 'Fashion', 'Makanan & Minuman', 'Perlengkapan Rumah'];
  const catIds = categories.map((c) => insertCategory.run(c).lastInsertRowid);

  const insertProduct = db.prepare(`
    INSERT INTO products (name, description, price, stock, image_url, category_id, rating)
    VALUES (@name, @description, @price, @stock, @image_url, @category_id, @rating)
  `);

  const products = [
    { name: 'Wireless Headphone X1', description: 'Headphone bluetooth dengan noise cancelling, baterai 30 jam.', price: 350000, stock: 25, image_url: 'https://picsum.photos/seed/headphone/400/400', category_id: catIds[0], rating: 4.6 },
    { name: 'Smartwatch Pro 2', description: 'Jam tangan pintar dengan monitor detak jantung dan GPS.', price: 750000, stock: 15, image_url: 'https://picsum.photos/seed/smartwatch/400/400', category_id: catIds[0], rating: 4.8 },
    { name: 'Power Bank 20000mAh', description: 'Fast charging, 2 port USB, kapasitas besar.', price: 220000, stock: 40, image_url: 'https://picsum.photos/seed/powerbank/400/400', category_id: catIds[0], rating: 4.4 },
    { name: 'Kaos Polos Cotton Combed', description: 'Bahan adem, nyaman dipakai harian, banyak warna.', price: 65000, stock: 100, image_url: 'https://picsum.photos/seed/kaos/400/400', category_id: catIds[1], rating: 4.3 },
    { name: 'Jaket Hoodie Unisex', description: 'Hoodie tebal cocok untuk cuaca dingin.', price: 180000, stock: 50, image_url: 'https://picsum.photos/seed/hoodie/400/400', category_id: catIds[1], rating: 4.7 },
    { name: 'Sepatu Sneakers Casual', description: 'Sepatu ringan dan nyaman untuk aktivitas sehari-hari.', price: 320000, stock: 30, image_url: 'https://picsum.photos/seed/sepatu/400/400', category_id: catIds[1], rating: 4.5 },
    { name: 'Kopi Arabica Premium 250g', description: 'Biji kopi pilihan, hasil roasting medium.', price: 85000, stock: 60, image_url: 'https://picsum.photos/seed/kopi/400/400', category_id: catIds[2], rating: 4.9 },
    { name: 'Madu Hutan Asli 500ml', description: 'Madu murni tanpa campuran, langsung dari peternak lebah.', price: 120000, stock: 35, image_url: 'https://picsum.photos/seed/madu/400/400', category_id: catIds[2], rating: 4.8 },
    { name: 'Rice Cooker Mini 1L', description: 'Cocok untuk anak kotak atau kamar kos, hemat listrik.', price: 175000, stock: 20, image_url: 'https://picsum.photos/seed/ricecooker/400/400', category_id: catIds[3], rating: 4.4 },
    { name: 'Set Peralatan Masak Anti Lengket', description: 'Set 5 pcs, coating anti lengket, tahan lama.', price: 260000, stock: 18, image_url: 'https://picsum.photos/seed/panci/400/400', category_id: catIds[3], rating: 4.6 },
  ];

  const insertMany = db.transaction((items) => {
    for (const p of items) insertProduct.run(p);
  });
  insertMany(products);

  // Akun demo: demo@example.com / password123
  const hashed = bcrypt.hashSync('password123', 10);
  db.prepare('INSERT INTO users (name, email, password, phone, address) VALUES (?, ?, ?, ?, ?)')
    .run('User Demo', 'demo@example.com', hashed, '081234567890', 'Jl. Contoh No. 1, Batam');

  console.log('✅ Seed data berhasil dibuat (10 produk, 4 kategori, 1 user demo).');
}

module.exports = db;
