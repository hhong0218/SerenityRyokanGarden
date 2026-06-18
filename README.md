# LoFiCafe - Cozy Neon Rain Cafe 🌧️🎵

**"YouTube Cozy Neon Rain 대신 플레이하는 진짜 힐링 카페"**

LoFiHaru의 chill 바이브를 게임으로 구현한 **브라우저 기반 코지 카페 시뮬레이터**입니다.  
창밖 네온 비를 보면서 LoFiHaru 플레이리스트를 자유롭게 틀고, 가볍게 카페를 운영하며 마음의 안정을 찾는 **passive + interactive** 경험을 제공합니다.

### ✨ 주요 특징
- **항상 켜져 있는 LP/CD 플레이어** — Suno/LoFiHaru 트랙 무제한 재생 + visualizer
- **초경량 힐링 루프** — 실패 없는 주문 서빙 + 카페 꾸미기 (no timer, no stress)
- **Ambient / BGM Only Mode** — 탭만 열어두고 몇 시간씩 배경음악 + rain 소리
- **Godot 4 웹 완전 최적화** — itch.io 즉시 플레이 가능
- **글로벌 대상** — Lemon Squeezy / Stripe 결제 준비 완료

### 🎮 현재 진행 상황 (2026.06.17)
- [x] Godot 4 skeleton 완성 (Main scene, rain particle, UI)
- [x] Music Controller + LP/CD 플레이어 통합 (Maaack 레포 적용)
- [x] Order & Customer system selective 적용 (coffee-shop-game 핵심)
- [x] Web export + itch.io 최적화 (커스텀 HTML 셸 완료)
- [x] Ambient Mode 토글 완성
- [x] 글로벌 결제 버튼 skeleton 완료
- [x] Patience 타이머 제거 (no-stress 루프)

**다음 단계**: Midjourney 아트 대량 생성 → `assets/audio/` 트랙 추가 → itch.io 첫 업로드

### 🛠 기술 스택
- Godot 4.3+
- GDScript
- WebGL export (itch.io)
- Lemon Squeezy / Stripe (skeleton)

### 🚀 플레이 방법
1. [itch.io 곧 업로드 예정]
2. 로컬 테스트: Godot에서 `scenes/Main.tscn` 열고 **F5**

### 🎛 조작
| 기능 | 설명 |
|------|------|
| Ambient Toggle | BGM + 비만 재생, 손님/주문 UI 숨김 |
| LP Player | 재생/일시정지, 다음 곡, 셔플 |
| 주문 서빙 | 브루잉 버튼 — 타이머 없음, 실패 없음 |
| Support | Lemon Squeezy / Stripe 링크 (placeholder URL) |

### 📁 프로젝트 구조
```
CozyNeonRainCafe/
├── scenes/          Main, MusicPlayer, OrderUI, Customer, PaymentPanel
├── scripts/         main, order_manager, music_player, payment_panel
├── assets/audio/    LoFi 트랙 (.ogg) — 여기에 추가
├── export/          itch.io 커스텀 HTML 셸
└── addons/          Maaack Music Controller
```

### 📸 스크린샷 & 데모
(곧 추가 예정)

### 📄 라이선스
MIT License — 자유롭게 fork & contribute 환영합니다!

---

**Made with ❤️ by LoFiHaru (hhong0218) + Grok Build**

Star ⭐ 누르고 함께 힐링 카페 키워봐요!