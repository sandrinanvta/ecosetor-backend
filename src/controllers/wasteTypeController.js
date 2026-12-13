const pool = require('../config/db');

const BASE_QUERY = `
  SELECT wt.id, wt.category_id, wc.name AS category_name, wt.name,
         wt.price_per_kg, wt.is_active, wt.created_at
  FROM waste_types wt
  JOIN waste_categories wc ON wc.id = wt.category_id`;

// GET /api/waste-types
exports.getAll = async (req, res) => {
  try {
    const { rows } = await pool.query(`${BASE_QUERY} ORDER BY wt.id`);
    res.json({ success: true, count: rows.length, data: rows });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

// GET /api/waste-types/:id
exports.getById = async (req, res) => {
  try {
    const { rows } = await pool.query(`${BASE_QUERY} WHERE wt.id = $1`, [req.params.id]);
    if (!rows.length)
      return res.status(404).json({ success: false, message: 'Jenis sampah tidak ditemukan' });
    res.json({ success: true, data: rows[0] });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

// POST /api/waste-types
exports.create = async (req, res) => {
  const { category_id, name, price_per_kg } = req.body;
  if (!category_id || !name || price_per_kg === undefined)
    return res.status(400).json({
      success: false,
      message: 'category_id, name, dan price_per_kg wajib diisi',
    });
  try {
    const { rows } = await pool.query(
      `INSERT INTO waste_types (category_id, name, price_per_kg)
       VALUES ($1, $2, $3) RETURNING *`,
      [category_id, name, price_per_kg]
    );
    res.status(201).json({ success: true, message: 'Jenis sampah berhasil dibuat', data: rows[0] });
  } catch (err) {
    const code = err.code === '23503' ? 400 : 500; // FK violation
    res.status(code).json({ success: false, message: err.message });
  }
};

// PUT /api/waste-types/:id
exports.update = async (req, res) => {
  const { category_id, name, price_per_kg, is_active } = req.body;
  try {
    const { rows } = await pool.query(
      `UPDATE waste_types
       SET category_id  = COALESCE($1, category_id),
           name         = COALESCE($2, name),
           price_per_kg = COALESCE($3, price_per_kg),
           is_active    = COALESCE($4, is_active)
       WHERE id = $5 RETURNING *`,
      [category_id, name, price_per_kg, is_active, req.params.id]
    );
    if (!rows.length)
      return res.status(404).json({ success: false, message: 'Jenis sampah tidak ditemukan' });
    res.json({ success: true, message: 'Jenis sampah berhasil diperbarui', data: rows[0] });
  } catch (err) {
    const code = err.code === '23503' ? 400 : 500;
    res.status(code).json({ success: false, message: err.message });
  }
};

// DELETE /api/waste-types/:id
exports.remove = async (req, res) => {
  try {
    const { rows } = await pool.query('DELETE FROM waste_types WHERE id = $1 RETURNING *', [
      req.params.id,
    ]);
    if (!rows.length)
      return res.status(404).json({ success: false, message: 'Jenis sampah tidak ditemukan' });
    res.json({ success: true, message: 'Jenis sampah berhasil dihapus', data: rows[0] });
  } catch (err) {
    // 23503: masih dipakai di deposit_items
    const code = err.code === '23503' ? 409 : 500;
    const message = err.code === '23503'
      ? 'Jenis sampah masih dipakai pada data setoran, nonaktifkan saja (is_active=false)'
      : err.message;
    res.status(code).json({ success: false, message });
  }
};
