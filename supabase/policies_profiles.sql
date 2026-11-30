-- Policy RLS untuk tabel public.profiles (Week 13).
-- Jalankan sekali di Supabase Dashboard > SQL Editor.
-- RLS sudah aktif; tanpa policy semua query dari aplikasi ditolak/kosong.

alter table public.profiles enable row level security;

-- Insert: user yang login hanya boleh membuat baris profilnya sendiri.
create policy "profiles_insert_own"
  on public.profiles for insert
  to authenticated
  with check (id = (select auth.uid()));

-- Select: semua user yang login boleh melihat profil
-- (dibutuhkan nanti untuk menampilkan nama pelapor/penemu).
create policy "profiles_select_authenticated"
  on public.profiles for select
  to authenticated
  using (true);

-- Update: user hanya boleh mengubah profilnya sendiri.
create policy "profiles_update_own"
  on public.profiles for update
  to authenticated
  using (id = (select auth.uid()))
  with check (id = (select auth.uid()));
