-- =============================================================================
-- Ijodxon — Supabase (PostgreSQL) Ma'lumotlar Bazasi Sxemasi (v1.1)
-- =============================================================================
-- Bu faylni Supabase Dashboard -> SQL Editor bo'limiga to'liq nusxalab
-- "Run" tugmasini bosish kifoya. (Yangi o'rnatish uchun.)
-- Mavjud baza uchun: supabase_migration_v1_1.sql faylidan foydalaning.
-- =============================================================================

create extension if not exists "pgcrypto";

-- -----------------------------------------------------------------------------
-- 1. PROFILES (Foydalanuvchi profillari)
-- -----------------------------------------------------------------------------
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text unique not null,
  full_name text not null default '',
  bio text not null default '',
  avatar_url text,
  is_admin boolean not null default false,
  is_premium boolean not null default false,
  premium_until timestamptz,
  created_at timestamptz not null default now()
);

-- Admin tekshirish yordamchi funksiyasi (RLS rekursiyasini oldini oladi)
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

-- Yangi foydalanuvchi ro'yxatdan o'tganda avtomatik profil yaratish
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  base_username text;
  final_username text;
begin
  base_username := lower(regexp_replace(split_part(new.email, '@', 1), '[^a-z0-9_]', '', 'g'));
  if base_username = '' then
    base_username := 'ijodkor';
  end if;
  final_username := coalesce(
    nullif(trim(new.raw_user_meta_data ->> 'username'), ''),
    base_username || '_' || substr(new.id::text, 1, 4)
  );

  insert into public.profiles (id, username, full_name, bio, avatar_url)
  values (
    new.id,
    final_username,
    coalesce(nullif(trim(new.raw_user_meta_data ->> 'full_name'), ''), split_part(new.email, '@', 1)),
    '',
    new.raw_user_meta_data ->> 'avatar_url'
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- Oddiy foydalanuvchilar o'ziga admin yoki premium bera olmasligi uchun trigger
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

-- -----------------------------------------------------------------------------
-- 2. WORKS (Asarlar, Kitoblar, She'rlar to'plamlari)
-- -----------------------------------------------------------------------------
create table if not exists public.works (
  id uuid primary key default gen_random_uuid(),
  author_id uuid not null references public.profiles(id) on delete cascade,
  author_name text, -- Rasmiy mumtoz/klassik asarlar uchun haqiqiy muallif ismi (masalan: Alisher Navoiy)
  title text not null,
  description text not null default '',
  cover_url text,
  category text not null default 'Hikoyalar',
  content_type text not null default 'Asar' check (content_type in ('Kitob', 'She''r', 'Asar')),
  tags text[] not null default '{}',
  status text not null default 'draft' check (status in ('draft', 'published')),
  language text not null default 'uz',
  reading_time_minutes integer not null default 5,
  is_official boolean not null default false,
  is_premium boolean not null default false,
  audio_url text, -- Kelajakda audio versiya qo'shish uchun maydon
  likes_count integer not null default 0,
  views_count integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_works_author on public.works(author_id);
create index if not exists idx_works_status_created on public.works(status, created_at desc);
create index if not exists idx_works_category on public.works(category);
create index if not exists idx_works_official on public.works(is_official, status);
create index if not exists idx_works_tags on public.works using gin(tags);

-- Faqat admin is_official / is_premium belgisini o'zgartira olishi uchun trigger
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

-- -----------------------------------------------------------------------------
-- 3. CHAPTERS (Boblar / She'rlar)
-- -----------------------------------------------------------------------------
create table if not exists public.chapters (
  id uuid primary key default gen_random_uuid(),
  work_id uuid not null references public.works(id) on delete cascade,
  title text not null,
  content text not null default '',
  order_index integer not null default 0,
  audio_url text, -- Kelajakda bob uchun audio pleyer ulash maydoni
  created_at timestamptz not null default now()
);

create index if not exists idx_chapters_work_order on public.chapters(work_id, order_index);

-- -----------------------------------------------------------------------------
-- 4. BOOKMARKS (Saqlanganlar)
-- -----------------------------------------------------------------------------
create table if not exists public.bookmarks (
  user_id uuid not null references public.profiles(id) on delete cascade,
  work_id uuid not null references public.works(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, work_id)
);

-- -----------------------------------------------------------------------------
-- 5. LIKES (Yoqtirishlar)
-- -----------------------------------------------------------------------------
create table if not exists public.likes (
  user_id uuid not null references public.profiles(id) on delete cascade,
  work_id uuid not null references public.works(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, work_id)
);

-- Yoqtirishlar sonini avtomatik yangilovchi trigger
create or replace function public.sync_work_likes_count()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if (tg_op = 'INSERT') then
    update public.works
    set likes_count = likes_count + 1
    where id = new.work_id;
    return new;
  elsif (tg_op = 'DELETE') then
    update public.works
    set likes_count = greatest(0, likes_count - 1)
    where id = old.work_id;
    return old;
  end if;
  return null;
end;
$$;

drop trigger if exists trg_likes_insert on public.likes;
create trigger trg_likes_insert
  after insert on public.likes
  for each row execute function public.sync_work_likes_count();

drop trigger if exists trg_likes_delete on public.likes;
create trigger trg_likes_delete
  after delete on public.likes
  for each row execute function public.sync_work_likes_count();

-- Ko'rishlar sonini xavfsiz oshirish funksiyasi
create or replace function public.increment_work_views(target_work_id uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  update public.works
  set views_count = views_count + 1
  where id = target_work_id and status = 'published';
end;
$$;

grant execute on function public.increment_work_views(uuid) to anon, authenticated;

-- -----------------------------------------------------------------------------
-- 6. COMMENTS (Izohlar)
-- -----------------------------------------------------------------------------
create table if not exists public.comments (
  id uuid primary key default gen_random_uuid(),
  work_id uuid not null references public.works(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  body text not null check (char_length(trim(body)) > 0),
  created_at timestamptz not null default now()
);

create index if not exists idx_comments_work_created on public.comments(work_id, created_at desc);

-- -----------------------------------------------------------------------------
-- 7. READING_PROGRESS (O'qish tarixi va to'xtagan joy)
-- -----------------------------------------------------------------------------
create table if not exists public.reading_progress (
  user_id uuid not null references public.profiles(id) on delete cascade,
  work_id uuid not null references public.works(id) on delete cascade,
  chapter_id uuid not null references public.chapters(id) on delete cascade,
  scroll_position double precision not null default 0,
  updated_at timestamptz not null default now(),
  primary key (user_id, work_id)
);

-- =============================================================================
-- ROW LEVEL SECURITY (RLS) SIYOSATLARI
-- =============================================================================

alter table public.profiles enable row level security;
alter table public.works enable row level security;
alter table public.chapters enable row level security;
alter table public.bookmarks enable row level security;
alter table public.likes enable row level security;
alter table public.comments enable row level security;
alter table public.reading_progress enable row level security;

-- PROFILES
drop policy if exists "Profillarni hamma ko'ra oladi" on public.profiles;
create policy "Profillarni hamma ko'ra oladi"
  on public.profiles for select using (true);

drop policy if exists "Foydalanuvchi o'z profilini yaratadi" on public.profiles;
create policy "Foydalanuvchi o'z profilini yaratadi"
  on public.profiles for insert
  with check (auth.uid() = id and is_admin = false and is_premium = false and premium_until is null);

drop policy if exists "Foydalanuvchi o'z profilini tahrirlaydi" on public.profiles;
create policy "Foydalanuvchi o'z profilini tahrirlaydi"
  on public.profiles for update
  using (auth.uid() = id or public.is_current_user_admin())
  with check (auth.uid() = id or public.is_current_user_admin());

-- WORKS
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

-- CHAPTERS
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

-- BOOKMARKS
drop policy if exists "Foydalanuvchi o'z saqlanganlarini ko'radi" on public.bookmarks;
create policy "Foydalanuvchi o'z saqlanganlarini ko'radi"
  on public.bookmarks for select using (auth.uid() = user_id);

drop policy if exists "Foydalanuvchi saqlangan qo'shadi" on public.bookmarks;
create policy "Foydalanuvchi saqlangan qo'shadi"
  on public.bookmarks for insert with check (auth.uid() = user_id);

drop policy if exists "Foydalanuvchi saqlanganni o'chiradi" on public.bookmarks;
create policy "Foydalanuvchi saqlanganni o'chiradi"
  on public.bookmarks for delete using (auth.uid() = user_id);

-- LIKES
drop policy if exists "Yoqtirishlarni hamma ko'radi" on public.likes;
create policy "Yoqtirishlarni hamma ko'radi"
  on public.likes for select using (true);

drop policy if exists "Foydalanuvchi yoqtirish qo'shadi" on public.likes;
create policy "Foydalanuvchi yoqtirish qo'shadi"
  on public.likes for insert with check (auth.uid() = user_id);

drop policy if exists "Foydalanuvchi yoqtirishni olib tashlaydi" on public.likes;
create policy "Foydalanuvchi yoqtirishni olib tashlaydi"
  on public.likes for delete using (auth.uid() = user_id);

-- COMMENTS
drop policy if exists "Izohlarni hamma o'qiydi" on public.comments;
create policy "Izohlarni hamma o'qiydi"
  on public.comments for select using (true);

drop policy if exists "Tizimga kirgan foydalanuvchi izoh qoldiradi" on public.comments;
create policy "Tizimga kirgan foydalanuvchi izoh qoldiradi"
  on public.comments for insert with check (auth.uid() = user_id);

drop policy if exists "Foydalanuvchi o'z izohini o'chiradi" on public.comments;
create policy "Foydalanuvchi o'z izohini o'chiradi"
  on public.comments for delete using (auth.uid() = user_id or public.is_current_user_admin());

-- READING_PROGRESS
drop policy if exists "Foydalanuvchi o'z o'qish tarixini ko'radi" on public.reading_progress;
create policy "Foydalanuvchi o'z o'qish tarixini ko'radi"
  on public.reading_progress for select using (auth.uid() = user_id);

drop policy if exists "Foydalanuvchi o'qish tarixini saqlaydi" on public.reading_progress;
create policy "Foydalanuvchi o'qish tarixini saqlaydi"
  on public.reading_progress for insert with check (auth.uid() = user_id);

drop policy if exists "Foydalanuvchi o'qish tarixini yangilaydi" on public.reading_progress;
create policy "Foydalanuvchi o'qish tarixini yangilaydi"
  on public.reading_progress for update using (auth.uid() = user_id);

drop policy if exists "Foydalanuvchi o'qish tarixini o'chiradi" on public.reading_progress;
create policy "Foydalanuvchi o'qish tarixini o'chiradi"
  on public.reading_progress for delete using (auth.uid() = user_id);

-- =============================================================================
-- STORAGE BUCKETS (Muqovalar, Avatarlar va Kelajakdagi Audio Fayllar)
-- =============================================================================

insert into storage.buckets (id, name, public)
values ('covers', 'covers', true)
on conflict (id) do nothing;

insert into storage.buckets (id, name, public)
values ('avatars', 'avatars', true)
on conflict (id) do nothing;

insert into storage.buckets (id, name, public)
values ('audio', 'audio', true)
on conflict (id) do nothing;

drop policy if exists "Muqovalarni hamma ko'ra oladi" on storage.objects;
create policy "Muqovalarni hamma ko'ra oladi"
  on storage.objects for select using (bucket_id in ('covers', 'avatars', 'audio'));

drop policy if exists "Foydalanuvchi o'z papkasiga rasm yuklaydi" on storage.objects;
create policy "Foydalanuvchi o'z papkasiga rasm yuklaydi"
  on storage.objects for insert
  with check (
    bucket_id in ('covers', 'avatars', 'audio')
    and auth.role() = 'authenticated'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

drop policy if exists "Foydalanuvchi o'z faylini yangilaydi" on storage.objects;
create policy "Foydalanuvchi o'z faylini yangilaydi"
  on storage.objects for update
  using (
    bucket_id in ('covers', 'avatars', 'audio')
    and auth.uid()::text = (storage.foldername(name))[1]
  );

drop policy if exists "Foydalanuvchi o'z faylini o'chiradi" on storage.objects;
create policy "Foydalanuvchi o'z faylini o'chiradi"
  on storage.objects for delete
  using (
    bucket_id in ('covers', 'avatars', 'audio')
    and auth.uid()::text = (storage.foldername(name))[1]
  );
