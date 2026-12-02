-- 조이현(joy) 구분을 entries 테이블에 저장할 수 있게 하는 SQL
-- Supabase > SQL Editor 에서 실행하세요.

-- [1단계] 먼저 이것만 실행해서 현재 제약 조건을 확인합니다. (읽기 전용)
select conname, pg_get_constraintdef(oid) as definition
from pg_constraint
where conrelid = 'public.entries'::regclass and contype = 'c';

-- [2단계] 1단계 결과에 section 이 들어간 줄이 있으면, 아래를 실행하세요.
-- section 관련 check 제약을 지우고 joy 를 포함해 다시 만듭니다. 데이터는 바뀌지 않습니다.
do $$
declare c record;
begin
  for c in
    select conname from pg_constraint
    where conrelid = 'public.entries'::regclass and contype = 'c'
      and pg_get_constraintdef(oid) ilike '%section%'
  loop
    execute format('alter table public.entries drop constraint %I', c.conname);
  end loop;
end $$;

alter table public.entries
  add constraint entries_section_check
  check (section in ('income','saving','fixed','food','living','life','joy','etc'));
