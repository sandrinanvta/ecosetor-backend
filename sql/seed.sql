INSERT INTO roles (name, description) VALUES
 ('admin','Mengelola seluruh sistem, harga sampah, dan laporan'),
 ('pengurus','Memverifikasi dan menimbang setoran nasabah'),
 ('nasabah','Warga yang menyetor sampah dan menabung saldo');

INSERT INTO users (role_id, full_name, email, password, phone, address) VALUES
 (1,'Admin Ecosetor','admin@ecosetor.id','$2b$10$hashdummyadmin','081200000001','Balai Desa Sukamaju'),
 (2,'Budi Santoso','budi@ecosetor.id','$2b$10$hashdummybudi','081200000002','RT 02 RW 01'),
 (3,'Siti Aminah','siti@mail.com','$2b$10$hashdummysiti','081200000003','RT 01 RW 02'),
 (3,'Agus Pratama','agus@mail.com','$2b$10$hashdummyagus','081200000004','RT 03 RW 02');

INSERT INTO wallets (user_id, balance) VALUES (3, 26500), (4, 0);

INSERT INTO waste_categories (name, description) VALUES
 ('Plastik','Sampah plastik anorganik'),
 ('Kertas','Kertas dan kardus'),
 ('Logam','Kaleng dan besi'),
 ('Kaca','Botol dan pecahan kaca');

INSERT INTO waste_types (category_id, name, price_per_kg) VALUES
 (1,'Botol PET Bening',4000),
 (1,'Gelas Plastik',3000),
 (2,'Kardus',2000),
 (2,'Kertas HVS',2500),
 (3,'Kaleng Aluminium',12000),
 (4,'Botol Kaca',1000);

INSERT INTO collection_points (name, address, latitude, longitude, open_hours, pengurus_id) VALUES
 ('Bank Sampah Sukamaju','Jl. Mawar No. 5, Desa Sukamaju',-6.917464,107.619123,'Sen-Sab 08.00-15.00',2);

INSERT INTO deposits (nasabah_id, pengurus_id, collection_point_id, method, status, total_amount) VALUES
 (3,2,1,'antar','selesai',26500);

INSERT INTO deposit_items (deposit_id, waste_type_id, weight_kg, price_per_kg, subtotal) VALUES
 (1,1,5,4000,20000),
 (1,3,2,2000,4000),
 (1,6,2.5,1000,2500);

INSERT INTO withdrawals (wallet_id, approved_by, amount, method, status) VALUES
 (1,2,10000,'tunai','disetujui');
