# Cozy Neon Rain Cafe — 비(雨) 실내 유입 수정 솔루션

**작성일:** 2026-06-17  
**증상:** 비가 창문 밖이 아니라 카페 실내(바닥·카운터·벽)까지 흘러들어옴  
**참조 이미지:** `C:\Users\hhong\Desktop\비.PNG`  
**관련 파일:** `scripts/cafe_background.gd`, `assets/sprites/cafe_bg.png`, `scenes/CafeBackground.tscn`

---

## Executive Summary

비가 실내까지 보이는 원인은 **한 가지가 아니라 2~3겹**입니다.

| 우선순위 | 원인 | 해결 |
|----------|------|------|
| **P0 (필수)** | `cafe_bg.png` 배경에 비가 이미 그려져 있음 | 실내 건조 버전으로 아트 교체 |
| **P1 (권장)** | 밝기(luminance) 마스크가 바닥까지 "유리"로 오인 | 창문 좌표/마스크 PNG로 교체 |
| **P2 (정리)** | `Rain` CPUParticles2D 씬에 잔존 | 노드 삭제 또는 visible=false |

> **한 줄 요약:** 배경 PNG에서 실내 비를 지우고, 코드는 밝기 마스크 대신 **창문 영역 마스크**로 바꾸면 창밖에만 비가 내립니다.

---

## 1. 원인 진단 (상세)

### 1-1. 배경 이미지에 비가 이미 그려져 있음 (가장 큰 원인)

`assets/sprites/cafe_bg.png`를 확인하면 **바닥·카운터·벽까지** 세로 빗줄기가 이미 박혀 있습니다.

- 런타임 셰이더/파티클을 아무리 잘해도 **배경 텍스처에 그려진 비는 코드로 지울 수 없습니다.**
- `비.PNG` 스크린샷의 바닥 빗줄기는 이 레이어가 주원인입니다.

### 1-2. 밝기(luminance) 마스크 실패

현재 `cafe_background.gd`는 배경 밝기로 "유리만" 판별합니다.

**현재 셰이더 핵심 (문제 구간):**

```glsl
uniform sampler2D bg_tex;
uniform float lum_lo = 0.20;    // 이 밝기 이상만 유리로 간주
uniform float lum_hi = 0.36;
uniform float bot_a = 0.50;     // 창문 아래 페이드아웃
uniform float bot_b = 0.58;

float lum = dot(bg.rgb, vec3(0.299, 0.587, 0.114));
float glass = smoothstep(lum_lo, lum_hi, lum);
float band = smoothstep(top_a, top_b, UV.y) * (1.0 - smoothstep(bot_a, bot_b, UV.y));
COLOR = vec4(c.rgb, strength * glass * band);
```

**실측 결과 (`cafe_bg.png` 1376×768):**

| Y 좌표 | 영역 | 밝은 픽셀 X 범위 | 평균 밝기 |
|--------|------|------------------|-----------|
| y=200 | 창문 중앙 | 82 ~ 1269 | 91.0 |
| y=360 | 창문 하단 | 247 ~ 1294 | 103.5 |
| y=480 | 카운터/중간 | 204 ~ 1373 | 98.0 |
| y=560 | **바닥** | **144 ~ 1272** | **84.4** |

→ `lum_lo=0.20`(≈51/255) 기준으로 **바닥도 "유리"로 오인**되어 셰이더 비가 실내까지 그려집니다.

**창문 프레임(어두운 기둥) X 좌표 (y=200 기준):**

| 기둥 | X (px) |
|------|--------|
| 1 | ~207 |
| 2 | ~439 |
| 3 | ~706 |
| 4 | ~967 |
| 5 | ~1196 |

### 1-3. CPUParticles2D Rain

- `cafe_background.gd` `_ready()`에서 `rain.emitting = false`로 **이미 비활성화**됨.
- 씬(`CafeBackground.tscn`)에는 `$Rain` 노드가 z_index=10으로 **잔존**.
- 현재 보이는 세로 줄기는 주로 **배경 PNG + 셰이더 오버레이** 출처.

### 1-4. MistParticles (부수적)

- `MistParticles` 위치: y=560 (바닥 근처)
- 안개 느낌으로 바닥에 습기 표현 가능 → 필요 시 y=400~500으로 상향 조정.

---

## 2. 솔루션 (우선순위별)

---

### ✅ Solution A — 배경 아트 수정 (필수, 1순위)

**실내는 완전히 말린 배경**을 새로 만듭니다.

#### AI 재생성 프롬프트 예시

```
cozy neon cyberpunk cafe interior, large windows showing rainy city outside,
NO rain drops or streaks inside the room, completely dry wooden floor and walls,
rain visible ONLY through window glass, 1280x720, pixel art style
```

#### 수동 편집 (포토샵 / 크리타 / GIMP)

1. `cafe_bg.png` 열기
2. 바닥·카운터·벽의 **빗줄기 레이어 삭제** (또는 inpainting)
3. **창문 4칸 안(도시 뷰)** 만 비 유지
4. 저장 후 Godot에서 재임포트

#### 파일 교체

```
assets/sprites/cafe_bg.png  →  실내 건조 버전으로 교체
```

⚠️ 신규 PNG는 Godot `--editor --quit`로 임포트해야 `.import` 생성됨.

**이 작업 없이는 `비.PNG`처럼 바닥에 비가 남습니다.**

---

### ✅ Solution B — 밝기 마스크 → 창문 좌표(Rect) 마스크 (코드, 2순위)

밝기 대신 **창문 4칸 좌표**로만 비를 그립니다.

#### 창문 4칸 좌표 (1376×768 원본 기준)

| 창문 | X 시작 | X 끝 | Y 시작 | Y 끝 |
|------|--------|------|--------|------|
| 1번 | 220 | 439 | 80 | 380 |
| 2번 | 460 | 706 | 80 | 380 |
| 3번 | 721 | 967 | 80 | 380 |
| 4번 | 984 | 1196 | 80 | 380 |

#### UV 정규화 값 (0~1, 1376×768 기준)

| 창문 | win (x_min, y_min, x_max, y_max) |
|------|----------------------------------|
| 1번 | (0.160, 0.104, 0.319, 0.495) |
| 2번 | (0.334, 0.104, 0.513, 0.495) |
| 3번 | (0.524, 0.104, 0.703, 0.495) |
| 4번 | (0.715, 0.104, 0.869, 0.495) |

#### 교체할 셰이더 코드

`cafe_background.gd`의 `RAIN_SHADER` 상수를 아래로 **교체**:

```glsl
shader_type canvas_item;
render_mode blend_add;

uniform float speed = 0.06;
uniform float strength = 0.55;

// 창문 4칸 (UV 0~1) — 배경 아트 변경 시 에디터에서 미세조정
uniform vec4 win1 = vec4(0.160, 0.104, 0.319, 0.495);
uniform vec4 win2 = vec4(0.334, 0.104, 0.513, 0.495);
uniform vec4 win3 = vec4(0.524, 0.104, 0.703, 0.495);
uniform vec4 win4 = vec4(0.715, 0.104, 0.869, 0.495);

bool in_rect(vec2 uv, vec4 r) {
    return uv.x >= r.x && uv.x <= r.z && uv.y >= r.y && uv.y <= r.w;
}

void fragment() {
    vec2 uv = UV;
    uv.y -= TIME * speed;
    vec4 c = texture(TEXTURE, uv);

    float mask = 0.0;
    if (in_rect(UV, win1)) mask = 1.0;
    if (in_rect(UV, win2)) mask = 1.0;
    if (in_rect(UV, win3)) mask = 1.0;
    if (in_rect(UV, win4)) mask = 1.0;

    COLOR = vec4(c.rgb, strength * mask);
}
```

#### `cafe_background.gd` 수정 사항

1. `RAIN_SHADER` 상수를 위 코드로 교체
2. `_setup_rain_glass()`에서 아래 **삭제**:
   ```gdscript
   mat.set_shader_parameter("bg_tex", backdrop.texture)
   ```
3. 셰이더에서 `bg_tex`, `lum_lo`, `lum_hi`, `top_a/b`, `bot_a/b` uniform 제거됨

**장점:** 기둥·바닥·선반으로 비가 새지 않음  
**단점:** 배경 아트를 바꾸면 창문 좌표를 다시 맞춰야 함

---

### ✅ Solution C — `window_rain_mask.png` 마스크 (가장 안정적)

#### Step 1: 마스크 이미지 생성

1. **1280×720** (또는 1376×768) 검은 PNG 생성
2. 창문 4칸 영역만 **흰색(255)** 으로 칠하기
3. 나머지 전부 **검정(0)**

```
assets/sprites/window_rain_mask.png
```

#### Step 2: 셰이더

```glsl
shader_type canvas_item;
render_mode blend_add;

uniform sampler2D mask_tex;
uniform float speed = 0.06;
uniform float strength = 0.55;

void fragment() {
    vec2 uv = UV;
    uv.y -= TIME * speed;
    vec4 c = texture(TEXTURE, uv);
    float mask = texture(mask_tex, UV).r;
    COLOR = vec4(c.rgb, strength * mask);
}
```

#### Step 3: GDScript

```gdscript
const MASK_PATH := "res://assets/sprites/window_rain_mask.png"

func _setup_rain_glass() -> void:
    # ... 기존 Sprite2D 생성 코드 ...
    var mask_tex: Texture2D = load(MASK_PATH)
    if mask_tex:
        mat.set_shader_parameter("mask_tex", mask_tex)
```

**장점:** Godot/포토샵에서 마스크만 수정, 좌표 하드코딩 불필요  
**단점:** 마스크 PNG 파일 1개 추가 관리

---

### ⚠️ Solution D — 파라미터만 조정 (임시, 근본 해결 아님)

`CONTINUE.md` 및 기존 코드 튜닝:

| 파라미터 | 현재 | 권장 (임시) |
|----------|------|-------------|
| `lum_lo` | 0.20 | 0.40 ~ 0.50 |
| `lum_hi` | 0.36 | 0.50 ~ 0.60 |
| `bot_a` | 0.50 | 0.42 |
| `bot_b` | 0.58 | 0.48 |

**한계:** 셰이더 오버레이만 줄이고, **배경 PNG에 박힌 바닥 비는 그대로** 남습니다.

---

## 3. 권장 작업 순서

```
Step 1  cafe_bg.png 실내 비 제거 (Solution A)          ← 반드시
Step 2  luminance 마스크 → rect 또는 mask 마스크 (B/C)
Step 3  F5 Play 검증
Step 4  Rain CPUParticles2D 노드 삭제 또는 visible=false
Step 5  (선택) MistParticles y 위치 560 → 450 조정
```

---

## 4. 목표 레이어 구조

```
[Backdrop]           cafe_bg.png — 실내 건조, 창밖 도시만
    ↓
[RainGlass + mask]   창문 4칸에만 빗물 셰이더 (z_index=6)
    ↓
[MistParticles]      y=400~500 근처 (은은한 안개, z_index=3)
    ↓
[NeonDust]           z_index=4
    ↓
[고객 / 데코 / UI]   YSortRoot, CanvasLayer
```

### 현재 vs 목표

| 레이어 | 현재 | 목표 |
|--------|------|------|
| Backdrop | 실내+비 baked | 실내 건조 |
| Rain CPUParticles | emitting=false (잔존) | 삭제 |
| RainGlass shader | luminance 마스크 | rect/mask 마스크 |
| MistParticles | y=560 (바닥) | y=450 (창 하단) |

---

## 5. F5 검증 체크리스트

Play(F5) 실행 후 아래를 확인:

- [ ] 바닥 나무판에 세로 빗줄기 **없음**
- [ ] 창문 유리 영역 안에서만 비가 아래로 흐름
- [ ] 창문 기둥(세로 프레임, x≈207/439/706/967)에는 비 **없음**
- [ ] 카운터·선반·벽면에 비 **없음**
- [ ] Ambient ON/OFF 전환 후에도 동일
- [ ] 데코 배치/철거 후에도 비 영역 변화 없음
- [ ] 스냅샷(📸 Share Cafe) 캡처 시 실내 건조 확인

### 미세조정 가이드

| 증상 | 조치 |
|------|------|
| 비가 창문 아래로 너무 내려옴 | `win*.w` (y_max) 0.495 → 0.46 |
| 비가 창문 위 천장까지 보임 | `win*.y` (y_min) 0.104 → 0.13 |
| 비가 기둥에 걸침 | win x_min/x_max ±0.01 조정 |
| 비가 너무 진함 | `strength` 0.55 → 0.40 |
| 비가 너무 빠름 | `speed` 0.06 → 0.04 |

---

## 6. 관련 파일 목록

| 파일 | 역할 |
|------|------|
| `scripts/cafe_background.gd` | 비 셰이더, 파티클 on/off |
| `scenes/CafeBackground.tscn` | Rain, MistParticles, Backdrop 노드 |
| `assets/sprites/cafe_bg.png` | 카페 배경 (비 baked — 수정 대상) |
| `assets/sprites/rain_glass.png` | 빗물 텍스처 (셰이더용) |
| `assets/sprites/window_rain_mask.png` | (신규) 창문 마스크 |
| `CONTINUE.md` | Play 검증 TODO #2 |

---

## 7. Git 커밋 이력 (비 관련)

```
e9d939f fix: rain masked to glass by bg luminance + visualizer
fed6f66 fix: rain masked to window band only
aa05f98 fix: rain on window only (animated shader)
048aa39 feat: rain-on-glass window effect (Higgsfield overlay)
```

→ luminance 방식으로 여러 번 수정했으나 **배경 PNG baked rain + 바닥 밝기** 때문에 한계에 도달한 상태.

---

## 8. FAQ

**Q. 셰이더만 고치면 되나요?**  
A. 아니요. `cafe_bg.png`에 박힌 비가 주원인이므로 **아트 수정이 필수**입니다.

**Q. CPUParticles Rain을 다시 켜도 되나요?**  
A. 전체화면 emission은 마스킹 없이 실내까지 쏟아집니다. 켜려면 창문 4개 영역에 각각 별도 파티클 + clip 필요.

**Q. 웹(itch.io) 빌드에서도 동일한가요?**  
A. Godot 씬 비는 동일. 단 `export/lofi_custom_shell.html`의 CSS `.rain`은 **로딩 화면용**이며 게임 내 비와 별개입니다.

**Q. 배경을 안 바꾸고 덮을 수 있나요?**  
A. 실내 영역에 불투명 오버레이를 깔면 가능하나, 조명/질감이 망가집니다. **건조 배경 재생성이 정석**입니다.

---

*본 문서는 CozyNeonRainCafe 비(雨) 실내 유입 이슈 분석 및 수정 가이드입니다.*  
*분석 기준: 비.PNG, cafe_bg.png 픽셀 분석, cafe_background.gd, Godot 4.6.3*