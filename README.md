# 칠판 공부방

초등학생 자녀용 학습 웹페이지입니다. `index.html` 한 파일로 된 정적 페이지이며,
기록(포인트, 출석, 오답 노트 등)은 Supabase에 저장되어 같은 "가족 코드"를 쓰는 기기끼리 공유됩니다.

- 배포 주소: https://gamshine.github.io/gongbubang/
- Supabase 프로젝트: Gongbubang (서울, ap-northeast-2)
- `.github/workflows/keepalive.yml`: Supabase 무료 프로젝트 일시정지 방지를 위해 3일마다 읽기 전용 호출
- `docs/`: 적용된 SQL 사본과 배포 작업 문서 (참고용)
