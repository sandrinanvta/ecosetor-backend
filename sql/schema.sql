-- =====================================================
-- ECOSETOR - Sistem Informasi Bank Sampah Desa
-- Database: PostgreSQL
-- =====================================================

DROP TABLE IF EXISTS deposit_items, withdrawals, deposits, collection_points,
  waste_types, waste_categories, wallets, users, roles CASCADE;

-- 1. roles  (admin, pengurus, nasabah)
CREATE TABLE roles (
  id          SERIAL PRIMARY KEY,
  name        VARCHAR(30) NOT NULL UNIQUE,
  description TEXT
);

-- 2. users  (ONE TO MANY: 1 role punya banyak user)
CREATE TABLE users (
  id          SERIAL PRIMARY KEY,
  role_id     INT NOT NULL REFERENCES roles(id),
  full_name   VARCHAR(100) NOT NULL,
  email       VARCHAR(100) NOT NULL UNIQUE,
  password    VARCHAR(255) NOT NULL,
  phone       VARCHAR(20),
  address     TEXT,
  is_active   BOOLEAN NOT NULL DEFAULT TRUE,
  created_at  TIMESTAMP NOT NULL DEFAULT NOW()
);

-- 3. wallets  (ONE TO ONE: 1 user punya tepat 1 dompet saldo)
CREATE TABLE wallets (
  id          SERIAL PRIMARY KEY,
  user_id     INT NOT NULL UNIQUE REFERENCES users(id) ON DELETE CASCADE,
  balance     NUMERIC(14,2) NOT NULL DEFAULT 0 CHECK (balance >= 0),
  updated_at  TIMESTAMP NOT NULL DEFAULT NOW()
);

-- 4. waste_categories  (Plastik, Kertas, Logam, Kaca, ...)
CREATE TABLE waste_categories (
  id          SERIAL PRIMARY KEY,
  name        VARCHAR(50) NOT NULL UNIQUE,
  description TEXT
);

-- 5. waste_types  (ONE TO MANY: 1 kategori punya banyak jenis sampah)
CREATE TABLE waste_types (
  id             SERIAL PRIMARY KEY,
  category_id    INT NOT NULL REFERENCES waste_categories(id),
  name           VARCHAR(100) NOT NULL,
  price_per_kg   NUMERIC(12,2) NOT NULL CHECK (price_per_kg >= 0),
  is_active      BOOLEAN NOT NULL DEFAULT TRUE,
  created_at     TIMESTAMP NOT NULL DEFAULT NOW()
);

-- 6. collection_points  (lokasi bank sampah / titik setor di desa)
CREATE TABLE collection_points (
  id            SERIAL PRIMARY KEY,
  name          VARCHAR(100) NOT NULL,
  address       TEXT NOT NULL,
  latitude      NUMERIC(9,6),
  longitude     NUMERIC(9,6),
  open_hours    VARCHAR(60),
  pengurus_id   INT REFERENCES users(id) ON DELETE SET NULL
);

-- 7. deposits  (transaksi setor sampah)
--    ONE TO MANY: nasabah -> deposits, collection_point -> deposits
CREATE TABLE deposits (
  id                  SERIAL PRIMARY KEY,
  nasabah_id          INT NOT NULL REFERENCES users(id),
  pengurus_id         INT REFERENCES users(id),
  collection_point_id INT REFERENCES collection_points(id),
  method              VARCHAR(10) NOT NULL DEFAULT 'antar' CHECK (method IN ('antar','jemput')),
  status              VARCHAR(15) NOT NULL DEFAULT 'pending'
                      CHECK (status IN ('pending','diverifikasi','selesai','ditolak')),
  total_amount        NUMERIC(14,2) NOT NULL DEFAULT 0,
  created_at          TIMESTAMP NOT NULL DEFAULT NOW()
);

-- 8. deposit_items  (MANY TO MANY: deposits <-> waste_types, tabel pivot)
CREATE TABLE deposit_items (
  deposit_id     INT NOT NULL REFERENCES deposits(id) ON DELETE CASCADE,
  waste_type_id  INT NOT NULL REFERENCES waste_types(id),
  weight_kg      NUMERIC(10,2) NOT NULL CHECK (weight_kg > 0),
  price_per_kg   NUMERIC(12,2) NOT NULL,
  subtotal       NUMERIC(14,2) NOT NULL,
  PRIMARY KEY (deposit_id, waste_type_id)
);

-- 9. withdrawals  (penarikan saldo nasabah)
CREATE TABLE withdrawals (
  id            SERIAL PRIMARY KEY,
  wallet_id     INT NOT NULL REFERENCES wallets(id),
  approved_by   INT REFERENCES users(id),
  amount        NUMERIC(14,2) NOT NULL CHECK (amount > 0),
  method        VARCHAR(20) NOT NULL DEFAULT 'tunai',
  status        VARCHAR(15) NOT NULL DEFAULT 'pending'
                CHECK (status IN ('pending','disetujui','ditolak')),
  created_at    TIMESTAMP NOT NULL DEFAULT NOW()
);
