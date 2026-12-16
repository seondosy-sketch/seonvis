-- 프로젝트 List 2027년 전환 (2026-12-16) — projects 행마다 "어느 해 List에 보이는지"를 적는다
--
-- 왜 projects를 보관 표(project_archive)로 옮기지 않나:
--   2021~2025년은 엑셀을 옮겨 담았지만, 2026년 건은 주간·월간보고, 출근부, 숙소, 연장근무, 면접 DB,
--   구글 캘린더가 projects를 날짜 기준으로 함께 읽는다. 행을 옮기거나 지우면 그 화면들이 바뀐다.
--   그래서 projects는 그대로 두고, 프로젝트 List(화면·엑셀 출력)만 이 칸으로 거른다.
--
-- 규칙:
--   - 지금 있는 행은 전부 2026년 대장 → {2026}
--   - 그중 오늘 '진행중'인 건(결과가 아직 없는 건)은 2027년 List에도 보인다 → {2026,2027}
--     같은 행이라 2027년 화면에서 결과를 적으면 2026년 화면에도 그대로 보인다(연동).
--     이월 여부는 이 마이그레이션을 실행한 날의 상태로 한 번 정한다 — 나중에 결과가 나와도 2027년에서 빠지지 않는다.
--   - 새로 등록하는 건은 기본값 {2027}. 화면은 보고 있는 해를 직접 넣는다(app/(dashboard)/projects/page.tsx).
--     미래봇 등록(app/api/chat/execute)처럼 연도를 안 넣는 곳은 기본값을 쓴다.
--     → 2028년으로 넘길 때는 기본값을 {2028}로 바꾸고, 그날 진행중인 건에 2028을 더한다(아래 3번과 같은 식).
--
-- '진행중' 판정은 lib/projectStatus.ts computeProjectStatus와 같다:
--   status_override가 있으면 그 값 → 참여사에 드랍/드롭 → 취소 → 낙찰사 '선' → 수주
--   → 낙찰사가 비었거나 'nan' → 진행중 → 그 밖 → 탈락
--
-- 실행 전 미리보기: 아래 "0. 미리보기"만 따로 돌려 이월될 건을 확인한다.
-- 되돌리기: alter table public.projects drop column ledger_years;  (다른 데이터는 건드리지 않는다)

-- 0. 미리보기 (읽기 전용) — 2027년으로 이월될 건
-- select project_number, name, evaluation, participants, status_override
-- from public.projects
-- where coalesce(nullif(status_override, ''),
--         case when participants like '%드랍%' or participants like '%드롭%' then '취소'
--              when evaluation = '선' then '수주'
--              when evaluation is null or btrim(evaluation) = '' or lower(btrim(evaluation)) = 'nan' then '진행중'
--              else '탈락' end) = '진행중'
-- order by project_number;

begin;

-- 1. 칸 추가 — 기존 행은 잠깐 빈 배열
alter table public.projects add column if not exists ledger_years integer[] not null default '{}';

-- 2. 지금 있는 행은 전부 2026년 대장
update public.projects set ledger_years = array[2026] where ledger_years = '{}';

-- 3. 오늘 진행중인 건은 2027년에도 보이게
update public.projects
set ledger_years = array[2026, 2027]
where ledger_years = array[2026]
  and coalesce(nullif(status_override, ''),
        case when participants like '%드랍%' or participants like '%드롭%' then '취소'
             when evaluation = '선' then '수주'
             when evaluation is null or btrim(evaluation) = '' or lower(btrim(evaluation)) = 'nan' then '진행중'
             else '탈락' end) = '진행중';

-- 4. 앞으로 등록하는 건은 2027년 대장
alter table public.projects alter column ledger_years set default array[2027];

create index if not exists idx_projects_ledger_years on public.projects using gin (ledger_years);

commit;

-- 확인: 연도별 건수 (2026 = 전체, 2027 = 이월된 진행중 건)
-- select y, count(*) from public.projects, unnest(ledger_years) y group by y order by y;
