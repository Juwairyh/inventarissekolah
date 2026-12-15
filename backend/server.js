const express = require('express');
const cors = require('cors');
const { DatabaseSync } = require('node:sqlite');

const app = express();
app.use(cors());
app.use(express.json());

// ---------- Database ----------
const db = new DatabaseSync('contacts.db');
db.exec(`
  CREATE TABLE IF NOT EXISTS contacts (
    id         INTEGER PRIMARY KEY AUTOINCREMENT,
    name       TEXT NOT NULL,
    company    TEXT DEFAULT '',
    job_title  TEXT DEFAULT '',
    phone      TEXT DEFAULT '',
    email      TEXT DEFAULT '',
    address    TEXT DEFAULT '',
    website    TEXT DEFAULT '',
    raw_text   TEXT DEFAULT '',
    created_at TEXT DEFAULT CURRENT_TIMESTAMP,
    updated_at TEXT DEFAULT CURRENT_TIMESTAMP
  )
`);

// ---------- Validasi ----------
function validate(body) {
  const errors = [];
  if (!body.name || !body.name.trim()) errors.push('Nama wajib diisi');
  if (body.email && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(body.email))
    errors.push('Format email tidak valid');
  return errors;
}

// ---------- Endpoint ----------

// READ semua (dengan pencarian & pagination)
app.get('/api/contacts', (req, res) => {
  const search = `%${req.query.search || ''}%`;
  const page = Math.max(parseInt(req.query.page) || 1, 1);
  const limit = Math.min(parseInt(req.query.limit) || 20, 100);
  const offset = (page - 1) * limit;

  const data = db.prepare(`
    SELECT * FROM contacts
    WHERE name LIKE ? OR company LIKE ? OR phone LIKE ? OR email LIKE ?
    ORDER BY name ASC LIMIT ? OFFSET ?
  `).all(search, search, search, search, limit, offset);

  res.json({ page, limit, data });
});

// CEK DUPLIKAT (harus di atas /:id)
app.get('/api/contacts/check', (req, res) => {
  const { phone = '', email = '' } = req.query;
  const found = db.prepare(`
    SELECT * FROM contacts
    WHERE (phone != '' AND phone = ?) OR (email != '' AND email = ?)
  `).all(phone, email);
  res.json({ duplicate: found.length > 0, matches: found });
});

// READ satu
app.get('/api/contacts/:id', (req, res) => {
  const row = db.prepare('SELECT * FROM contacts WHERE id = ?').get(req.params.id);
  if (!row) return res.status(404).json({ message: 'Kontak tidak ditemukan' });
  res.json(row);
});

// CREATE
app.post('/api/contacts', (req, res) => {
  const errors = validate(req.body);
  if (errors.length) return res.status(400).json({ message: 'Validasi gagal', errors });

  const b = req.body;
  const info = db.prepare(`
    INSERT INTO contacts (name, company, job_title, phone, email, address, website, raw_text)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?)
  `).run(b.name.trim(), b.company || '', b.job_title || '', b.phone || '',
         b.email || '', b.address || '', b.website || '', b.raw_text || '');

  const created = db.prepare('SELECT * FROM contacts WHERE id = ?')
    .get(Number(info.lastInsertRowid));
  res.status(201).json(created);
});

// UPDATE
app.put('/api/contacts/:id', (req, res) => {
  const errors = validate(req.body);
  if (errors.length) return res.status(400).json({ message: 'Validasi gagal', errors });

  const b = req.body;
  const info = db.prepare(`
    UPDATE contacts SET name=?, company=?, job_title=?, phone=?, email=?,
      address=?, website=?, updated_at=CURRENT_TIMESTAMP
    WHERE id=?
  `).run(b.name.trim(), b.company || '', b.job_title || '', b.phone || '',
         b.email || '', b.address || '', b.website || '', req.params.id);

  if (Number(info.changes) === 0) return res.status(404).json({ message: 'Kontak tidak ditemukan' });
  res.json(db.prepare('SELECT * FROM contacts WHERE id = ?').get(req.params.id));
});

// DELETE
app.delete('/api/contacts/:id', (req, res) => {
  const info = db.prepare('DELETE FROM contacts WHERE id = ?').run(req.params.id);
  if (Number(info.changes) === 0) return res.status(404).json({ message: 'Kontak tidak ditemukan' });
  res.json({ message: 'Kontak dihapus' });
});

const PORT = 3000;
app.listen(3000, '0.0.0.0', () => {
  console.log('Server berjalan di http://0.0.0.0:3000');
});