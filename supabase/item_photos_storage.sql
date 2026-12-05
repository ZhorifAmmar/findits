-- Bucket foto laporan barang (dipakai ItemProvider._uploadFoto).
-- Jalankan sekali di Supabase Dashboard > SQL Editor.
-- Bucket publik supaya foto bisa ditampilkan dengan Image.network tanpa token.
insert into storage.buckets (id, name, public)
values ('item-photos', 'item-photos', true)
on conflict (id) do nothing;

-- Pengguna yang login hanya boleh mengunggah ke folder miliknya sendiri:
-- path file = '<auth.uid()>/<timestamp>.jpg'.
create policy "item_photos_insert_own"
on storage.objects for insert to authenticated
with check (
  bucket_id = 'item-photos'
  and (storage.foldername(name))[1] = (select auth.uid())::text
);

-- Pemilik foto boleh menghapus fotonya (saat foto diganti atau laporan dihapus).
create policy "item_photos_delete_own"
on storage.objects for delete to authenticated
using (
  bucket_id = 'item-photos'
  and (storage.foldername(name))[1] = (select auth.uid())::text
);

-- Storage API membutuhkan izin SELECT agar remove() dapat menemukan file
-- yang akan dihapus. Tanpa policy ini, foto lama tertinggal di bucket.
create policy "item_photos_select_own"
on storage.objects for select to authenticated
using (
  bucket_id = 'item-photos'
  and (storage.foldername(name))[1] = (select auth.uid())::text
);
