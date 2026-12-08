-- Skema awal Supabase untuk Airo (jalankan di SQL Editor).
-- Satu baris per pengguna berisi seluruh data aplikasi (ruangan, riwayat, pengaturan)
-- sebagai JSON, memakai format yang sama dengan penyimpanan lokal.
-- Sinkronisasi dari aplikasi belum diaktifkan; tabel ini disiapkan untuk tahap berikutnya.

create table if not exists public.user_state (
  user_id uuid primary key references auth.users (id) on delete cascade,
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.user_state enable row level security;

create policy "baca data sendiri" on public.user_state
  for select using (auth.uid() = user_id);

create policy "tulis data sendiri" on public.user_state
  for insert with check (auth.uid() = user_id);

create policy "ubah data sendiri" on public.user_state
  for update using (auth.uid() = user_id) with check (auth.uid() = user_id);

create policy "hapus data sendiri" on public.user_state
  for delete using (auth.uid() = user_id);
