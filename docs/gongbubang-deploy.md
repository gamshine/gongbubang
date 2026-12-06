# 칠판 공부방 배포 작업 (GitHub Pages)

이 문서는 Claude Code가 이어서 마무리할 작업 지시서입니다. 이 폴더에서 `claude`를 실행하고
"gongbubang-deploy.md 대로 진행해 줘"라고 말하면 됩니다.

## 배경

- 초등학생 자녀용 학습 웹페이지 `index.html` 한 파일로 된 정적 페이지입니다.
- 기록(포인트, 출석, 오답 노트 등)은 Supabase에 저장하고, 같은 "가족 코드"를 넣은 기기끼리 공유합니다.
- PC와 태블릿 모두 크롬으로 씁니다.
- **Supabase 설정은 이미 끝났습니다.** 이 작업에서는 Supabase를 건드리지 않습니다.

## 이미 끝난 것 (Supabase)

| 항목 | 값 |
| --- | --- |
| 조직 | gamshine's Org (무료 플랜) |
| 프로젝트 | Gongbubang (서울, ap-northeast-2) |
| 프로젝트 주소 | `https://wktboejmtpymyhfmqnmh.supabase.co` |
| Publishable key | `sb_publishable_kqAlxT-Qv1SuIrsIScXh-Q_Td36wO11` |
| 테이블 | `public.family_state` (RLS 켜짐, 정책 없음 = 직접 접근 불가) |
| 함수 | `public.get_state(code text)`, `public.save_state(code text, payload jsonb)` — anon만 실행 가능 |

- `index.html` 맨 위 `const CFG={url:'…',key:'…'};` 에 위 주소와 publishable key가 이미 들어 있습니다.
- Publishable key는 브라우저에 노출돼도 되는 키입니다. **secret key(`sb_secret_…`)나 service_role key는 어디에도 넣지 마세요.**
- `setup.sql`은 이미 적용된 SQL의 기록용 사본입니다. 다시 실행할 필요 없습니다.

## 이 폴더에 있어야 하는 파일

```
./index.html        # 배포할 페이지 (CFG 채워진 버전)
./keepalive.yml     # Supabase 무료 프로젝트 일시정지 방지용 GitHub Actions 워크플로
./setup.sql         # 참고용 (배포하지 않아도 됨)
./gongbubang-deploy.md  # 이 문서
```

먼저 `index.html` 안에 `wktboejmtpymyhfmqnmh.supabase.co`와 `sb_publishable_`가 들어 있는지 확인하고,
없으면 작업을 멈추고 알려 주세요.

## 할 일

### 1. 도구와 로그인 확인
- `gh --version` 으로 GitHub CLI가 있는지 확인합니다. 없으면 `brew install gh` 를 제안하고 승인을 받은 뒤 설치합니다.
- `gh auth status` 로 로그인 상태를 확인합니다. 로그인이 안 되어 있으면 **직접 로그인하지 말고** 사용자에게
  `gh auth login` 을 실행해 브라우저에서 승인하라고 안내한 뒤 기다립니다.
- 로그인된 GitHub 사용자 이름을 확인해 둡니다 (`gh api user --jq .login`).

### 2. 저장소 만들기
- 저장소 이름: `gongbubang` (이미 같은 이름이 있으면 사용자에게 물어봅니다)
- 공개(Public) 저장소로 만듭니다. 무료 GitHub Pages를 쓰기 위해서입니다.
- 이 폴더에서 git을 초기화하고 아래 구조로 커밋합니다.

```
index.html
.github/workflows/keepalive.yml   # keepalive.yml 을 이 경로로 옮겨서
.gitignore
README.md                         # 짧게: 무엇인지, 배포 주소, Supabase 프로젝트 이름
```

- `.gitignore`에는 최소한 `.DS_Store`, `*.local`, `.env*` 를 넣습니다.
- `setup.sql`과 이 문서는 커밋해도 되고 안 해도 됩니다 (넣는다면 `docs/` 아래에).
- 기본 브랜치는 `main`입니다.
- 예시: `gh repo create gongbubang --public --source=. --remote=origin --push`

### 3. GitHub Pages 켜기
- `main` 브랜치의 루트(`/`)에서 배포되도록 설정합니다.
- 예시:
  ```
  gh api -X POST repos/{owner}/gongbubang/pages \
    -f "source[branch]=main" -f "source[path]=/"
  ```
  이미 켜져 있다는 오류가 나오면 `PUT`으로 같은 설정을 맞춥니다.
- `gh api repos/{owner}/gongbubang/pages` 로 상태를 확인하고, 배포가 끝날 때까지
  (`status`가 `built`) 30초 간격으로 몇 번 확인합니다.
- 배포 주소: `https://{owner}.github.io/gongbubang/`

### 4. 자동 깨우기(keepalive) 설정
Supabase 무료 프로젝트는 일주일 동안 사용이 적으면 일시정지됩니다. 방학 등 대비용입니다.

- 저장소 Secrets 두 개를 등록합니다.
  ```
  gh secret set SUPABASE_URL --body "https://wktboejmtpymyhfmqnmh.supabase.co" -R {owner}/gongbubang
  gh secret set SUPABASE_KEY --body "sb_publishable_kqAlxT-Qv1SuIrsIScXh-Q_Td36wO11" -R {owner}/gongbubang
  ```
- 워크플로를 한 번 수동 실행해 성공하는지 확인합니다.
  ```
  gh workflow run supabase-keepalive -R {owner}/gongbubang
  gh run list -R {owner}/gongbubang --workflow supabase-keepalive --limit 1
  ```
- 성공하면 이후에는 3일마다 자동으로 실행됩니다.

### 5. 동작 확인
- 배포 주소에 `curl -sI` 로 접속해 200 응답을 확인합니다.
- Supabase 연결 확인 (읽기만 하는 호출이라 기록이 생기지 않습니다):
  ```
  curl -s -X POST https://wktboejmtpymyhfmqnmh.supabase.co/rest/v1/rpc/get_state \
    -H "apikey: sb_publishable_kqAlxT-Qv1SuIrsIScXh-Q_Td36wO11" \
    -H "Content-Type: application/json" \
    -d '{"code":"keepalive-ping-0000"}'
  ```
  `null` 이 나오면 정상입니다 (해당 코드의 기록이 없다는 뜻).
- **`save_state`는 호출하지 마세요.** 실제 가족 기록과 섞이지 않게 하기 위해서입니다.

### 6. 끝나면 사용자에게 알려 줄 것
- 배포 주소
- 사용 순서:
  1. PC 크롬에서 주소 열기 → **새 가족 코드 만들기** → 코드를 적어 두기 → **이 코드로 시작** → 아이 이름 입력
  2. 태블릿 크롬에서 같은 주소 열기 → 가족 코드 입력 → **연결하기**
  3. 각 기기에서 바로가기(홈 화면에 추가) 만들기
  4. 영어 말하기를 처음 쓸 때 마이크 **허용**
- 확인 방법: PC에서 문제를 하나 풀고, 태블릿에서 새로고침했을 때 포인트가 같으면 정상
- 나중에 페이지를 고칠 때: 새 `index.html`로 바꿔서 커밋·푸시하면 1~2분 뒤 반영되고, 기록은 Supabase에 그대로 남습니다.
  새 파일을 받으면 맨 위 `CFG` 두 값이 들어 있는지 꼭 확인합니다.

## 하지 말 것
- Supabase 프로젝트, 테이블, 함수를 바꾸거나 지우지 않습니다.
- secret key / service_role key / DB 비밀번호를 파일이나 저장소에 넣지 않습니다.
- 저장소를 비공개로 바꾸지 않습니다 (무료 계정에서는 Pages가 꺼질 수 있음). 바꾸고 싶다면 사용자에게 먼저 물어봅니다.
- 사용자 대신 브라우저 로그인이나 토큰 입력을 하지 않습니다.
