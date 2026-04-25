// File: server.js

const express = require('express');
const cors    = require('cors');
const jwt     = require('jsonwebtoken');

// ─── Config ───────────────────────────────────────────────────────────────────
const PORT       = 3000;
const JWT_SECRET = 'pustaka_rahasia';
const JWT_EXPIRY = '24h';

// ─── Mock Data ────────────────────────────────────────────────────────────────
const USERS = [
  { id: 1, username: 'admin', password: 'password123' },
];

const BOOKS = [
  {
    id: 1,
    judul: 'Bumi Manusia',
    penulis: 'Pramoedya Ananta Toer',
    kategori: 'Fiksi',
    url_cover_buku: 'https://upload.wikimedia.org/wikipedia/id/2/29/Bumi_Manusia_sampul_buku.jpg',
  },
  {
    id: 2,
    judul: 'Sapiens',
    penulis: 'Yuval Noah Harari',
    kategori: 'Non-Fiksi',
    url_cover_buku: 'https://upload.wikimedia.org/wikipedia/en/0/06/Sapiens_A_Brief_History_of_Humankind.jpg',
  },
  {
    id: 3,
    judul: 'Laskar Pelangi',
    penulis: 'Andrea Hirata',
    kategori: 'Fiksi',
    url_cover_buku: 'https://upload.wikimedia.org/wikipedia/id/8/8e/Laskar_pelangi_sampul.jpg',
  },
];

// ─── App Setup ────────────────────────────────────────────────────────────────
const app = express();
app.use(cors());
app.use(express.json());

// ─── Middleware: JWT Auth ─────────────────────────────────────────────────────
function authenticateToken(req, res, next) {
  const authHeader = req.headers['authorization'];
  const token      = authHeader?.startsWith('Bearer ') ? authHeader.split(' ')[1] : null;

  if (!token) {
    return res.status(401).json({ message: 'Token tidak ditemukan.' });
  }

  jwt.verify(token, JWT_SECRET, (err, decoded) => {
    if (err) {
      const message = err.name === 'TokenExpiredError'
        ? 'Token sudah kadaluarsa.'
        : 'Token tidak valid.';
      return res.status(403).json({ message });
    }
    req.user = decoded;
    next();
  });
}

// ─── Routes ───────────────────────────────────────────────────────────────────

// POST /v1/login
app.post('/v1/login', (req, res) => {
  const { username, password } = req.body ?? {};

  if (!username || !password) {
    return res.status(400).json({ message: 'Username dan password wajib diisi.' });
  }

  const user = USERS.find(
    (u) => u.username === username && u.password === password
  );

  if (!user) {
    return res.status(401).json({ message: 'Username atau password salah.' });
  }

  const token = jwt.sign(
    { id: user.id, username: user.username },
    JWT_SECRET,
    { expiresIn: JWT_EXPIRY }
  );

  return res.status(200).json({ token });
});

// GET /v1/books  (protected)
app.get('/v1/books', authenticateToken, (req, res) => {
  return res.status(200).json(BOOKS);
});

// 404 fallback
app.use((_req, res) => {
  res.status(404).json({ message: 'Endpoint tidak ditemukan.' });
});

// ─── Start ────────────────────────────────────────────────────────────────────
app.listen(PORT, () => {
  console.log(`✅ Pustaka Mini API berjalan di http://localhost:${PORT}`);
});