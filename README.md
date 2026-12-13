# Ecosetor Backend
REST API + database PostgreSQL untuk Ecosetor (sistem informasi bank sampah desa).

## Menjalankan
1. `createdb ecosetor` lalu `psql -d ecosetor -f sql/schema.sql -f sql/seed.sql`
2. `cp .env.example .env` dan isi kredensial PostgreSQL
3. `npm install` lalu `npm start`

## Endpoint (`/api/waste-types`)
| Method | URL | Fungsi |
|---|---|---|
| GET | /api/waste-types | Semua jenis sampah |
| GET | /api/waste-types/:id | Satu jenis sampah |
| POST | /api/waste-types | Tambah (`category_id`, `name`, `price_per_kg`) |
| PUT | /api/waste-types/:id | Ubah data |
| DELETE | /api/waste-types/:id | Hapus |
