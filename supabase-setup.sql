-- 禍言受付所 Supabase セットアップSQL（完成版）
-- Supabase の SQL Editor に全文を貼って Run してください。
-- ChatGPT案のSQLを土台に、管理者ログイン後に受信箱を読めるよう許可を補った版です。
-- 元の案は「誰も読めない」許可だけだったため、管理者でも受信箱を開けませんでした。

create table if not exists public.messages (
  id uuid primary key default gen_random_uuid(),
  name text check (char_length(name) <= 50),
  message text not null check (char_length(message) >= 1 and char_length(message) <= 2000),
  created_at timestamptz not null default now(),
  is_read boolean not null default false
);

create table if not exists public.comments (
  id uuid primary key default gen_random_uuid(),
  name text check (char_length(name) <= 50),
  comment text not null check (char_length(comment) >= 1 and char_length(comment) <= 1000),
  created_at timestamptz not null default now(),
  is_approved boolean not null default false
);

alter table public.messages enable row level security;
alter table public.comments enable row level security;

-- 既存ポリシーがあれば外してから作り直す（何度実行してもよい）
drop policy if exists "Anyone can insert messages" on public.messages;
drop policy if exists "No one can read messages via anon" on public.messages;
drop policy if exists "Admins can read messages" on public.messages;
drop policy if exists "Admins can update messages" on public.messages;
drop policy if exists "Admins can delete messages" on public.messages;
drop policy if exists "Anyone can insert comments" on public.comments;
drop policy if exists "Anyone can read approved comments" on public.comments;
drop policy if exists "Admins can update comments" on public.comments;
drop policy if exists "Admins can delete comments" on public.comments;

-- 禍言（非公開メッセージ）：誰でも投函できる／読めるのはログインした管理者だけ
create policy "Anyone can insert messages"
  on public.messages for insert to anon, authenticated with check (true);
create policy "Admins can read messages"
  on public.messages for select to authenticated using (true);
create policy "Admins can update messages"
  on public.messages for update to authenticated using (true) with check (true);
create policy "Admins can delete messages"
  on public.messages for delete to authenticated using (true);

-- テーブル権限（RLSポリシーとは別に必要。2026-12-09の実地テストで不足を確認し追加）
grant usage on schema public to anon, authenticated;
grant insert on public.messages to anon, authenticated;
grant select, update, delete on public.messages to authenticated;
grant insert, select on public.comments to anon;
grant select, insert, update, delete on public.comments to authenticated;

-- 残響（公開コメント）：誰でも投稿できる／公開されるのは承認済みだけ／管理は管理者だけ
create policy "Anyone can insert comments"
  on public.comments for insert to anon, authenticated with check (true);
create policy "Anyone can read approved comments"
  on public.comments for select to anon, authenticated
  using (is_approved = true or auth.role() = 'authenticated');
create policy "Admins can update comments"
  on public.comments for update to authenticated using (true) with check (true);
create policy "Admins can delete comments"
  on public.comments for delete to authenticated using (true);

-- 返答（2026-12-09追加）：管理者が禍言・残響へ返答する。返答は公開される（元の禍言は公開されない）
create table if not exists public.replies (
  id uuid primary key default gen_random_uuid(),
  source text not null check (source in ('message','comment')),
  source_id uuid,
  display_name text check (char_length(display_name) <= 50),
  body text not null check (char_length(body) >= 1 and char_length(body) <= 2000),
  created_at timestamptz not null default now()
);
alter table public.replies enable row level security;
grant select on public.replies to anon, authenticated;
grant insert, update, delete on public.replies to authenticated;
drop policy if exists "Anyone can read replies" on public.replies;
drop policy if exists "Admins can insert replies" on public.replies;
drop policy if exists "Admins can update replies" on public.replies;
drop policy if exists "Admins can delete replies" on public.replies;
create policy "Anyone can read replies"
  on public.replies for select to anon, authenticated using (true);
create policy "Admins can insert replies"
  on public.replies for insert to authenticated with check (true);
create policy "Admins can update replies"
  on public.replies for update to authenticated using (true) with check (true);
create policy "Admins can delete replies"
  on public.replies for delete to authenticated using (true);
