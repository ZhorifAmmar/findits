-- Policy RLS untuk peran ADMIN (Week 16).
-- Jalankan sekali di Supabase Dashboard > SQL Editor, SETELAH file
-- policies_profiles.sql, policies_items.sql, dan item_photos_storage.sql.
--
-- Isi file ini:
--   1. Fungsi is_admin() untuk memeriksa peran user yang sedang login.
--   2. Admin boleh tambah/ubah/hapus drop point.
--   3. Admin boleh mengubah status dan menghapus laporan siapa pun (moderasi).
--   4. Kolom profiles.role dikunci: user tidak bisa menjadikan dirinya admin.
--   6. Kolom items.status_moderasi untuk tab Moderasi (Perlu Ditinjau /
--      Disetujui / Ditolak) dan trigger agar hanya admin yang mengubahnya.

-- =========================================================
-- 1. FUNGSI is_admin()
--    security definer: dijalankan dengan hak pemilik fungsi, sehingga
--    membaca profiles tanpa terkena RLS profiles (mencegah rekursi).
-- =========================================================
create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'admin'
  );
$$;

revoke execute on function public.is_admin() from public, anon;
grant execute on function public.is_admin() to authenticated;


-- =========================================================
-- 2. DROP_POINTS: CRUD oleh admin
--    (SELECT untuk semua user login sudah ada di policies_items.sql)
-- =========================================================
drop policy if exists "drop_points_insert_admin" on public.drop_points;
drop policy if exists "drop_points_update_admin" on public.drop_points;
drop policy if exists "drop_points_delete_admin" on public.drop_points;

create policy "drop_points_insert_admin"
  on public.drop_points for insert
  to authenticated
  with check ((select public.is_admin()));

create policy "drop_points_update_admin"
  on public.drop_points for update
  to authenticated
  using ((select public.is_admin()))
  with check ((select public.is_admin()));

create policy "drop_points_delete_admin"
  on public.drop_points for delete
  to authenticated
  using ((select public.is_admin()));


-- =========================================================
-- 3. ITEMS & STATUS_HISTORY: moderasi oleh admin
--    Policy permissive digabung dengan OR, jadi policy pemilik
--    (items_update_own, dst.) tetap berlaku untuk user biasa.
-- =========================================================
drop policy if exists "items_update_admin" on public.items;
drop policy if exists "items_delete_admin" on public.items;
drop policy if exists "status_history_delete_admin" on public.status_history;

create policy "items_update_admin"
  on public.items for update
  to authenticated
  using ((select public.is_admin()))
  with check ((select public.is_admin()));

create policy "items_delete_admin"
  on public.items for delete
  to authenticated
  using ((select public.is_admin()));

-- Insert riwayat oleh admin sudah tercakup status_history_insert_own
-- (diubah_oleh = auth.uid()). Yang perlu ditambah hanya delete,
-- karena riwayat dihapus lebih dulu sebelum laporannya.
create policy "status_history_delete_admin"
  on public.status_history for delete
  to authenticated
  using ((select public.is_admin()));

-- Foto laporan yang dihapus admin ikut dibersihkan dari bucket.
drop policy if exists "item_photos_select_admin" on storage.objects;
drop policy if exists "item_photos_delete_admin" on storage.objects;

create policy "item_photos_select_admin"
  on storage.objects for select
  to authenticated
  using (bucket_id = 'item-photos' and (select public.is_admin()));

create policy "item_photos_delete_admin"
  on storage.objects for delete
  to authenticated
  using (bucket_id = 'item-photos' and (select public.is_admin()));


-- =========================================================
-- 4. KUNCI KOLOM profiles.role
--    Sebelumnya profiles_update_own mengizinkan user mengubah seluruh
--    barisnya sendiri, termasuk role. Sekarang:
--    - insert profil baru wajib role 'user' (atau kosong)
--    - update dari aplikasi hanya boleh kolom data diri, bukan role
--    Role admin diberikan lewat SQL Editor (lihat bagian 5).
-- =========================================================
drop policy if exists "profiles_insert_own" on public.profiles;

create policy "profiles_insert_own"
  on public.profiles for insert
  to authenticated
  with check (
    id = (select auth.uid())
    and coalesce(role, 'user') = 'user'
  );

revoke update on public.profiles from authenticated, anon;
grant update (nama, nrp, no_hp, avatar_url) on public.profiles to authenticated;


-- =========================================================
-- 5. MEMBUAT AKUN ADMIN DEMO
--    a. Daftar akun baru lewat aplikasi (misalnya admin.findits@gmail.com)
--       lalu login sekali supaya baris profiles terbentuk.
--    b. Jalankan perintah di bawah (ganti email-nya), lalu logout-login.
-- =========================================================
-- update public.profiles
-- set role = 'admin'
-- where id = (select id from auth.users where email = 'admin.findits@gmail.com');
--
-- Cek hasil:
-- select p.nama, u.email, p.role
-- from public.profiles p join auth.users u on u.id = p.id;


-- =========================================================
-- 6. STATUS MODERASI LAPORAN
--    Laporan baru otomatis 'Perlu Ditinjau'. Laporan lama yang sudah ada
--    ikut mendapat nilai default yang sama.
-- =========================================================
alter table public.items
  add column if not exists status_moderasi text not null default 'Perlu Ditinjau';

alter table public.items
  drop constraint if exists items_status_moderasi_check;
alter table public.items
  add constraint items_status_moderasi_check
  check (status_moderasi in ('Perlu Ditinjau', 'Disetujui', 'Ditolak'));

-- Policy items_update_own mengizinkan pemilik mengubah barisnya sendiri,
-- jadi trigger ini mencegah pemilik menyetujui laporannya sendiri.
-- Perintah dari SQL Editor (auth.uid() kosong) tidak dibatasi.
create or replace function public.jaga_status_moderasi()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if auth.uid() is null or public.is_admin() then
    return new;
  end if;
  if tg_op = 'INSERT' then
    new.status_moderasi := 'Perlu Ditinjau';
  elsif new.status_moderasi is distinct from old.status_moderasi then
    raise exception 'Hanya admin yang boleh mengubah status moderasi';
  end if;
  return new;
end;
$$;

drop trigger if exists trg_jaga_status_moderasi on public.items;
create trigger trg_jaga_status_moderasi
  before insert or update on public.items
  for each row execute function public.jaga_status_moderasi();
