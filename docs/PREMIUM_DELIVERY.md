# 프리미엄 팩 지급(구매→해금) 운영 가이드

구매 후 인게임에서 팩을 해금하는 **3가지 경로**. 셋 다 활성화돼 있으며 상황에 맞게 병행 가능.

| 팩 | 가격 | 종수 | feature/PACK4 |
|---|---|---|---|
| 🟣 네온 사이버펑크 | $3.99 | 15 | `CYBR` |
| 🔵 미드나잇 카페 | $2.99 | 9 | `MIDN` |
| 🐾 코지 펫 | $4.99 | 13 | `PETS` |

---

## ① itch 유료 별도 빌드 (가장 단순, 코드 불필요)
유료 다운로드 빌드에 **전 팩이 미리 해금**돼 있게 한다.

**구현:** `SaveManager._ensure_premium_build()` 가 `OS.has_feature("premium")` 이면 전 팩 자동 소유 지급.

**빌드 방법 (Godot):**
1. Project → Export → 프리셋 복제(예: `Web (Premium)`)
2. 프리셋 하단 **Features → Custom (comma-separated)** 에 `premium` 추가
3. 이 프리셋으로 export → itch에 **유료** 상품으로 업로드
4. 무료 빌드(=`premium` 태그 없음)는 별도 무료/데모로 업로드

> 장점: 구매자 경험 마찰 0. 단점: itch에 무료/유료 빌드 2개 분리 관리.

---

## ② 리딤 코드 (웹/토스/Ko-fi 등 어디서 팔든 통용) — 구현 완료
구매자에게 코드 1개 전달 → 게임 **결제 패널 → ✨프리미엄 팩 → 🎟️코드 입력**.

**코드 발급(화이트리스트 방식):**
```bash
python tools/gen_codes.py 100     # 팩당 100개 발급
```
- 형식: `LOFI-<CYBR|MIDN|PETS>-<본문4>-<본문4>` (정규화 후 16자)
- gen_codes 가 각 코드의 **64비트 해시**를 `assets/redeem_whitelist.txt` 에 누적 기록(빌드 동봉)
- 사람이 읽을 코드는 `tools/redeem_codes_out.txt` 에 저장 → **.gitignore(절대 커밋 금지)**. 판매 시 이 파일의 코드 1개를 구매자에게 전달.
- `redeem_pack_code()` 검증: 형식 → 팩 유효 → **화이트리스트 해시 존재** → 미사용 → 통과. 연속 5회 실패 시 30초 잠금.
- 사용된 코드는 `redeemed_codes` 에 기록돼 같은 세이브에서 재사용 차단.

> 보안: 1차 방어선은 **화이트리스트**(발급된 코드만 통과)라, SECRET 이 노출돼도 무차별 위조가 사실상 불가(64비트 해시 + 발급분 한정 + 시도제한). 완전한 위변조 방지·기기간 동기화는 서버 검증 필요(매출 확대 시).
> ⚠ **export 시**: `assets/redeem_whitelist.txt` 가 .pck 에 포함되도록 export 프리셋 Resources 필터에 `*.txt` 포함 확인.

---

## ③ 광고 보상 (무과금 유저 리텐션 + 광고 매출) — 확대 완료
좌측 **🎬 Watch Ad to Unlock** 버튼이 보상 풀에서 **미소유 아이템 1개씩 순환 지급**.

**구현:** `SaveManager.REWARD_AD_POOL` (현재 6종: poster_album·candle_set·books_stack·plant_hanging·rug_cozy·speaker_pair). 풀에 id 추가/제거로 조정.

> 프리미엄 팩 아이템은 광고 풀에 넣지 않음(유료 가치 보호). 광고는 **무료 코스메틱** 한정.

---

## 코드 발급은 자동인가? (중요)
**아니오 — 현재 `gen_codes.py`는 수동 로컬 도구다.** 결제→코드 자동발급은 별도 연동 필요.
- **itch.io 유료 빌드(①)**: itch가 구매마다 **다운로드 키를 자동 발급** → 코드 시스템 자체가 불필요. 가장 자동적.
- **Ko-fi/토스 + 코드(②)**: 미리 `python tools/gen_codes.py 100` 으로 대량 발급해두고, 판매 시 `tools/redeem_codes_out.txt` 의 코드 1개를 수동 전달.
- **완전 자동(②+백엔드)**: 결제 웹훅(Ko-fi/Stripe) → 서버가 코드 발급+화이트리스트 갱신+구매자 이메일 발송. 작은 백엔드 필요(매출 확대 시).

> MVP 권장: **itch 유료 빌드(자동) + Ko-fi/토스용 코드(수동 전달)** 병행.

## 광고 (리워드/배너) — CrazyGames SDK
- `ad_manager.gd` 가 웹+CrazyGames SDK 감지 시 **실제 리워드 광고** 호출, 없으면 시뮬(즉시 보상)로 폴백.
- HTML 셸(`export/lofi_custom_shell.html`)에 SDK v3 스크립트 + `SDK.init()` 동봉됨.
- itch/CrazyGames 배포 시 실제 광고 동작. 광고 풀(6종) 소진 시 코인 보상으로 폴백.

## 권장 전략
- **메인 배포(itch/웹)**: ② 리딤 코드 — 단일 빌드로 모든 결제수단 커버.
- **itch 프리미엄 번들**: ① 유료 빌드 — "한 번에 다 잠금해제" 패키지로.
- **광고**: ③ — 무과금 유저 묶어두고 광고 매출. 프리미엄 구매 전환 유도.
