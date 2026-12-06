-- =========================================================
-- 1. ITEMS
--    - All logged-in users can read every item
--    - Only the owner (user_id = auth.uid()) can insert/update/delete
-- =========================================================
alter table public.items enable row level security;

drop policy if exists "items_select_authenticated" on public.items;
drop policy if exists "items_insert_own" on public.items;
drop policy if exists "items_update_own" on public.items;
drop policy if exists "items_delete_own" on public.items;

create policy "items_select_authenticated"
  on public.items for select
  to authenticated
  using (true);

create policy "items_insert_own"
  on public.items for insert
  to authenticated
  with check (user_id = (select auth.uid()));

create policy "items_update_own"
  on public.items for update
  to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

create policy "items_delete_own"
  on public.items for delete
  to authenticated
  using (user_id = (select auth.uid()));


-- =========================================================
-- 2. STATUS_HISTORY
--    - All logged-in users can read all history
--    - Insert allowed only as yourself (diubah_oleh = auth.uid())
--    - Delete allowed only for history of your own items
--    (append-only: no UPDATE policy)
-- =========================================================
alter table public.status_history enable row level security;

drop policy if exists "status_history_select_authenticated" on public.status_history;
drop policy if exists "status_history_insert_own" on public.status_history;
drop policy if exists "status_history_delete_own_item" on public.status_history;

create policy "status_history_select_authenticated"
  on public.status_history for select
  to authenticated
  using (true);

create policy "status_history_insert_own"
  on public.status_history for insert
  to authenticated
  with check (diubah_oleh = (select auth.uid()));

create policy "status_history_delete_own_item"
  on public.status_history for delete
  to authenticated
  using (
    exists (
      select 1 from public.items
      where items.id = status_history.item_id
        and items.user_id = (select auth.uid())
    )
  );


-- =========================================================
-- 3. DROP_POINTS
--    - Read-only for all logged-in users
-- =========================================================
alter table public.drop_points enable row level security;

drop policy if exists "drop_points_select_authenticated" on public.drop_points;

create policy "drop_points_select_authenticated"
  on public.drop_points for select
  to authenticated
  using (true);


-- =========================================================
-- 4. MATCHES
--    - Read-only for all logged-in users
--    (writes handled by backend/service role or triggers)
-- =========================================================
alter table public.matches enable row level security;

drop policy if exists "matches_select_authenticated" on public.matches;

create policy "matches_select_authenticated"
  on public.matches for select
  to authenticated
  using (true);