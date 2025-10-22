-- ==========================================================
-- BAGIAN 1: SKEMA & TABEL ORIGINAL 
-- ==========================================================
CREATE SCHEMA SALAM;

-- Membuat tabel mahasiswas
CREATE TABLE SALAM.mahasiswas (
    id_mahasiswa SERIAL PRIMARY KEY,
    nim VARCHAR(10) NOT NULL UNIQUE,  -- UNIQUE Constraint
    nama VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE,       -- UNIQUE Constraint
    semester INT NOT NULL CHECK (semester > 0 AND semester <= 14) -- CHECK Constraint
);

-- ==========================================================
-- BAGIAN 2: TABEL FITUR BARU 
-- ==========================================================

-- Tabel Mata Kuliah (Untuk fitur Absensi)
CREATE TABLE SALAM.mata_kuliah (
    kode_mk VARCHAR(10) PRIMARY KEY,
    nama_mk VARCHAR(100) NOT NULL,
    sks INT NOT NULL CHECK (sks > 0)
);

-- Tabel Absensi
-- Tabel Mata Kuliah (Untuk fitur Absensi)
CREATE TABLE SALAM.mata_kuliah (
    kode_mk VARCHAR(10) PRIMARY KEY,
    nama_mk VARCHAR(100) NOT NULL,
    sks INT NOT NULL CHECK (sks > 0)
);

CREATE TABLE SALAM.absensi (
    id_absensi SERIAL PRIMARY KEY,
    id_mahasiswa INT NOT NULL REFERENCES SALAM.mahasiswas(id_mahasiswa),
    kode_mk VARCHAR(10) NOT NULL REFERENCES SALAM.mata_kuliah(kode_mk),
    tgl_absensi DATE NOT NULL DEFAULT CURRENT_DATE,
    status VARCHAR(10) NOT NULL CHECK (status IN ('Hadir', 'Izin', 'Sakit', 'Alpha'))
);

-- Tabel Transaksi UKT
CREATE TABLE SALAM.transaksi_ukt (
    id_transaksi SERIAL PRIMARY KEY,
    id_mahasiswa INT NOT NULL REFERENCES SALAM.mahasiswas(id_mahasiswa),
    semester_ukt INT NOT NULL,
    jumlah_bayar NUMERIC(10, 2) NOT NULL CHECK (jumlah_bayar > 0),
    tgl_bayar TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status_bayar VARCHAR(20) NOT NULL CHECK (status_bayar IN ('Lunas', 'Cicilan', 'Belum Lunas'))
);

-- Tabel Beasiswa (Master data beasiswa)
CREATE TABLE SALAM.beasiswa (
    id_beasiswa SERIAL PRIMARY KEY,
    nama_beasiswa VARCHAR(100) NOT NULL UNIQUE,
    penyelenggara VARCHAR(100)
);

-- Tabel Pendaftaran Beasiswa (Relasi Mahasiswa & Beasiswa)
CREATE TABLE SALAM.pendaftaran_beasiswa (
    id_pendaftaran SERIAL PRIMARY KEY,
    id_mahasiswa INT NOT NULL REFERENCES SALAM.mahasiswas(id_mahasiswa),
    id_beasiswa INT NOT NULL REFERENCES SALAM.beasiswa(id_beasiswa),
    tgl_daftar DATE NOT NULL DEFAULT CURRENT_DATE,
    status_pendaftaran VARCHAR(20) NOT NULL CHECK (status_pendaftaran IN ('Pending', 'Review', 'Diterima', 'Ditolak')),
    -- Constraint agar 1 mahasiswa hanya bisa daftar 1 beasiswa 1x
    UNIQUE (id_mahasiswa, id_beasiswa) 
);


-- ==========================================================
-- BAGIAN 3: USER ROLES & HAK AKSES
-- ==========================================================

-- 1. Buat Roles / Users baru
CREATE ROLE backend_dev WITH LOGIN PASSWORD 'pass123';
CREATE ROLE bi_dev WITH LOGIN PASSWORD 'pass123';
CREATE ROLE data_engineer WITH LOGIN PASSWORD 'pass123';

-- 2. Beri hak akses dasar pada SKEMA
GRANT USAGE ON SCHEMA SALAM TO backend_dev;
GRANT USAGE ON SCHEMA SALAM TO bi_dev;
GRANT ALL ON SCHEMA SALAM TO data_engineer; -- Data engineer bisa CREATE object baru

-- 3. Definisikan hak akses untuk SETIAP ROLE

--- (a) backend_dev: CRUD (SELECT, INSERT, UPDATE, DELETE) ---
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA SALAM TO backend_dev;
ALTER DEFAULT PRIVILEGES IN SCHEMA SALAM
   GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO backend_dev;

--- (b) bi_dev: Read-Only (SELECT) ---
GRANT SELECT ON ALL TABLES IN SCHEMA SALAM TO bi_dev;
ALTER DEFAULT PRIVILEGES IN SCHEMA SALAM
   GRANT SELECT ON TABLES TO bi_dev;

--- (c) data_engineer: Full Access ---
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA SALAM TO data_engineer;
ALTER DEFAULT PRIVILEGES IN SCHEMA SALAM
   GRANT ALL PRIVILEGES ON TABLES TO data_engineer;

-- Tes 1: Input data valid (HARUS SUKSES)
INSERT INTO SALAM.mahasiswas (nim, nama, email, semester) 
VALUES 
    ('1237050024', 'Suzuki Satria', 'suzuki@gmail.com', 3),
    ('1237050067', 'Burhan Petrik', 'patrick@gmail.com', 7),
    ('1237050069', 'Erna Sucina', 'cina@gmail.com', 9),
    ('1237050156', 'Zulfikar Hartono', 'suharto@gmail.com', 1),
    ('1237050013', 'Viano Sukarno', 'karno@gmail.com', 4);

SELECT * FROM SALAM.mahasiswas;

-- Tes 2: Melanggar UNIQUE constraint (NIM)
-- (HARUS GAGAL: "duplicate key value violates unique constraint 'mahasiswas_nim_key'")
INSERT INTO SALAM.mahasiswas (nim, nama, email, semester) 
VALUES ('101123054', 'Orang Lain', 'oranglain@mail.com', 1);

-- Tes 3: Melanggar UNIQUE constraint (Email)
-- (HARUS GAGAL: "duplicate key value violates unique constraint 'mahasiswas_email_key'")
INSERT INTO SALAM.mahasiswas (nim, nama, email, semester) 
VALUES ('101123055', 'Budi', 'ananda@mail.com', 3);

-- Tes 4: Melanggar CHECK constraint (Semester)
-- (HARUS GAGAL: "violates check constraint 'mahasiswas_semester_check'")
INSERT INTO SALAM.mahasiswas (nim, nama, email, semester) 
VALUES ('101123056', 'Caca', 'caca@mail.com', 15); -- Semester 15 tidak valid

-- data tabel transaksi ukt
INSERT INTO SALAM.transaksi_ukt 
    (id_mahasiswa, semester_ukt, jumlah_bayar, status_bayar)
VALUES
    (1, 5, 5000000.00, 'Lunas'),
    (11, 3, 2500000.00, 'Cicilan'),
    (44, 3, 5000000.00, 'Lunas'),
    (45, 7, 3000000.00, 'Cicilan'),
    (46, 9, 4800000.00, 'Lunas'),
    (47, 1, 5000000.00, 'Lunas'),   
    (48, 4, 5200000.00, 'Belum Lunas');

-- Pura-pura login sebagai bi_dev -> TEST BI DEV
SET ROLE bi_dev;

-- (HARUS SUKSES) - Bisa melihat data mahasiswa
SELECT * FROM SALAM.mahasiswas; 

-- (HARUS SUKSES) - Bisa melihat data UKT (tabel baru)
SELECT * FROM SALAM.transaksi_ukt;

-- (HARUS GAGAL: "permission denied for table transaksi_ukt")
INSERT INTO SALAM.transaksi_ukt (id_mahasiswa, semester_ukt, jumlah_bayar, status_bayar)
VALUES (1, 5, 5000000, 'Lunas');

-- Kembali jadi superuser
RESET ROLE;

-- Beri izin USAGE pada SEMUA sequence yang SUDAH ADA di skema SALAM
GRANT USAGE ON ALL SEQUENCES IN SCHEMA SALAM TO backend_dev;

-- Pastikan role ini juga dapat izin untuk sequence BARU di masa depan
ALTER DEFAULT PRIVILEGES IN SCHEMA SALAM
   GRANT USAGE ON SEQUENCES TO backend_dev;

-- Pura-pura login sebagai backend_dev -> BACKEND_DEV
SET ROLE backend_dev;

-- (HARUS SUKSES) - Bisa menambah data mata kuliah baru
INSERT INTO SALAM.mata_kuliah (kode_mk, nama_mk, sks) VALUES ('IF501', 'Manajemen Proyek', 3);

-- (HARUS SUKSES) - Bisa mengabsen mahasiswa (tabel baru)
INSERT INTO SALAM.absensi (id_mahasiswa, kode_mk, status)
VALUES (1, 'IF501', 'Hadir');

-- (HARUS SUKSES) - Bisa mengupdate data
UPDATE SALAM.absensi SET status = 'Izin' WHERE id_mahasiswa = 1;

-- (HARUS GAGAL: "permission denied for schema SALAM") - Tidak bisa buat tabel baru
CREATE TABLE SALAM.dosen (id_dosen SERIAL PRIMARY KEY, nama_dosen VARCHAR(100));

-- Kembali jadi superuser
RESET ROLE;

-- Pura-pura login sebagai data_engineer -> DATA ENGINEER
SET ROLE data_engineer;

-- (HARUS SUKSES) - Bisa CRUD (sama seperti backend_dev)
INSERT INTO SALAM.mata_kuliah (kode_mk, nama_mk, sks) VALUES ('IF502', 'Data Mining', 3);

-- (HARUS SUKSES) - Bisa membuat tabel baru
CREATE TABLE SALAM.dosen (
    id_dosen SERIAL PRIMARY KEY, 
    nama_dosen VARCHAR(100)
);

-- (HARUS SUKSES) - Bisa menghapus tabel
DROP TABLE SALAM.dosen;

-- Kembali jadi superuser
RESET ROLE;

-- isi table dengan data dummy
-- tabel absensi
INSERT INTO SALAM.absensi (id_mahasiswa, kode_mk, tgl_absensi, status)
VALUES
    (1, 'IF502', CURRENT_DATE, 'Hadir'),
    (11, 'IF501', CURRENT_DATE, 'Hadir'),
    (11, 'IF502', CURRENT_DATE, 'Hadir'),
    (44, 'IF501', CURRENT_DATE, 'Alpha'),
    (44, 'IF502', CURRENT_DATE, 'Hadir'),
    (45, 'IF501', CURRENT_DATE - 1, 'Hadir'),
    (45, 'IF502', CURRENT_DATE, 'Hadir'),
    (46, 'IF501', CURRENT_DATE, 'Hadir'),
    (46, 'IF502', CURRENT_DATE - 1, 'Sakit'),
    (47, 'IF501', CURRENT_DATE, 'Hadir'),
    (48, 'IF502', CURRENT_DATE, 'Hadir');
    
-- tabel ukt
select * from SALAM.transaksi_ukt

-- tabel beasiswa
select * from SALAM.beasiswa

INSERT INTO SALAM.beasiswa (nama_beasiswa, penyelenggara)
VALUES
    ('Beasiswa KIP Kuliah', 'Kemendikbud Ristek'),
    ('Beasiswa Bank Indonesia', 'Bank Indonesia'),
    ('Beasiswa Djarum Plus', 'Djarum Foundation'),
    ('Beasiswa Prestasi Akademik UIN', 'UIN Bandung');
-- tabel pendaftaran beasiswa
select * from salam.pendaftaran_beasiswa

INSERT INTO SALAM.pendaftaran_beasiswa 
    (id_mahasiswa, id_beasiswa, tgl_daftar, status_pendaftaran)
VALUES
    (1, 2, CURRENT_DATE - 30, 'Diterima'),
    (11, 1, CURRENT_DATE - 5, 'Pending'),
    (44, 4, CURRENT_DATE - 10, 'Review'),
    (46, 3, CURRENT_DATE - 20, 'Ditolak'),
    (47, 1, CURRENT_DATE - 25, 'Diterima'),
    (48, 4, CURRENT_DATE - 2, 'Pending'),
    (1, 3, CURRENT_DATE - 15, 'Ditolak');

SELECT 
    p.id_pendaftaran,
    m.nama AS nama_mahasiswa,
    b.nama_beasiswa,
    p.tgl_daftar,
    p.status_pendaftaran
FROM 
    SALAM.pendaftaran_beasiswa p
JOIN 
    SALAM.mahasiswas m ON p.id_mahasiswa = m.id_mahasiswa
JOIN 
    SALAM.beasiswa b ON p.id_beasiswa = b.id_beasiswa
ORDER BY 
    m.nama;

-- tabel matkul

select * from SALAM.mata_kuliah;

INSERT INTO SALAM.mata_kuliah (kode_mk, nama_mk, sks)
VALUES
    ('IF101', 'Dasar Pemrograman', 4),
    ('IF102', 'Struktur Data & Algoritma', 4),
    ('IF201', 'Basis Data', 3),
    ('IF202', 'Jaringan Komputer', 3),
    ('IF301', 'Sistem Operasi', 3),
    ('IF302', 'Rekayasa Perangkat Lunak', 3),
    ('IF401', 'Kecerdasan Buatan', 3),
    ('KU100', 'Pendidikan Agama', 2);