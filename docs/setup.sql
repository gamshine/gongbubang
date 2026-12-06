-- 칠판 공부방: 가족 기록 저장용 테이블과 함수
-- Supabase 대시보드 > SQL Editor 에 통째로 붙여 넣고 Run 하세요.

create table if not exists public.family_state (
  code_hash  text primary key,
  data       jsonb not null,
  updated_at timestamptz not null default now()
);

-- 테이블은 직접 읽고 쓸 수 없게 잠급니다 (정책 없음 = 접근 불가)
alter table public.family_state enable row level security;
revoke all on public.family_state from anon, authenticated;

-- 가족 코드로 기록 읽기
create or replace function public.get_state(code text)
returns jsonb
language sql
security definer
set search_path = public
as $$
  select data from public.family_state
  where code_hash = encode(sha256(convert_to(code, 'UTF8')), 'hex');
$$;

-- 가족 코드로 기록 저장하기
create or replace function public.save_state(code text, payload jsonb)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if length(replace(code, '-', '')) < 12 then
    raise exception 'code too short';
  end if;
  if pg_column_size(payload) > 400000 then
    raise exception 'payload too large';
  end if;
  insert into public.family_state (code_hash, data, updated_at)
  values (encode(sha256(convert_to(code, 'UTF8')), 'hex'), payload, now())
  on conflict (code_hash)
  do update set data = excluded.data, updated_at = now();
end;
$$;

revoke all on function public.get_state(text) from public;
revoke all on function public.save_state(text, jsonb) from public;
grant execute on function public.get_state(text) to anon;
grant execute on function public.save_state(text, jsonb) to anon;
