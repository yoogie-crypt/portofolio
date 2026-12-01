-- =====================================================================
--  Portofolio Agung Hidayat — Skema Database (PostgreSQL / Neon)
--  Jalankan seluruh file ini di Neon Console → SQL Editor → Run
--  Aman dijalankan ulang (tidak menghapus data yang sudah ada).
-- =====================================================================

create extension if not exists pgcrypto;

create table if not exists projects (
  id          uuid primary key default gen_random_uuid(),
  title       text not null,
  description text not null default '',
  category    text not null default 'web' check (category in ('web','iot','ai','other')),
  badge       text,
  tags        text[] not null default '{}',
  image_url   text,
  demo_url    text,
  repo_url    text,
  sort_order  int  not null default 0,
  published   boolean not null default true,
  created_at  timestamptz not null default now()
);

-- Kolom tambahan untuk detail proyek (tombol "Selengkapnya")
alter table projects add column if not exists details     text;
alter table projects add column if not exists languages   text[] not null default '{}';
alter table projects add column if not exists tools       text[] not null default '{}';
alter table projects add column if not exists site_access text   not null default 'public';
do $$ begin
  alter table projects add constraint projects_site_access_check check (site_access in ('public','admin','none'));
exception when duplicate_object then null; end $$;

create table if not exists skills (
  id          uuid primary key default gen_random_uuid(),
  name        text not null,
  category    text not null default 'web' check (category in ('web','iot','tools')),
  sort_order  int  not null default 0,
  created_at  timestamptz not null default now()
);

create table if not exists experiences (
  id           uuid primary key default gen_random_uuid(),
  period       text not null,
  title        text not null,
  organization text,
  description  text,
  sort_order   int  not null default 0,
  published    boolean not null default true,
  created_at   timestamptz not null default now()
);

create table if not exists messages (
  id         uuid primary key default gen_random_uuid(),
  name       text not null check (char_length(name) between 2 and 80),
  email      text not null check (char_length(email) <= 120),
  subject    text check (char_length(subject) <= 150),
  message    text not null check (char_length(message) between 10 and 3000),
  is_read    boolean not null default false,
  ip_hash    text,
  created_at timestamptz not null default now()
);

create table if not exists testimonials (
  id         uuid primary key default gen_random_uuid(),
  name       text not null check (char_length(name) between 2 and 80),
  role       text check (char_length(role) <= 100),
  message    text not null check (char_length(message) between 10 and 600),
  approved   boolean not null default false,
  ip_hash    text,
  created_at timestamptz not null default now()
);

create table if not exists page_views (
  id           bigint generated always as identity primary key,
  path         text not null default '/',
  referrer     text,
  device       text check (device in ('mobile','tablet','desktop')),
  visitor_hash text,
  created_at   timestamptz not null default now()
);

-- Catatan percobaan login gagal (proteksi brute force)
create table if not exists login_attempts (
  id         bigint generated always as identity primary key,
  ip_hash    text not null,
  created_at timestamptz not null default now()
);

create index if not exists page_views_created_idx on page_views (created_at desc);
create index if not exists messages_ip_idx        on messages (ip_hash, created_at desc);
create index if not exists testimonials_ip_idx    on testimonials (ip_hash, created_at desc);
create index if not exists login_attempts_ip_idx  on login_attempts (ip_hash, created_at desc);

-- ---------- Data awal ----------
-- ---------- Data proyek ----------
-- Proyek baru ditambahkan jika belum ada (dicocokkan berdasarkan judul).
-- Proyek lama yang belum pernah diisi detailnya ikut dilengkapi.
-- Proyek yang sudah kamu ubah lewat panel admin TIDAK akan ditimpa.
with v (title, description, details, category, badge, languages, tools, site_access, demo_url, sort_order) as (values
  ('E-Learning SMA', 'Platform e-learning sekolah untuk materi, tugas, nilai, dan pengumuman, dengan akses terpisah untuk siswa, guru, dan admin.', 'Platform e-learning untuk SMA yang menyatukan materi pelajaran, pengumpulan tugas, nilai, dan pengumuman sekolah dalam satu tempat.

Siswa masuk menggunakan NIS, guru menggunakan NIP atau kode guru, dan admin sekolah mengelola akun termasuk reset password. Tampilannya dibuat ringan agar tetap nyaman dipakai di koneksi internet terbatas.', 'web', 'Sistem Sekolah', array['HTML','CSS','JavaScript']::text[], array['Vercel']::text[], 'public', 'https://elearning-sma1.vercel.app/login', 1),
  ('Kue Ibu', 'Website pre-order kue rumahan dengan keranjang belanja, checkout bertahap, dan pelacakan pesanan.', 'Website pemesanan kue rumahan dengan sistem pre-order untuk tiga kue andalan: chiffon pandan, brownies, dan lapis legit.

Pembeli bisa memilih kue dan jumlahnya, memasukkannya ke keranjang, lalu checkout dalam tiga langkah (data diri, pengiriman, konfirmasi) dengan pilihan pembayaran transfer bank, QRIS, atau bayar di tempat. Setiap pesanan mendapat kode untuk dilacak, dan pemilik toko mengelola pesanan lewat halaman admin. Ini adalah versi baru dari website Kue Emak dengan desain yang lebih interaktif.', 'web', 'Toko Online', array['HTML','CSS','JavaScript']::text[], array['TiDB Cloud','Vercel']::text[], 'public', 'https://kue-ibu.vercel.app/', 2),
  ('Amory Kos', 'Aplikasi web kos yang ramah HP untuk melihat kamar, booking, dan membayar sewa.', 'Aplikasi web manajemen kos yang dirancang untuk dipakai dari HP. Penghuni dan calon penghuni bisa melihat daftar kamar beserta detailnya, melakukan booking, dan membayar sewa langsung dari website.

Sebelum di-hosting di Vercel, aplikasi ini juga pernah saya pasang sendiri di VPS Ubuntu melalui SSH dengan HTTPS.', 'web', 'Booking Kos', array['HTML','CSS','JavaScript']::text[], array['Vercel']::text[], 'public', 'https://amory-kos.vercel.app/', 3),
  ('Papan Bloom', 'Website pemesanan papan bunga dengan desain papan langsung di browser dan pelacakan pesanan.', 'Website pemesanan papan bunga untuk pernikahan, wisuda, dan kabar bahagia lainnya, dikembangkan bersama tim dengan metode Prototyping.

Pembeli bisa merancang papan sendiri dengan pratinjau langsung, termasuk pesan, warna papan, dan warna bunga tiap huruf. Setelah itu pembeli mengunggah bukti transfer dan melacak status pesanan dengan kode pesanan.', 'web', 'Proyek Tim', array['HTML','CSS','JavaScript']::text[], array['Vercel']::text[], 'public', 'https://papan-bloom.vercel.app/', 4),
  ('Lab Inventory System', 'Sistem inventaris dan peminjaman barang laboratorium komputer.', 'Sistem inventaris dan peminjaman barang laboratorium komputer yang dibuat untuk Coding Talent Challenge. Dibangun dengan JavaScript murni tanpa framework.', 'web', 'Coding Talent Challenge', array['HTML','CSS','JavaScript']::text[], array['TiDB Cloud','Vercel']::text[], 'public', 'https://lab-inventory-bice.vercel.app/', 5),
  ('Smart Parcel Box', 'Kotak penerima paket pintar berbasis ESP32 dengan kunci otomatis dan dashboard web untuk pemantauan.', 'Kotak penerima paket pintar berbasis ESP32. Mendeteksi paket dengan load cell, reed switch, dan sensor PIR, mengunci otomatis dengan solenoid, dan memantau semuanya lewat dashboard web yang terhubung ke database MySQL.', 'iot', 'IoT · Kelompok', '{}'::text[], array['ESP32','Load Cell HX711','Reed Switch','Sensor PIR','Solenoid Lock','MySQL']::text[], 'admin', null, 6)
),
upd as (
  update projects p set description = v.description, details = v.details, category = v.category, badge = v.badge,
         languages = v.languages, tools = v.tools, site_access = v.site_access, demo_url = v.demo_url, sort_order = v.sort_order
    from v where p.title = v.title and p.details is null
  returning p.id
)
insert into projects (title, description, details, category, badge, languages, tools, site_access, demo_url, sort_order)
select * from v where not exists (select 1 from projects p where p.title = v.title);

insert into skills (name, category, sort_order)
select * from (values
  ('HTML','web',1), ('CSS','web',2), ('JavaScript','web',3), ('PHP','web',4),
  ('Arduino','iot',1), ('ESP32','iot',2), ('Sensor & Aktuator','iot',3),
  ('Git','tools',1), ('Prompt Engineering','tools',2), ('Canva','tools',3), ('Microsoft Office','tools',4)
) as v(name, category, sort_order)
where not exists (select 1 from skills);

insert into experiences (period, title, organization, description, sort_order)
select * from (values
  ('2024 — Sekarang', 'S1 Teknik Informatika', 'Universitas Bina Darma, Palembang',
   'Mempelajari rekayasa perangkat lunak, pemrograman web, dan IoT, serta mengerjakan proyek individu maupun tim.', 1),
  ('2026', 'Coding Talent Challenge', 'Peserta',
   'Membangun Laboratory Inventory & Borrowing Management System dengan JavaScript dan Supabase.', 2)
) as v(period, title, organization, description, sort_order)
where not exists (select 1 from experiences);
