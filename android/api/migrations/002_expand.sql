-- Migrasi untuk database yang sudah punya tabel dojos/athletes/events lama
-- Jalankan: npm run db:migrate

CREATE TABLE IF NOT EXISTS coaches (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  dojo_id TEXT,
  dojo_name TEXT,
  sabuk TEXT,
  sabuk_label TEXT,
  sabuk_color INTEGER,
  spesialisasi TEXT,
  tgl_bergabung TEXT,
  status TEXT DEFAULT 'Aktif',
  avatar_url TEXT,
  profile_json TEXT,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS pengurus (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  dojo_id TEXT,
  dojo_name TEXT,
  jabatan TEXT,
  tgl_masuk TEXT,
  status TEXT DEFAULT 'Aktif',
  avatar_url TEXT,
  profile_json TEXT,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS championship_events (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  venue TEXT,
  tanggal_mulai TEXT,
  tanggal_selesai TEXT,
  status TEXT DEFAULT 'Dijadwalkan',
  registration_deadline TEXT,
  biaya_pendaftaran TEXT DEFAULT 'Rp 350.000',
  kontak_panitia TEXT,
  deskripsi TEXT,
  pendaftaran_dibuka INTEGER DEFAULT 1,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS championship_registrations (
  id TEXT PRIMARY KEY,
  event_id TEXT NOT NULL,
  athlete_id TEXT,
  athlete_name TEXT NOT NULL,
  dojo TEXT,
  kategori TEXT,
  kelas TEXT,
  status TEXT DEFAULT 'Menunggu Pembayaran',
  tanggal_daftar TEXT
);

CREATE TABLE IF NOT EXISTS championship_results (
  id TEXT PRIMARY KEY,
  event_id TEXT NOT NULL,
  athlete_id TEXT,
  athlete_name TEXT NOT NULL,
  dojo TEXT,
  kategori TEXT,
  kelas TEXT,
  peringkat TEXT,
  medali TEXT
);

CREATE TABLE IF NOT EXISTS belt_exam_sessions (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  dojo TEXT,
  tanggal TEXT,
  waktu TEXT,
  pelatih TEXT,
  status TEXT DEFAULT 'Dijadwalkan',
  biaya_ujian TEXT DEFAULT 'Rp 250.000',
  jatuh_tempo_pembayaran TEXT,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS belt_exam_participants (
  id TEXT PRIMARY KEY,
  session_id TEXT NOT NULL,
  athlete_id TEXT,
  athlete_name TEXT NOT NULL,
  dojo TEXT,
  sabuk_awal TEXT,
  sabuk_target TEXT,
  sabuk_awal_color INTEGER,
  sabuk_target_color INTEGER,
  result TEXT DEFAULT 'menunggu',
  kenaikan2_tingkat INTEGER DEFAULT 0,
  nilai_teknik TEXT,
  catatan TEXT
);

CREATE TABLE IF NOT EXISTS schedule_events (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  location TEXT,
  time_label TEXT,
  status TEXT DEFAULT 'Mendatang',
  event_type TEXT DEFAULT 'latihan',
  start_datetime TEXT NOT NULL,
  end_datetime TEXT,
  date_key TEXT,
  attendance TEXT,
  icon_color INTEGER,
  dojo_id TEXT,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS payment_bills (
  id TEXT PRIMARY KEY,
  bill_type TEXT NOT NULL,
  title TEXT NOT NULL,
  subtitle TEXT,
  amount_label TEXT,
  amount_rupiah INTEGER DEFAULT 0,
  due_date_label TEXT,
  due_date TEXT,
  status TEXT DEFAULT 'belumBayar',
  source_id TEXT,
  source_label TEXT,
  athlete_id TEXT,
  athlete_name TEXT,
  dojo TEXT,
  plan_id TEXT,
  billing_period_key TEXT,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS payment_fee_settings (
  bill_type TEXT PRIMARY KEY,
  amount_label TEXT,
  keterangan TEXT,
  updated_at TEXT
);

CREATE TABLE IF NOT EXISTS iuran_plans (
  id TEXT PRIMARY KEY,
  dojo_id TEXT NOT NULL,
  dojo_name TEXT,
  name TEXT NOT NULL,
  target_category TEXT,
  frequency TEXT DEFAULT 'bulanan',
  amount_label TEXT,
  keterangan TEXT,
  auto_generate INTEGER DEFAULT 1,
  is_active INTEGER DEFAULT 1,
  due_day_of_month INTEGER DEFAULT 10,
  created_at TEXT,
  updated_at TEXT
);

CREATE TABLE IF NOT EXISTS parent_children (
  id TEXT PRIMARY KEY,
  athlete_id TEXT,
  name TEXT NOT NULL,
  dojo TEXT,
  belt_label TEXT,
  belt_color INTEGER,
  coach TEXT,
  avatar_url TEXT,
  member_status TEXT DEFAULT 'Aktif',
  stats_json TEXT,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

INSERT OR IGNORE INTO payment_fee_settings (bill_type, amount_label, keterangan, updated_at) VALUES
('iuran', 'Rp 150.000', 'Iuran bulanan per atlet', datetime('now')),
('ujianSabuk', 'Rp 250.000', 'Biaya per peserta ujian kenaikan sabuk', datetime('now')),
('kejuaraan', 'Rp 350.000', 'Biaya pendaftaran per atlet per event', datetime('now')),
('kegiatanLain', 'Rp 125.000', 'Seminar, latihan bersama, dll.', datetime('now'));
