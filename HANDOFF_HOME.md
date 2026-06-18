# 🏠 집에서 이어하기 — Cozy Neon Rain Cafe (itch 런칭)

> 집 PC에서: `git pull` 먼저. 그리고 이 파일을 Claude에게 보여주면 맥락 복원됨.
> 작성: 2026-06-18 (회사에서 집으로 이동 직전)

---

## 📍 지금 어디까지 왔나
**itch.io 무료 웹게임 런칭 직전 (DRAFT 상태).** 페이지: `lofiharu.itch.io/cozy-neon-rain-cafe`
- 무료 빌드 + 프리미엄 빌드(미사용) 둘 다 export 완료
- 프로젝트 페이지 생성됨, 빌드 업로드함, **아직 Publish 안 함**
- 마지막에 **Ko-fi 링크 + ✓기호 수정 빌드**를 만들어서 **재업로드 필요**

## ✅ 집에서 첫 할 일 — 런칭 마무리 (5분)
1. itch **Edit game → Uploads** → 기존 zip 삭제 → 최신 업로드:
   ```
   export\CozyNeonRainCafe_free_itch.zip   (45.6MB, 최신)
   ```
   → ☑ **played in the browser** 체크
2. **Embed**: Viewport `1280×720` · ☑ **SharedArrayBuffer** · ☑ Fullscreen (이미 됐으면 유지)
3. **AI disclosure = Yes**, 커버 = `assets\marketing\itch_cover.png`, 스크린샷 3~5장
4. **Save & view page → Run game**으로 동작 확인 (이모지·✓·꾸미기 데코·음악·손님·팩버튼→Ko-fi)
5. 이상 없으면 **Visibility → Public → Save → Publish** 🚀

> ⚠ 빌드가 바뀌면 항상: export → 재패키징 → itch 재업로드.

## 🔁 빌드/패키징 명령 (집에서 갱신 시)
```bash
# Godot 헤들리스 export (집 PC Godot 경로로 바꿀 것)
GODOT --headless --export-release "HTML5 Web (itch.io)" export/web/index.html
GODOT --headless --export-release "HTML5 Web Premium (itch.io)" export/web_premium/index.html
```
```powershell
# zip 패키징 (index.html 이 zip 루트에 오도록)
$items = Get-ChildItem export\web -File | ? { $_.Name -ne ".gitkeep" }
Compress-Archive $items.FullName export\CozyNeonRainCafe_free_itch.zip -Force
```
- 로컬 테스트 서버(SharedArrayBuffer 헤더 포함): `python tools/serve_web.py` → localhost:8080
- ⚠ 일반 `python -m http.server`는 안 됨(COOP/COEP 없음)

## 💰 수익 모델 (확정)
**무료 게임 1개 + 프리미엄 팩은 Ko-fi 코드 판매.** 유료 빌드/2번째 프로젝트 안 만듦.
- 게임 내 `✨Premium Pack` 버튼 → **Ko-fi(ko-fi.com/lofiharu)**로 이동
- 구매자가 Ko-fi 결제 → 코드 받음 → 게임 `🎟️코드 입력` → 팩 해금
- **핵심 제약**: 코드는 **빌드에 들어간 화이트리스트(`assets/redeem_whitelist.txt`)에 있는 것만** 작동
  - 현재 60개 발급됨(`tools/redeem_codes_out.txt`, 팩당 20, .gitignore라 로컬만)
  - 더 필요하면 `python tools/gen_codes.py 100` → **재빌드 → 재업로드**

## 🤖 다음 작업 — Ko-fi 자동 발송 백엔드 (집에서 만들 것)
당신 인프라(Railway + Supabase)로 자동화 가능. 구조:
```
① 코드 풀 대량생성(팩당 500개) → 해시를 화이트리스트에 넣고 빌드 1회
   평문은 Supabase codes 테이블에 저장(pack, code, used=false)
② Ko-fi 결제 → Ko-fi Webhook → Railway Node 서버로 POST
③ 서버: 해당 팩 미사용 코드 1개 → used=true → 구매자 이메일 발송(Resend/SendGrid 무료)
④ 게임: 빌드된 화이트리스트로 검증 → 해금
```
- ⚠ Ko-fi Webhook은 **Ko-fi Gold(유료)** 필요할 수 있음 → 집에서 확인
- 결정 필요: 풀 크기, 이메일 서비스(Resend 추천), 팩 식별(Ko-fi shop 아이템별)
- gen_codes.py 알고리즘(FNV 64bit 해시)은 그대로 서버에서 재사용

## 🎵 10시간 오디오 (영상편집용, USB로 가져감)
```
C:\Users\user\NeonRainRefuge_upload\mix_10h.m4a   (852MB · 10시간)
```
> 이 폴더는 git 아님(로컬). 집에서 작업하려면 USB/클라우드로 옮길 것.

## 📂 주요 위치
- 게임 리포: `C:\Users\user\CozyNeonRainCafe` (git push 완료 — 집에서 `git pull`)
- 빌드: `export/web/`, `export/web_premium/` (gitignore — 집에서 재생성)
- itch zip: `export/*.zip` (gitignore)
- 커버: `assets/marketing/itch_cover.png`
- 런칭 가이드: `docs/ITCH_LAUNCH.md`, 지급 모델: `docs/PREMIUM_DELIVERY.md`

## 🔧 이번 세션 주요 수정 (전부 push됨)
- 멀티에이전트 코드 감사 23건 픽스 (수익누수·세이브·리딤보안·autoload 등)
- 프리미엄 3팩 + 신규 28종 AI 아트 + 요크셔테리어(펫팩 14종)
- 리딤 화이트리스트 보안, 광고 개선(알림/풀소진/CrazyGames)
- **웹 export 버그들**: 이모지/✓ 폰트 두부(Noto 폰트 번들), 꾸미기 빈 그리드(.remap → 명시적 인덱스), 비주얼라이저 죽음(베이스모션), 손님 bob 버그, 로딩화면, VRAM압축/텍스처 경량화(168→71MB)
- 프리미엄 팩 버튼 → Ko-fi 링크
```
