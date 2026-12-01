-- Bảng lưu bình luận cho trang "Quy trình tư vấn và chốt sale"
-- Chạy một lần trong Supabase: SQL Editor > New query > dán toàn bộ > Run.

create table if not exists public.comments (
  id          uuid primary key default gen_random_uuid(),
  page        text not null,
  section     text,
  quote       text,
  prefix      text,
  suffix      text,
  parent_id   uuid references public.comments(id) on delete cascade,
  author      text not null,
  body        text not null,
  resolved    boolean not null default false,
  created_at  timestamptz not null default now()
);

create index if not exists comments_page_idx on public.comments (page, created_at);

alter table public.comments enable row level security;

-- Cấp quyền rõ ràng cho khách truy cập qua link (cần khi tắt "Grant API access to new tables automatically")
grant usage on schema public to anon;
grant select, insert on public.comments to anon;

-- Người có link được đọc bình luận
create policy "comments_read" on public.comments
  for select to anon using (true);

-- Người có link được thêm bình luận, giới hạn độ dài
create policy "comments_insert" on public.comments
  for insert to anon
  with check (char_length(author) between 1 and 80 and char_length(body) between 1 and 2000);

-- Chỉ cho phép đổi trạng thái "Đã xử lý", không sửa nội dung, không xoá
create policy "comments_resolve" on public.comments
  for update to anon using (true) with check (true);
revoke update on public.comments from anon;
grant update (resolved) on public.comments to anon;
revoke delete on public.comments from anon;
