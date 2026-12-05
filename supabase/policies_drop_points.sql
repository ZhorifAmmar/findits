-- Policy RLS untuk Peta Drop Point dan daftar laporan di Profil.
-- Jalankan di Supabase Dashboard > SQL Editor.
--
-- LANGKAH 1: cek policy yang SUDAH ADA (anggota lain mungkin sudah membuat
-- policy lewat dashboard tanpa menyimpannya di repo):
--
--   select tablename, policyname, cmd, roles
--   from pg_policies
--   where schemaname = 'public' and tablename in ('drop_points', 'items');
--
-- LANGKAH 2: jalankan bagian di bawah yang policy SELECT-nya belum ada.

-- drop_points: data titik serah resmi, boleh dibaca semua user yang login.
-- Tanpa policy ini Peta menampilkan "Belum ada drop point".
create policy "drop_points_select_authenticated"
  on public.drop_points for select
  to authenticated
  using (true);

-- items (CATATAN): jalankan hanya jika LANGKAH 1 tidak menunjukkan policy
-- SELECT untuk items. Beranda menampilkan laporan semua orang, jadi select
-- dibuka untuk semua user yang login; Profil memfilter user_id di query.
-- Koordinasikan dulu dengan anggota yang mengerjakan tabel items.
--
-- create policy "items_select_authenticated"
--   on public.items for select
--   to authenticated
--   using (true);
