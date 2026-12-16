# 데이터베이스 (Supabase)

## 테이블 목록

| 테이블 | 용도 |
|---|---|
| `projects` | 프로젝트 마스터 (입찰 현황) |
| `project_tooltips` | 프로젝트 공고 상세 정보 |
| `project_notes` | 셀 단위 메모 |
| `performing_projects` | 주간보고용 수행 프로젝트 |
| `expected_projects` | 주간보고용 발주예상 프로젝트 |
| `weekly_meta` | 주간보고 교육참가자/기타 메타 |
| `allowed_users` | 접근 허용 사용자 목록 |
| `overtime_employees` | 직원 목록 (연장근무·휴가관리 공용) |
| `overtime_employee_tasks` | 직원별 기본업무내용(자주 쓰는 업무) 목록 — 근무입력 드롭박스 기초자료 |
| `overtime_projects` | 연장근무 관리용 프로젝트 목록 (입찰 현황 `projects`에서 자동 동기화 + 수동 등록) |
| `overtime_project_members` | 프로젝트별 담당직원 배정 (체크) — 향후 프로젝트별 인원·근무일 표기 기초자료 |
| `overtime_work_records` | 연장근무 업무 1건 = 행 1개 (핵심 테이블) |
| `leave_types` | 휴가 유형 (연차/반차/경조 등, 차감 여부·단위) |
| `annual_leave_balances` | 직원·연도별 연차 부여(기본+조정) |
| `annual_leave_balance_history` | 연차 부여/조정 수정 이력 |
| `leave_records` | 휴가 1건 (원본) |
| `leave_record_dates` | 휴가의 날짜별 전개 — 집계·중복검증·월 셀 상세의 기준 |
| `holidays` | 법정공휴일 + 회사휴무 (차감 제외일, 오프라인 동작) |
| `engineer_contacts` | 기술인 주소록 (외부 기술인력 풀 — 내부 직원과 별도) |
| `engineer_specialties` | 기술인 전문분야 마스터 |
| `engineer_contact_specialties` | 기술인별 전문분야 다중 지정 |
| `engineer_sync_logs` | 향후 엑셀 동기화 실행 이력 (구조 예약) |
| `sites` | 현장 현황 (현재 운영 중인 현장 기본정보 대장) |
| `site_sync_logs` | 향후 엑셀 동기화 실행 이력 (구조 예약) |
| `project_participants` | 기술인 출근부 — 프로젝트 참여기술인 (projects × engineer_contacts 연결) |
| `attendance_records` | 기술인 출근부 — 출근기록 핵심 테이블 (레코드 존재 = 출근) |
| `attendance_month_closures` | 기술인 출근부 — 월 마감(마감 시도마다 버전이 쌓이는 append-only 이력) |
| `attendance_closure_snapshot_rows` | 기술인 출근부 — 마감 시점 스냅샷 |
| `project_change_history` | 기술인 출근부 — 프로젝트 변경이력(재공고/변경공고/취소 등의 공식 원본) |
| `attendance_audit_log` | 기술인 출근부 — 마감취소·과거기록수정 등 감사이력 |
| `project_participant_links` | 기술인 출근부 — Project List 슬롯(director/staff_*) ↔ engineer_contacts 확정 연결(Phase 3) |
| `lodging_hotels` | 숙박관리 — 숙소 마스터(자주 쓰는 호텔의 이름/기본단가/주소/연락처) |
| `lodging_records` | 숙박관리 — 숙박 예약 및 정산 핵심 테이블 (대표 이용자 1명당 1행) |
| `widget_tokens` | 홈화면 위젯 — 사용자별 위젯 이미지 접근 토큰 |
| `google_calendar_connection` | Google Calendar 연동 — 연결 정보(대상 캘린더·색상 매핑·상태) |
| `project_calendar_events` | Google Calendar 연동 — Hub 일정 ↔ Google 이벤트 연결 |

---

## projects

프로젝트 입찰 현황 마스터 테이블.

| 컬럼 | 타입 | 설명 |
|---|---|---|
| `id` | uuid PK | |
| `project_number` | text default `''` | 프로젝트 번호 (예: A001) |
| `type` | text, CHECK(`면접`\|`SOQ`\|`종심제`\|`TP`\|`PQ`\|`기타`\|`''`) | |
| `client` | text default `''` | 발주처 |
| `name` | text | 용역명 |
| `fee` | numeric (nullable) | 용역비(억) |
| `tp_score` | text default `''` | TP 점수 |
| `duration_days` | text default `''` | 용역 기간 |
| `announce_date` | text (nullable) | 공고일. **이 컬럼만 아직 text**(YYYY-MM-DD 저장) |
| `submit_date` | **date** (nullable) | 제출일 |
| `interview_date` | **date** (nullable) | 발표/면접일. `interview_written`이 true면 비워 둔다 |
| `interview_written` | boolean not null default `false` | 발표(면접) 없이 **서면평가**만 하는 공고. 마이그레이션 `supabase/migration_project_interview_written.sql` |
| `bid_date` | **date** (nullable) | 개찰일 |
| `status` | text default `'진행중'`, CHECK(`진행중`\|`수주`\|`탈락`\|`취소`) | 실제 저장되는 상태 컬럼(아래 참고) |
| `result_score` | text default `''` | 결과 점수 |
| `evaluation` | text default `''` | 낙찰사 ("선"=자사 수주) |
| `award_fee` | numeric (nullable) | 낙찰 금액 |
| `participants` | text default `''` | 참여사 ("드랍"/"드롭" 포함 시 취소 처리) |
| `participation_ratio` | text default `''` | 참여 비율 |
| `director` | text default `''` | 단장 |
| `status_override` | text (nullable) | 수동 상태 지정 ("취소" 등) |
| `staff_arch` / `staff_civil` / `staff_mech` / `staff_safety` | text default `''` | 건축/토목/기계/안전 담당자 |
| `note` | text default `''` | 비고 |
| `ledger_years` | integer[] default `{2027}` | 이 행이 보이는 프로젝트 List 연도. 해를 넘긴 진행중 건은 두 해(예: `{2026,2027}`). 주간·월간보고 등 다른 화면은 이 칸을 보지 않는다 — `supabase/migration_project_ledger_years.sql` |
| `created_at` / `updated_at` | timestamptz | |

> **2026-07-21 실제 DB 재확인 결과 정정**: 이 섹션은 한동안 `submit_date`/`interview_date`/`bid_date`를
> text("YYYY-MM-DD 또는 M/D", "서면"/"추후" 같은 비날짜 텍스트 허용)로, `status`는 저장 컬럼 없이
> 클라이언트에서만 계산하는 값으로 문서화하고 있었다. Supabase(`seonvis` 프로젝트)를 `list_tables`로
> 직접 조회한 결과 **셋 다 실제로는 `date` 타입이고, `status`는 CHECK 제약이 있는 실제 저장 컬럼**임을
> 확인해 위 표를 정정했다(기술인 출근부 Phase 1 검토 중 발견, `docs/attendance/01-current-analysis.md`).
> `announce_date`만 아직 text로 남아있다.

**상태 계산 로직 (computeStatus, `app/(dashboard)/projects/page.tsx`)** — 계산 결과를 화면 표시뿐 아니라 실제 `status` 컬럼에 저장한다(위 정정 참고. 계산 자체는 여전히 클라이언트에서 하고, 저장 시점에 그 결과값을 컬럼에 함께 써넣는 방식):
```
status_override 있으면 → 그 값 사용
participants에 "드랍"/"드롭" 포함 → "취소"
evaluation === "선" → "수주"
evaluation(낙찰사) 비어있으면 → "진행중"  (결과 등급은 판정에 쓰지 않음, 2026-11-10 변경)
나머지(타사 낙찰) → "탈락"
```
`lib/projectStatus.ts`의 `computeProjectStatus`/`categorizeProject`는 이름이 비슷하지만 **다른 용도**(주간보고 `performing_projects` 행 분류)의 별도 함수다 — 아래 참고.

**서면평가(`interview_written`) 표시** — 판정은 `lib/projectStatus.ts`의 `isWrittenEvaluation()` 하나로 통일한다.
- `projects.interview_date`는 `date` 타입이라 "서면" 같은 텍스트를 저장할 수 없다. 그래서 서면평가 여부는 별도 boolean 컬럼 `interview_written`이 정식 출처이고, true면 `interview_date`는 비워 저장한다(프로젝트 List 입력 폼의 발표/면접일 칸에서 "날짜 지정 / 서면평가"를 고른다).
- `isWrittenEvaluation()`은 `interview_written`이 없을 때 발표일 칸의 옛 표기("서면"/"서면평가")도 서면평가로 받아준다. 이 경로가 필요한 이유는 **`performing_projects.interview_date`가 실제 `text` 타입**이고, 주간보고 화면에서 사용자가 직접 추가·수정한 "수동 추가 행"에는 지금도 그런 글자가 들어올 수 있기 때문이다.
- 월간보고는 예전에 `project_tooltips.interview_time`에 적힌 "서면평가"를 보고 판정했다. 그 폴백은 `formatMonthlyInterview()`에 남겨뒀지만, 정식 경로는 `interview_written`이다(마이그레이션이 기존 데이터를 이 컬럼으로 옮긴다).
- 기술인 출근부는 `projects.interview_date`만 참조하므로 서면평가 건은 지금까지처럼 "면접일 없음"으로 처리된다 — 별도 영향 없음.

---

## project_tooltips

공고 상세 정보. `projects`와 1:1 관계 (`project_number` FK).

| 컬럼 | 타입 | 설명 |
|---|---|---|
| `id` | uuid PK | |
| `project_number` | text UNIQUE | projects 참조 |
| `location` | text | 위치 |
| `area` | text | 면적 |
| `scale` | text | 규모 |
| `est_cost` | text | 추정 금액 |
| `designer` | text | 설계사 |
| `builder` | text | 시공사 |
| `score_dist` | text | 점수 배분 |
| `competitors` | text | 경쟁사 |
| `proposal_p` | text | 제안서 페이지 수 |
| `self_intro_p` | text | 자기소개서 페이지 수 |
| `ppt_p` | text | PPT 페이지 수 |
| `pq_date` | text | PQ 제출일 |
| `soq_date` | text | SOQ 제출일 |
| `interview_time` | text | 면접 시간 |
| `notify_date` | text | 결과 통보일 |
| `announcement` | text | 공고 내용 (긴 텍스트) |

---

## project_notes

프로젝트 List의 특정 셀에 달린 메모. 달력 hover 툴팁에도 사용.

| 컬럼 | 타입 | 설명 |
|---|---|---|
| `id` | uuid PK | |
| `project_number` | text | projects 참조 |
| `field` | text | 컬럼 이름: `client`, `submit_date`, `interview_date`, `bid_date`, `competitors` |
| `note` | text | 메모 내용 |
| `updated_at` | timestamptz | |
| UNIQUE | (project_number, field) | 중복 방지 |

**upsert 방식**: `onConflict: 'project_number,field'`

---

## performing_projects

주간보고의 "수행 프로젝트" 섹션 저장.

| 컬럼 | 타입 | 설명 |
|---|---|---|
| `id` | uuid PK | |
| `week` | text | ISO 주차 (예: "2026-W26") |
| `status` | text | "개찰" 또는 "진행중" |
| `name` | text | 용역명 |
| `director` | text | 단장 |
| `submit_date` | text | 제출일 (M/D 형식) |
| `interview_date` | text | 발표/면접일 |
| `result_date` | text | 개찰일 |
| `fee` | numeric | 용역비(억) |
| `note` | text | 내용 (자동: 직원 배치 정보) |
| `sort_order` | integer | 정렬 순서 |

---

## expected_projects

주간보고의 "발주예상 프로젝트" 섹션 저장.

| 컬럼 | 타입 | 설명 |
|---|---|---|
| `id` | uuid PK | |
| `week` | text | ISO 주차 |
| `name` | text | 용역명 |
| `client` | text | 발주청 |
| `director` | text | 단장 |
| `project_cost` | text | 사업비(억) |
| `order_month` | text | 발주 월 |
| `fee` | text | 용역비(억) |
| `note` | text | 내용 |
| `sort_order` | integer | 정렬 순서 |

---

## weekly_meta

주간보고의 교육참가자/기타 메타 정보.

| 컬럼 | 타입 | 설명 |
|---|---|---|
| `id` | uuid PK | |
| `week` | text UNIQUE | ISO 주차 |
| `education_note` | text | 교육 비고 |
| `edu_chief` | text | 책임 담당자 |
| `edu_arch` | text | 건축 담당자 |
| `edu_civil` | text | 토목 담당자 |
| `edu_safety` | text | 안전 담당자 |
| `edu_mech` | text | 기계 담당자 |
| `other_note` | text | 기타 사항 |

---

## allowed_users

서비스 접근 허용 사용자 목록.

| 컬럼 | 타입 | 설명 |
|---|---|---|
| `id` | uuid PK | |
| `email` | text UNIQUE | 소문자 이메일 |
| `note` | text default `''` | 관리자가 남기는 식별 메모(소속·직급·용도 등). 마이그레이션 `supabase/migration_allowed_user_note.sql` |
| `is_admin` | boolean default `false` | |
| `added_by_email` | text (nullable) | **누가 승인했는지** — 관리자 화면에 "○○님이 승인"으로 표시 |
| `menu_permissions` | jsonb | 항목별 권한 `{키: 'none'\|'read'\|'write'}`. 키는 `lib/menuConfig.ts`, 없으면 write. none=사이드바 숨김, read=조회만(수정 UI 숨김). RLS도 이 값을 강제한다(`migration_menu_permission_function.sql`) |
| `can_close_attendance` | boolean default `false` | 기술인 출근부 월 마감/마감취소 전용 권한 |
| `hidden_menu_items` | text[] | **deprecated** — menu_permissions로 이관됨. 코드에서 더 이상 읽지 않음 |
| `created_at` | timestamptz | |

> **2026-08-01 실제 DB 확인 결과 정정**: 이 표에 `name` 컬럼이 있다고 적혀 있었으나 **실재하지 않는다**
> (`information_schema.columns` 직접 조회). 그래서 관리자 화면은 이메일만 보여줄 수 있었고, 시간이
> 지나면 누구인지 알 수 없었다 — 이 문제 때문에 `note`를 추가했다. 실제로 있는데 빠져 있던
> `is_admin`/`added_by_email`/`can_close_attendance`도 함께 표에 넣었다.

**사용자 식별 메모(`note`)**: 자유 텍스트다. 이름 하나로 구조화하지 않은 이유는 실제로 필요한 게
"제안서팀 김OO 대리 — 출근부만 사용" 같은 맥락이기 때문이다. 승인 요청(`access_requests`)을 승인하면
신청자가 적은 `name`/`reason`이 `"이름 — 사유"` 형태로 초기값이 되고, 이미 메모가 있으면 덮어쓰지
않는다(`app/api/admin/access-requests/route.ts`).

**주의**: 관리자는 이 테이블의 `is_admin = true` 행이다(행이 있어야 함, 전체 쓰기 권한). 환경변수 `ADMIN_EMAILS`는 2026-10부터 관리자 권한을 주지 않는다 — 운영 적용 전 `supabase/verify/admin_flag_preflight.sql`로 관리자 행을 확인한다.

---

## overtime_employees

직원 목록 — 연장근무와 휴가관리가 **공용**으로 쓴다. `docs/overtime.md`, `docs/leave-management/` 참고.

| 컬럼 | 타입 | 설명 |
|---|---|---|
| `id` | uuid PK | |
| `name` | text UNIQUE | 이름 |
| `position` | text | 직급 |
| `is_active` | boolean | 재직여부 — 퇴사해도 행은 삭제하지 않고 false로만 변경 (과거 기록 보존) |
| `sort_order` | integer | 좌측 직원 목록 정렬순서 |
| `hire_date` | date (nullable) | 입사일 — 휴가관리 연차 설정 모달에서 편집 (`migration_leave.sql`) |
| `resign_date` | date (nullable) | 퇴사일. 재직 중이면 null |
| `created_at` | timestamptz | |

---

## overtime_employee_tasks

직원별 기본업무내용(자주 쓰는 업무) 목록. `overtime_employees`의 하위 데이터로, 근무입력 화면에서
업무내용을 드롭박스로 고를 수 있게 하는 기초자료다 (드롭박스 연동 자체는 별도 단계).

| 컬럼 | 타입 | 설명 |
|---|---|---|
| `id` | uuid PK | |
| `employee_id` | uuid FK → overtime_employees, ON DELETE CASCADE | |
| `task_name` | text | 업무내용 (직원별 UNIQUE) |
| `sort_order` | integer | 정렬순서 |
| `created_at` | timestamptz | |

**마이그레이션**: `supabase/migration_overtime_employee_tasks.sql`

---

## overtime_projects

연장근무 관리용 프로젝트 목록. 입찰 현황 `projects`와 겹치는 프로젝트는
`lib/overtime/sync.ts`가 자동 등록/갱신한다(공고일~발표일 기간 기준, 단방향 동기화 —
`docs/overtime.md`의 "입찰 프로젝트 자동 연계" 참고). 수동 등록도 여전히 가능하다.

| 컬럼 | 타입 | 설명 |
|---|---|---|
| `id` | uuid PK | |
| `name` | text | 프로젝트명. 연계 행은 `projects.name` 미러라 UNIQUE 아님 (구 UNIQUE 제약은 연계 도입 때 제거) |
| `status` | text | `진행중` 또는 `종료`. 종료된 프로젝트는 신규 업무 등록 시 선택 목록에서 제외. 연계 행은 입찰 상태가 `진행중`일 때만 `진행중`, 그 외(수주/탈락/취소)는 `종료`로 동기화 |
| `sort_order` | integer | |
| `start_date` | date (nullable) | 프로젝트 시작일. 연계 행은 공고일(`announce_date`)로 동기화 |
| `end_date` | date (nullable) | 프로젝트 종료일. 연계 행은 발표일(`interview_date`)로 동기화 — 발표일이 없으면 null(종료일 없이 계속 표기) |
| `source_project_id` | uuid FK → projects, ON DELETE SET NULL (nullable) | 입찰 연계 원본. null이면 수동 프로젝트. partial UNIQUE(중복 동기화 방지) |
| `created_at` | timestamptz | |

**마이그레이션**: `supabase/migration_overtime.sql` + `supabase/migration_overtime_project_dates.sql` (시작일/종료일 추가)

---

## overtime_project_members

프로젝트별 담당직원 배정. 프로젝트 관리 화면에서 체크로 지정하며, 실제 근무 이력
(`overtime_work_records`)과 별개의 "배정" 정보다 — 향후 프로젝트별 인원을 나열해 근무일을
표기하는 화면의 기초자료.

| 컬럼 | 타입 | 설명 |
|---|---|---|
| `id` | uuid PK | |
| `project_id` | uuid FK → overtime_projects, ON DELETE CASCADE | |
| `employee_id` | uuid FK → overtime_employees, ON DELETE CASCADE | |
| `created_at` | timestamptz | |
| UNIQUE | (project_id, employee_id) | 중복 배정 방지 |

**마이그레이션**: `supabase/migration_overtime_project_members.sql`

---

## overtime_work_records

연장근무의 핵심 테이블. **"직원 1명 + 날짜 1개 + 프로젝트 1개 + 업무 1개 = 행 1개"** 단위를 절대 어기지 않는다.
총 연장시간·건수 컬럼은 두지 않고, 화면(월간 그리드 셀 "6h (3)")은 항상 이 테이블을
`employee_id` + `work_date`로 `SUM(hours)` / `COUNT(*)` 해서 구한다.

| 컬럼 | 타입 | 설명 |
|---|---|---|
| `id` | uuid PK | |
| `employee_id` | uuid FK → overtime_employees, ON DELETE RESTRICT | |
| `project_id` | uuid FK → overtime_projects, ON DELETE RESTRICT | |
| `work_date` | date | 업무 수행일 |
| `task_description` | text | 업무내용 |
| `start_time` | text | `"HH:mm"` (예: `"18:00"`) |
| `end_time` | text | `"HH:mm"`. 자정을 넘기면 `"24:00"` 이상으로 표기 (예: 21:00~24:00) |
| `hours` | numeric(4,2) | 인정시간. 저장 시점에 계산해 저장 (매 조회마다 재계산하지 않고 `SUM()`으로 바로 집계하기 위함) |
| `break_hours` | numeric(3,1) (nullable) | 휴게시간. 팝오버 입력은 명시값(인정 = 종료−시작−휴게, 1시간 절삭), null은 기존 방식(식사시간 자동 차감) 레코드 |
| `note` | text | 비고 |
| `created_at` | timestamptz | |
| `updated_at` | timestamptz | |

**인덱스**: `(employee_id, work_date)`, `(work_date)`, `(project_id)` — 월간 그리드 조회·대시보드 집계용.

**마이그레이션**: `supabase/migration_overtime.sql`

---

## Supabase 클라이언트 구분

| 파일 | 용도 | 주의 |
|---|---|---|
| `lib/supabase.ts` | 주간보고 도메인 타입만 제공 (레거시 anon 클라이언트는 제거됨 — localStorage 세션이라 토큰 만료 시 RLS에 걸려 빈 결과가 돌아오는 버그가 있었음) | 클라이언트 생성 금지 |
| `lib/supabase-browser.ts` | `createSupabaseBrowserClient()` — Client Component용 | 세션 쿠키 자동 처리 |
| `lib/supabase-server.ts` | `createSupabaseServerClient()` — Server Component/API Route용 | `await` 필요 |
| `lib/supabase-admin.ts` | Service role — RLS 우회, **서버 사이드 전용** | 클라이언트 노출 금지 |

---

## 휴가관리 테이블 (leave_*)

상세 설계는 [docs/leave-management/03-data-model.md](./leave-management/03-data-model.md) 참고.
핵심 원칙: 월별/연간 사용일수·잔여 연차는 저장하지 않고 항상 `leave_record_dates`에서 계산.

- `leave_types(id, name, deducts_annual_leave, default_deduction_unit, is_active, sort_order)` — 기본 8종 시드
- `annual_leave_balances(id, employee_id FK, year, granted_days, adjustment_days, adjustment_reason, updated_at)` — UNIQUE(employee_id, year). 최종 = granted + adjustment (계산값)
- `annual_leave_balance_history(id, employee_id, year, previous/new_granted_days, previous/new_adjustment_days, reason, changed_at)` — 연차 설정 저장 시 앱이 1행씩 기록
- `leave_records(id, employee_id FK, leave_type_id FK, start_date, end_date, start/end_day_unit(full|am|pm), total_calendar_days, deducted_days, memo)` — 몇 박은 total_calendar_days-1로 파생
- `leave_record_dates(id, leave_record_id FK CASCADE, leave_date, day_unit, deducted_days, is_weekend, is_holiday, holiday_name)` — 기간 내 모든 달력 날짜 저장(주말·공휴일 차감 0), 공휴일 여부는 저장 시점 스냅샷. 수정 시 전체 삭제 후 재생성
- `holidays(id, holiday_date UNIQUE, name, holiday_type: 법정공휴일|회사휴무)` — 2026년 법정공휴일 시드, `/api/holidays`로 연도별 불러오기 가능

**마이그레이션**: `supabase/migration_leave.sql` (overtime_employees의 hire_date/resign_date 추가 포함)

---

## 기술인 주소록 테이블 (engineer_*)

상세 설계는 [docs/engineer-address-book/03-data-model.md](./engineer-address-book/03-data-model.md) 참고.
외부 기술인력 풀(667명 규모)이라 팀 내부용 `overtime_employees`와 별도 테이블.

- `engineer_contacts(id, engineer_no identity UNIQUE, employee_id FK→overtime_employees SET NULL, name, rank, position, company, mobile_phone, office_phone, email, region, address, employment_status(재직|퇴직|비활성), joined_date, retired_date, memo, is_favorite)` — engineer_no는 향후 Excel 내보내기/동기화의 1순위 매칭 키. 비활성이 소프트 삭제 역할. 인덱스: name, mobile_phone, region, employment_status
- `engineer_specialties(id, name UNIQUE, is_active, sort_order)` — 전문분야 마스터, 12종 시드
- `engineer_contact_specialties(contact_id FK CASCADE, specialty_id FK RESTRICT, UNIQUE쌍)` — 다중 지정
- `engineer_sync_logs(executed_at, file_name, added/updated/deactivated/error_count, note)` — 향후 엑셀 동기화 실행 이력 (구조 예약, MVP 미사용)

**마이그레이션**: `supabase/migration_engineers.sql` / **초기 시드**: `supabase/seed_engineers.sql` (address book.xls 667건 1회 이관)

---

## 현장 현황 테이블 (sites)

상세 설계는 [docs/site-status/04-data-model.md](./site-status/04-data-model.md) 참고.
월별 배치/스냅샷은 다루지 않는다 — 현재 운영 중인 현장 기본정보 단일 대장.

- `sites(id, site_code identity UNIQUE, original_site_name, site_name, source_category(건진법|주택법|건축법|전통소, 원본), legal_category(건설기술진흥법|주택법|건축법|분리발주(전기·통신·소방), 표준 표시값), manager_name, contractor, site_phone_raw(원본 보존), site_landline(추출), manager_mobile(추출), phone_uncertain, site_address, office_address, region, start_date, planned_completion_date, manual_status(nullable=자동), memo, is_favorite, active)` — active가 소프트 삭제 역할, deleted_at 없음. site_code는 향후 Excel 동기화 1순위 매칭 키
- `site_sync_logs(executed_at, file_name, added/updated/deactivated/error_count, note)` — 향후 엑셀 동기화 실행 이력 (구조 예약, MVP 미사용)

**마이그레이션**: `supabase/migration_sites.sql` (스키마만, 개인정보 없음). **89건 초기 데이터**는 구현 시점 1회성 로컬 스크립트가 `Project Portfolio.xlsx`(건진법·주택법·건축법·전통소 4개 시트만, 숨김 월별 시트 제외)를 직접 읽어 Supabase REST로 삽입 — 개인정보 포함 시드는 저장소에 커밋하지 않는다.

---

## 기술인 출근부 테이블 (Phase 1 — attendance_*, project_participants, project_change_history)

상세 설계는 [docs/attendance/03-data-model.md](./attendance/03-data-model.md) 참고.
핵심 원칙: `attendance_records`는 "기술인 1명 + 날짜 1개 + 프로젝트 1개 = 행 1개"이며, **레코드 존재 자체가 출근을
의미한다**(미출근 날짜는 행을 만들지 않음 — 연장근무 `overtime_work_records`와 동일 철학). 과거 기록 보존은
"유효기간이 있는 `project_participants`(운영 데이터) + 월 마감 시 `attendance_closure_snapshot_rows`(고정 데이터)"
하이브리드로 처리하고, 재공고/변경공고/취소 여부는 `projects`에 별도 컬럼을 두지 않고 `project_change_history`를
공식 원본으로 삼는다.

- `project_participants(id, project_id FK→projects RESTRICT, engineer_id FK→engineer_contacts RESTRICT, role, specialty_id FK→engineer_specialties RESTRICT, is_director, participation_start, participation_end, status(진행중|종료), sort_order, created_at, updated_at)` — partial UNIQUE(project_id, engineer_id) WHERE status='진행중'(활성 참여 중복 방지, 과거 참여는 허용). role/specialty를 키에 포함하지 않는 이유: 첨부 엑셀 84개 프로젝트 전수 + 실제 `projects` 60건(director가 staff_*와 동일한 사례 검색) 둘 다 "한 기술인=한 프로젝트에서 한 역할"만 확인되어, 굳이 role/specialty까지 유니크 키에 넣지 않았다. 직책·분야·단장여부·참여기간처럼 과거 표시에 영향을 주는 변경은 기존 행을 종료하고 새 행을 추가하는 방식으로 이력을 보존한다(덮어쓰지 않음).
- `attendance_records(id, project_id, engineer_id, participant_id FK→project_participants RESTRICT, work_date, status('present'만 사용 — 향후 absent/leave/business_trip/excluded로 확장 가능한 문자열 컬럼), created_by, updated_by, created_at, updated_at, note)` — UNIQUE(project_id, engineer_id, work_date). 인덱스: (engineer_id, work_date), (project_id, work_date), (work_date). **`closure_id` 컬럼은 두지 않는다** — 마감취소→재마감이 반복될 때마다 이 컬럼을 새 버전으로 다시 써야 하는 위험이 있어(검토 후 제거), 대신 `work_date`에서 회계기간 라벨을 역산(`lib/attendance/closureLifecycle.ts`의 `periodLabelForDate`)해 `attendance_month_closures`를 조회하는 방식으로 잠금 여부를 판단한다.
- `attendance_month_closures(id, period_year, period_month(1~12 사람이 읽는 라벨 — `lib/overtime/summary.ts`의 payPeriodDays가 쓰는 0-indexed month와 다르므로 변환은 반드시 `lib/attendance/period.ts`를 거친다), version, status(closed|reopened), closed_by, closed_at, reopened_by, reopened_at, reopen_reason, created_at)` — **"기간당 1행"이 아니라 "마감 시도(버전)당 1행"**인 append-only 이력이다(검토 후 변경). UNIQUE(period_year, period_month, version). 같은 기간을 마감→마감취소→재마감하면 version 1, 2, 3...으로 새 행이 쌓이고 이전 버전 행은 지우지 않는다 — 그 기간의 "현재" 상태는 version이 가장 큰 행으로 판단한다(`lib/attendance/closureLifecycle.ts`의 `currentClosureStatus`).
- `attendance_closure_snapshot_rows(id, closure_id FK CASCADE, project_id, project_name_snapshot, participant_id, engineer_id, name_snapshot, role_snapshot, specialty_snapshot, is_director_snapshot, sort_order, attendance_dates date[], present_count, note_snapshot)` — 마감 시점 값을 통째로 얼려 Project List가 나중에 바뀌어도 과거 출력물이 재현되게 한다. UNIQUE(closure_id, participant_id) — `closure_id`가 마감 "버전"의 id를 가리키므로 재마감으로 새 버전이 생겨도 이전 버전의 스냅샷 행은 그대로 남는다. CHECK(present_count = cardinality(attendance_dates)) + 중복 날짜 방지 트리거로 배열 무결성을 DB 레벨로도 강제한다("기간 내 날짜인지"는 회계기간 규칙이 JS에만 있어 SQL로 재검증하지 않고 생성 함수(`lib/attendance/snapshotBuilder.ts`)가 예외를 던져 보장한다).
- `project_change_history(id, project_id FK→projects RESTRICT, change_type(director_change|participant_change|cancelled|reannounced|amended|announce_date_change|interview_date_change|field_change|other), change_date, before_value, after_value, memo, created_by, created_at)` — 재공고/변경공고/공고취소 여부의 공식 원본(사용자 확정). 월별 화면·출력의 "비고"는 이 테이블을 기간별로 조회해 조립한다(`lib/attendance/changeHistoryFormat.ts`), 별도 비고 테이블을 두지 않는다.
- `attendance_audit_log(id, action_type(closure_reopen|past_record_edit|out_of_period_check|other), table_name, record_id, actor, reason, before_data jsonb, after_data jsonb, created_at)` — 마감취소·과거기록수정·기간외 입력 전용 범용 감사 로그.
- `allowed_users.can_close_attendance`(boolean, default false) — 월 마감/마감취소 전용 권한(사용자 확정 #6). 기존 `menu_permissions`(none/read/write)와 별개이며, 관리자(`allowed_users.is_admin = true`)는 이 컬럼과 무관하게 항상 가능(`ADMIN_EMAILS`는 인가에 쓰지 않음).

**마이그레이션**: `supabase/migration_attendance.sql`. 순수 계산 로직(기간 계산·체크기간 검증·마감 전 검증·비고 조립)은 `lib/attendance/*.ts` + `lib/attendance/*.test.ts`(Vitest) 참고 — 이 코드베이스 관례상 쿼리 레이어(`queries.ts`)를 두지 않으므로 실제 Supabase 호출은 Phase 2 이후 화면 컴포넌트 안에 직접 작성한다.

### Phase 3 — Project List 자동연계(`project_participant_links`, 아직 실사용 DB 미적용)

상세 설계는 [docs/attendance/03-data-model.md §12](./attendance/03-data-model.md#12-project_participant_links--project-list-자동연계-phase-3-사용자-지시-반영) 참고.

- `project_participant_links(id, project_id FK→projects CASCADE, source_slot(director|staff_arch|staff_civil|staff_mech|staff_safety), source_name_snapshot, engineer_id FK→engineer_contacts RESTRICT not null, participant_id FK→project_participants SET NULL nullable, link_status(자동연결|연결완료), created_at, updated_at)` — UNIQUE(project_id, source_slot) + UNIQUE(participant_id) WHERE NOT NULL. `project_participants`는 확정된 참여기술인만 저장하는 테이블로 그대로 두고, 아직 미확정인 슬롯(동명이인/주소록미등록/신규연결예정)은 이 테이블에 행을 두지 않는다 — 매번 `projects` 현재 텍스트 + `engineer_contacts`로 순수 계산(`lib/attendance/engineerLink.ts`).
- 신규 RPC: `attendance_confirm_participant_link`(슬롯 최초 확정), `attendance_reassign_engineer`(출근기록 있는 일반 참여자의 연결 기술인 교체 — "종료+신규" 패턴, 링크도 같은 트랜잭션에서 함께 이동). `attendance_replace_director`는 시그니처를 유지한 채 "옛 단장 링크를 새 단장 참여행으로 이동" 로직만 추가.
- 참여기간 상속 확장: `participation_start`도 `participation_end`처럼 NULL이면 Project List(`announce_date`)를 상속하도록 `lib/attendance/participantPeriod.ts`를 확장(컬럼 추가 없음).
- 백그라운드 자동 동기화(`lib/attendance/autoSync.ts`, 2026-07-22 추가): 후보 1명인 슬롯은 사용자가 동기화 버튼을 누르기 전에 페이지 로드 시점에 자동 반영. 개찰일(`projects.bid_date`, 기존 컬럼 재사용)이 지난 프로젝트, 상태가 '취소'인 프로젝트는 대상 제외.
- 단장 자동 교체(2026-10-20 추가): director 슬롯이 원본변경이고 새 이름의 후보가 1명이면 `attendance_replace_director`로 자동 교체 후 링크 `source_name_snapshot`을 갱신한다. 단장이 아닌 슬롯의 원본변경은 여전히 수동 처리.
- 그리드 표시 필터(`lib/attendance/gridFilters.ts`)도 확장 — 면접일이 비어 있어도 개찰일이 조회 기간 시작보다 이전이면 더 이상 "겹침"으로 보지 않고, 상태가 '취소'인 프로젝트는 상태 필터에서 명시적으로 '취소'를 선택하지 않는 한 활성 참여자·기록 유무와 무관하게 기본적으로 숨긴다.
- 마이그레이션: `supabase/migration_attendance_participant_links.sql`, `supabase/migration_attendance_participant_links_rpc.sql` — `BEGIN...ROLLBACK` 검증 후 **2026-07-22 실사용 DB(seonvis)에 적용 완료**(사용자 승인). 적용 후 신규 함수 3개 모두 `search_path`를 명시적으로 고정하는 후속 마이그레이션도 함께 적용해 Supabase 보안 어드바이저의 `function_search_path_mutable` 경고를 해소했다.

---

## 숙박관리 테이블 (lodging_hotels, lodging_records)

상세 설계는 [docs/lodging/](./lodging/) 참고. 실제 운영은 "한 객실 = 대표 이용자 1명 등록, 동반자는 보조
기록"이므로 `lodging_bookings`/`lodging_guests` 다대다로 쪼개지 않고 **`lodging_records` 단일 테이블**을
쓴다. 각 행 = "대표 이용자가 지정된 객실 예약 및 정산 1건". 향후 실제 투숙자 전원의 개별 이력 관리가
필요해지면 그때 `lodging_guests` 자식 테이블을 추가한다 — v1에서는 선제적으로 다대다 구조를 만들지 않았다.

- `lodging_hotels(id, name UNIQUE, default_price_per_night, address, phone, memo, is_active, created_at, updated_at)` — 자주 쓰는 호텔 마스터. `lodging_records.hotel_id`가 이 테이블을 참조(ON DELETE SET NULL)하지만, 숙소명은 항상 `hotel_name_snapshot`으로 별도 보존한다.
- `lodging_records(id, guest_source('engineer_contact'|'overtime_employee'), engineer_contact_id FK→engineer_contacts RESTRICT nullable, overtime_employee_id FK→overtime_employees RESTRICT nullable, guest_name_snapshot, actual_guest_count, companion_names, project_id FK→projects SET NULL nullable, project_name_snapshot, purpose, work_date nullable, work_date_type('interview'|'proposal_submission'|'other') nullable, hotel_id FK→lodging_hotels SET NULL nullable, hotel_name_snapshot, room_type, check_in, check_out, room_count, price_per_night, total_price, memo, created_by, updated_by, created_at, updated_at)`.
  - **대표 이용자 연결**: 화면은 `engineer_contacts` + `overtime_employees` 통합 검색(기술인/직원 구분 입력란 없음)이지만, DB는 폴리모픽 uuid 대신 두 개의 nullable FK + CHECK로 원본 테이블을 명시 식별한다 — `(guest_source='engineer_contact' AND engineer_contact_id IS NOT NULL AND overtime_employee_id IS NULL) OR (guest_source='overtime_employee' AND overtime_employee_id IS NOT NULL AND engineer_contact_id IS NULL)`. 동일 이름을 자동 병합하지 않는다.
  - **동반자**: `actual_guest_count`(기본 1, CHECK > 0) + `companion_names`(자유 텍스트) — 인력 테이블과 연결하지 않는 보조 기록.
  - **`work_date`/`work_date_type`**: 원본 `accommodation.xlsx` 상세카드의 면접일시/제안서작성일 등을 위한 선택 필드. CHECK로 둘 다 NULL이거나 둘 다 NOT NULL이어야 한다.
  - **`total_price`는 Postgres generated column**(`price_per_night * (check_out - check_in) * room_count`) — 클라이언트가 보낸 값을 신뢰하지 않고 항상 DB가 확정한다. INSERT/UPDATE 페이로드에 이 컬럼을 지정하면 Postgres 에러가 난다. v1은 이 단순 계산식으로 충분하며, 향후 할인/추가요금 등 정산 규칙이 늘어나면 일반 컬럼 + 트리거(또는 애플리케이션 계산)로 전환 가능하도록 설계를 열어둔다.
  - **숙박기간("2박3일")은 컬럼으로 저장하지 않는다** — 항상 `check_in`/`check_out`에서 파생 계산(`lib/lodging/period.ts`).
  - **월 경계 처리**: 걸치는 숙박(예: 1/31 체크인~2/2 체크아웃)은 캘린더/리스트/현재투숙/중복검사/정산/출력 전부에서 동일한 겹침 기준(`check_in <= date < check_out`)을 쓴다(`lib/lodging/monthRange.ts`). **숙박현황(occupancy)과 비용정산(financial)은 집계 기준이 다르다** — 현황은 그 달과 겹치는 모든 레코드 기준, 비용(총금액)은 `check_in`이 그 달에 속하는 레코드만 대상으로 체크인월에 전액 귀속한다(`lib/lodging/summary.ts`의 `buildOccupancySummary`/`buildFinancialSummary`).
  - **중복 숙박 경고**: 동일 대표 이용자 + 기간 겹침(`existing.check_in < new.check_out AND existing.check_out > new.check_in`)이면 저장 전 경고하되 차단하지 않는다(`lib/lodging/duplicateCheck.ts`).
  - `updated_at`은 DB 트리거 없이 화면 코드가 매 update() 호출 시 명시적으로 세팅한다(`projects`/`trip` 페이지와 동일 관례).

**마이그레이션**: `supabase/migration_lodging.sql`. 순수 계산 로직은 `lib/lodging/*.ts` + `lib/lodging/*.test.ts`(Vitest) — 이 코드베이스 관례상 쿼리 레이어를 두지 않으므로 실제 Supabase 호출은 화면 컴포넌트/API 라우트에 직접 작성한다.

**출력(Export)**: `record-list`/`monthly-summary`는 `lib/export/*`(재사용 가능한 저수준 워크북/PDF 프리미티브)와 `lib/lodging/export/*`(숙박관리 전용 레이아웃)로 구현. `monthly-ledger`(원본 `accommodation.xlsx` 재현 — 좌측 월간달력+우측 상세카드+합계)는 원본 파일을 저장소에서 분석하기 전까지 보류 — 계획 문서 참고.

---

## 홈화면 위젯 테이블 (widget_tokens)

상세는 [docs/widget/README.md](./widget/README.md) 참고. 휴대폰 홈화면 위젯 앱은 Supabase 쿠키 세션을
들고 갈 수 없어서, 위젯 이미지(`/api/widget/summary`)는 **URL에 담긴 토큰**으로만 신원을 확인한다.

- `widget_tokens(token PK, email, created_at, last_used_at, revoked_at)` — `token`은 `'wgt_' + 랜덤 32 hex`.
  사용자당 활성 토큰 1개로 운영하며, 재발급 시 이전 토큰의 `revoked_at`을 채워 즉시 무효화한다(유출 대응).
- **RLS를 켜고 정책을 만들지 않는다** = anon/authenticated 전부 거부. 발급·조회·검증은 전부 service role
  (`lib/supabase-admin.ts`)로만 한다 — 브라우저에서 이 테이블을 읽을 수 있으면 다른 사람 토큰까지 노출된다.
- 토큰이 유효한 것만으로 끝내지 않고, **요청마다 `allowed_users`를 다시 조회**해 지금도 접근 권한이
  있는지 확인한다(`lib/widget/token.ts`). 승인 취소·퇴사 시 토큰이 남아 있어도 이미지가 막힌다.
  `menu_permissions`의 `weekly`·`projects`가 모두 `none`이면 프로젝트 일정을 빼고 그린다.

**마이그레이션**: `supabase/migration_widget_tokens.sql` (테이블 1개 + 인덱스 1개, 기존 테이블 변경 없음) —
`BEGIN...ROLLBACK` 검증 후 **2026-07-30 실사용 DB(seonvis)에 적용 완료**(사용자 승인). 적용 후 Supabase 보안
어드바이저에 `rls_enabled_no_policy`(INFO, `public.widget_tokens`)가 뜨는데 이는 **의도된 상태**다 — 정책 없이
RLS만 켜서 클라이언트 접근을 전면 차단하고 service role로만 다루는 설계이기 때문이다.

---

## Google Calendar 연동 테이블 (google_calendar_connection, project_calendar_events)

상세는 [docs/google-calendar/README.md](./google-calendar/README.md) 참고. 프로젝트 일정을 Google
Calendar `미래사업팀` 캘린더로 **단방향** 전송한다(Hub가 원본, Google 변경사항은 가져오지 않음).

- `google_calendar_connection(id boolean PK check(id), auth_mode, google_account_email, calendar_id,
  calendar_summary, calendar_time_zone, color_map jsonb, status, last_ok_at, last_synced_at, last_error,
  connected_by_email, created_at, updated_at)` — 팀 전체가 캘린더 하나를 쓰므로 `id`를
  `boolean + check(id)`로 두어 **행이 하나만** 존재하게 강제한다. 인증이 **서비스 계정** 방식이라
  **refresh token을 저장하는 컬럼이 없다** — 개인키는 Vercel 환경변수(`GOOGLE_SA_PRIVATE_KEY`)에만 둔다.
  `color_map`은 연결 시점에 `colors.get`으로 조회·매칭한 `{행위: colorId}` 결과다(하드코딩 아님).
- `project_calendar_events(project_id uuid, action, calendar_id, google_event_id, event_date, title,
  fingerprint, sync_state, retry_count, last_synced_at, last_error, created_at, updated_at)` —
  **PK는 `(project_id, action)`**. Hub는 일정 테이블 없이 프로젝트 행에 날짜 컬럼이 흩어져 있어
  (`announce_date`/`submit_date`/`interview_date`/`bid_date` + `project_tooltips`의
  `pq_date`/`soq_date`/`notify_date`) 프로젝트 ID와 일정 유형을 합친 키를 쓴다. `project_number`는
  사용자가 편집할 수 있어 키로 쓰지 않는다.
  - **`projects.id`에 FK를 걸지 않는다** — 프로젝트가 삭제돼도 "지워야 할 Google 이벤트 ID"를 알아야
    하므로 이 행이 남아야 한다. 남은 고아 행은 동기화가 감지해 이벤트를 삭제한 뒤 정리한다.
  - `fingerprint`(날짜|제목|색)가 같으면 Google을 다시 부르지 않는다. 이벤트에도
    `extendedProperties.private.hub_key`를 심어 표가 유실돼도 기존 이벤트를 되찾는다.
  - `(calendar_id, google_event_id)` 부분 유니크 인덱스로 한 이벤트를 두 행이 물지 못하게 막는다.
- 두 테이블 모두 **RLS를 켜고 정책을 만들지 않는다** = anon/authenticated 전부 거부. 접근은 전부
  service role(`lib/supabase-admin.ts`)이고 관리자 화면도 서버 API를 경유한다.

**마이그레이션**: `supabase/migration_google_calendar.sql` (신규 테이블 2개, 기존 테이블 변경 없음) —
`BEGIN...ROLLBACK`으로 단일 행 강제·`(project_id, action)` 중복·`google_event_id` 중복·정의되지 않은
`action` 차단을 검증한 뒤 **2026-07-30 실사용 DB(seonvis)에 적용 완료**(사용자 승인).
적용 후 보안 어드바이저에 `rls_enabled_no_policy`(INFO) 2건이 뜨는데 **의도된 상태**다.
