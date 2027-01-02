-- =============================================================================
-- Ijodxon — Mavjud Supabase bazasi uchun xavfsiz migratsiya (v1.0 -> v1.1)
-- =============================================================================
-- Bu skript mavjud ma'lumotlarga zarar yetkazmaydi (idempotent).
-- Supabase Dashboard -> SQL Editor da ishga tushiring.
-- =============================================================================

-- 1. PROFILES yangi ustunlari
alter table public.profiles
  add column if not exists is_admin boolean not null default false,
  add column if not exists is_premium boolean not null default false,
  add column if not exists premium_until timestamptz;

-- 2. WORKS yangi ustunlari
alter table public.works
  add column if not exists is_official boolean not null default false,
  add column if not exists author_name text,
  add column if not exists language text not null default 'uz',
  add column if not exists reading_time_minutes integer not null default 5,
  add column if not exists is_premium boolean not null default false;

create index if not exists idx_works_official on public.works(is_official, status);

-- 3. Admin tekshiruvchi yordamchi funksiya
create or replace function public.is_current_user_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select coalesce(
    (select p.is_admin from public.profiles p where p.id = auth.uid()),
    false
  );
$$;

-- 4. Imtiyozli maydonlarni himoyalash triggerlari
create or replace function public.guard_profile_privileged_fields()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if auth.uid() is not null and not public.is_current_user_admin() then
    new.is_admin := old.is_admin;
    new.is_premium := old.is_premium;
    new.premium_until := old.premium_until;
  end if;
  return new;
end;
$$;

drop trigger if exists trg_guard_profile_privileged on public.profiles;
create trigger trg_guard_profile_privileged
  before update on public.profiles
  for each row execute function public.guard_profile_privileged_fields();

create or replace function public.guard_work_privileged_fields()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if auth.uid() is not null and not public.is_current_user_admin() then
    if tg_op = 'INSERT' then
      new.is_official := false;
      new.is_premium := false;
    elsif tg_op = 'UPDATE' then
      new.is_official := old.is_official;
      new.is_premium := old.is_premium;
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists trg_guard_work_privileged on public.works;
create trigger trg_guard_work_privileged
  before insert or update on public.works
  for each row execute function public.guard_work_privileged_fields();

-- 5. RLS siyosatlarini yangilash
drop policy if exists "Foydalanuvchi o'z profilini yaratadi" on public.profiles;
create policy "Foydalanuvchi o'z profilini yaratadi"
  on public.profiles for insert
  with check (auth.uid() = id and is_admin = false and is_premium = false and premium_until is null);

drop policy if exists "Foydalanuvchi o'z profilini tahrirlaydi" on public.profiles;
create policy "Foydalanuvchi o'z profilini tahrirlaydi"
  on public.profiles for update
  using (auth.uid() = id or public.is_current_user_admin())
  with check (auth.uid() = id or public.is_current_user_admin());

drop policy if exists "Nashr etilgan asarlarni hamma o'qiydi" on public.works;
create policy "Nashr etilgan asarlarni hamma o'qiydi"
  on public.works for select
  using (status = 'published' or auth.uid() = author_id or public.is_current_user_admin());

drop policy if exists "Muallif asar qo'sha oladi" on public.works;
create policy "Muallif asar qo'sha oladi"
  on public.works for insert
  with check (
    (auth.uid() = author_id and is_official = false and is_premium = false)
    or public.is_current_user_admin()
  );

drop policy if exists "Muallif o'z asarini tahrirlaydi" on public.works;
create policy "Muallif o'z asarini tahrirlaydi"
  on public.works for update
  using (auth.uid() = author_id or public.is_current_user_admin())
  with check (auth.uid() = author_id or public.is_current_user_admin());

drop policy if exists "Muallif o'z asarini o'chiradi" on public.works;
create policy "Muallif o'z asarini o'chiradi"
  on public.works for delete
  using (auth.uid() = author_id or public.is_current_user_admin());

drop policy if exists "Nashr etilgan asar boblarini hamma o'qiydi" on public.chapters;
create policy "Nashr etilgan asar boblarini hamma o'qiydi"
  on public.chapters for select
  using (
    exists (
      select 1 from public.works w
      where w.id = chapters.work_id
        and (w.status = 'published' or w.author_id = auth.uid() or public.is_current_user_admin())
    )
  );

drop policy if exists "Muallif bob qo'sha oladi" on public.chapters;
create policy "Muallif bob qo'sha oladi"
  on public.chapters for insert
  with check (
    exists (
      select 1 from public.works w
      where w.id = chapters.work_id and (w.author_id = auth.uid() or public.is_current_user_admin())
    )
  );

drop policy if exists "Muallif bobni tahrirlaydi" on public.chapters;
create policy "Muallif bobni tahrirlaydi"
  on public.chapters for update
  using (
    exists (
      select 1 from public.works w
      where w.id = chapters.work_id and (w.author_id = auth.uid() or public.is_current_user_admin())
    )
  );

drop policy if exists "Muallif bobni o'chiradi" on public.chapters;
create policy "Muallif bobni o'chiradi"
  on public.chapters for delete
  using (
    exists (
      select 1 from public.works w
      where w.id = chapters.work_id and (w.author_id = auth.uid() or public.is_current_user_admin())
    )
  );

drop policy if exists "Foydalanuvchi o'z izohini o'chiradi" on public.comments;
create policy "Foydalanuvchi o'z izohini o'chiradi"
  on public.comments for delete
  using (auth.uid() = user_id or public.is_current_user_admin());

-- Eslatma: O'zingizni admin qilish uchun quyidagi so'rovni o'z emailingiz bilan ishlating:
-- update public.profiles set is_admin = true
-- where id = (select id from auth.users where email = 'sizning@email.uz');
