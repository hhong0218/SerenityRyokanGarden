# itch.io 런칭 체크리스트 — Cozy Neon Rain Cafe

빌드/패키지는 준비됨. 아래 순서대로 itch 대시보드에서 진행 → Publish.

## 0. 준비된 파일 (export/)
- `CozyNeonRainCafe_free_itch.zip` (42MB) — 무료 빌드(F2P, 팩은 리딤/광고)
- `CozyNeonRainCafe_premium_itch.zip` (42MB) — 전 팩 자동해금 유료 빌드($8.99)
> 빌드 갱신 시: Godot 헤들리스 export 후 `export/package_itch.ps1`(무료) 또는 동일 방식으로 재패키징.

---

## 1. 프로젝트 생성 (itch.io → Dashboard → Create new project)
- **Title**: Cozy Neon Rain Cafe
- **Project URL**: cozy-neon-rain-cafe
- **Short description / tagline**:
  > A rainy neon cafe to chill, brew, and decorate — lofi vibes, at your pace.
- **Classification**: Game
- **Kind of project**: **HTML** (플레이 가능)
- **Pricing**:
  - 무료 빌드 → **$0 or donate** ("No payments" 또는 "Name your own price")
  - 유료 프리미엄 → 별도 업로드에 **$8.99** (아래 5번)

## 2. 업로드 (Uploads)
1. `CozyNeonRainCafe_free_itch.zip` 업로드 → 체크 **"This file will be played in the browser"**
2. (선택) 데스크톱 빌드 있으면 추가

## 3. Embed options (브라우저 플레이 설정) — ⚠ 중요
- **Viewport dimensions**: `1280 × 720`
- ✅ **Fullscreen button**
- ✅ **Mobile friendly** (Automatically start: 켜기, Orientation: default)
- ✅ **SharedArrayBuffer support** ← **반드시 켜기** (Godot 4 웹은 이게 없으면 멈춤)
- ❌ Scrollbars 끄기
- Background color: `#1a0a2e`

## 4. 비주얼 에셋
- **Cover image** (630×500 권장): 게임 플레이 스크린샷 1장 크롭 추천 (F5 → 캡처)
- **Screenshots** (3~5장): 카페 전경 / 꾸미기 패널 / 테크트리 / 프리미엄 팩 / 음악 플레이어
- **Banner**(선택): `assets/marketing/kofi_cover.png` (1200×400) 활용 가능

## 5. 유료 프리미엄 빌드 (별도 상품)
방법 A — **같은 페이지에 유료 업로드 추가**:
- Uploads에 `CozyNeonRainCafe_premium_itch.zip` 추가 → 가격 $8.99, "browser" 체크
- 구매자는 itch가 자동 다운로드 키 발급 → 프리미엄 빌드로 전 팩 해금

방법 B — **별도 프로젝트**로 "Premium Pack 번들" 페이지 분리(원하면).

## 6. 태그 (Tags)
`cozy`, `relaxing`, `lo-fi`, `pixel-art`, `cafe`, `idle`, `cute`, `atmospheric`, `management`, `music`

## 7. 본문 설명 (Description) — 복사용

```
☕🌧️ Cozy Neon Rain Cafe

A rainy neon cafe you run at your own pace. Brew cozy drinks, decorate freely,
unlock a brewing tech tree, and chill to a lofi soundtrack. Open a tab and vibe.

▶ Features
• Serve cute customers cozy drinks (no-fail, relaxing)
• Decorate the whole cafe freely — wallpaper, floor, furniture, neon, pets
• 60-node brewing tech tree to unlock drinks & decor
• Built-in lofi music player (24 tracks, 2 albums) + neon rain ambience
• Collection & achievements, daily cozy loop

🐾 Premium Packs (optional)
• Neon Cyberpunk ($3.99) · Midnight Cafe ($2.99) · Cozy Pets ($4.99)
• Or grab the all-in-one Premium build to unlock everything

🎧 Lofi by @NeonRainRefuge · ☕ Support: ko-fi.com/lofiharu

Controls: Mouse to play. F = flip decor while placing. F11 fullscreen.
```

한글 버전(원하면 itch 다국어 또는 본문 병기):
```
☕🌧️ 비 내리는 네온 카페를 당신의 속도로.
음료를 내리고, 카페를 자유롭게 꾸미고, 브루잉 테크트리를 해금하며 로파이 음악에 힐링하세요.
탭 하나 열어두고 멍 때리기 좋은 게임.
```

---

## 8. 라이브 전 최종 점검
- [ ] 로컬에서 빌드 실제 동작 확인 (`cd export/web && python -m http.server 8080` → localhost:8080)
- [ ] 리딤 코드 작동 (`LOFI-PETS-2HAF-S2VI`)
- [ ] 음악 재생 / 꾸미기 / 손님 걷기 확인
- [ ] SharedArrayBuffer 체크 ON
- [ ] 스크린샷 3~5장 + 커버
- [ ] **Visibility & access → Public → Save & view page → Publish**

## 9. 발사 후
- @NeonRainRefuge 유튜브 + Ko-fi에 링크 공유
- itch 커뮤니티/관련 컬렉션 등록, 트위터(X) 공유
