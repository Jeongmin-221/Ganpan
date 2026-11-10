# Traversation — 간판·학습 카드·학습 콘텐츠 전수 감사

- 감사일: 2026-11-10
- 범위: 학습 카드 115개, 원본 간판 콘텐츠 68개, 카드 이미지 98장(실사 18 + AI 80), 연결 단어·예문·회화 전체, 종합 테스트 문항 134개와 선택지 생성 규칙
- 성격: **읽기 전용 감사.** 앱 코드, 카드, 이미지, ID, 저장 구조, 테스트는 하나도 바꾸지 않았다. 커밋·push 없음.
- 함께 보는 문서: [NON_SIGN_CONTENT_LIST.md](NON_SIGN_CONTENT_LIST.md) — 간판이 아닌 콘텐츠 전체 목록(보고서 A)

---

## 1. 핵심 결론

1. **간판 카드 80개(고유 간판 68개) 중 21개 카드(고유 17개)는 간판도 안내 표지도 아닌 일반 단어다.** 커피, 포장, 김밥, 메뉴, 계산, 매장 식사, 주문, 디카페인, 교환, 환불, 카드 결제, 체크인, 체크아웃, 객실, 조식, 와이파이, 입장권. 이 카드들은 지금 종합 테스트에서 "What does this sign mean?"(이 간판은 무슨 뜻인가요?) 문제로 나온다.
2. **엄밀한 의미의 실제 간판(A)은 고유 13개, 카드 16개뿐이다.** 나머지 유효한 간판 콘텐츠(고유 38개, 카드 43개)는 출구·주차·화장실·촬영 금지 같은 **안내 표지(B)**다. 학습 가치는 충분하므로 삭제 대상이 아니라 "안내 표지" 유형으로 구분하면 된다.
3. **실제 사진 18장 중 11장은 학습 표현이 사진에 없거나 읽을 수 없다.** 김밥(음식 접시), 조식(아침 식사 접시), 메뉴(영문 메뉴판), 카페("Coffee shop 프린세스"), 셀프("COLA SELF"), 분식(가게 이름만 보임), 승강장(역명판 "신촌"), 버스 정류장(정류장 이름만 보임), 체크인(로비만 보임), 출구·매표소(글자 판독 불가). 이 사진들이 16개 카드에 쓰인다. 기존 기록은 실사 18장을 원본 보존 대상으로만 다뤄서 내용은 검수되지 않았다.
4. **AI 이미지 80장에서 한국어 철자 오류는 0건이다.** 대신 15장은 현실에서 보기 어려운 장면이다. 예를 들어 "반찬" 탁상 팻말, "안녕하세요" 팻말, 캐리어 위 "공항에 가고 싶어요" 팻말, 단독 "매장 식사" 간판, "객실" 명판, 대사가 인쇄된 "드시고 가세요?" 팻말 등이다. 일반 단어와 회화를 간판처럼 보이게 만든 사례가 이 안에 들어 있다.
5. **종합 테스트의 간판 문제는 레슨에서 본 사진이 아니라 예전 그래픽(SVG 58개, 구 AI 합성 이미지 6장)을 보여준다.** 간판 문항 80개 전부가 해당한다. 그래픽 표지 자체는 한국어가 정확하지만 실제 간판이 아니라 합성 그래픽이다.

---

## 2. 판정 기준과 방법

### 2.1 콘텐츠 유형(독립 판정)

코드의 `sign`, `signWord`, `signVocabularyLinks` 같은 이름은 판정에 쓰지 않았다. 표현의 실제 의미, 실제 사용 형태, 이미지를 함께 보고 판정했다.

| 코드 | 유형 | 기준 |
|---|---|---|
| A | 실제 간판 | 상점·시설·기관의 이름이나 업종을 표시(약국, 호텔, 병원, 경찰서, ○○분식) |
| B | 안내 표지판 | 장소 안에서 방향·행동·상태·위치를 안내(출구, 주차, 화장실, 촬영 금지, 픽업, 할인) |
| C | 일반 단어·표현 | 독립 어휘. 간판이나 안내문에 일부로 등장할 수는 있지만 그 자체가 표지는 아님(김밥, 메뉴, 체크인) |
| D | 회화·상황 표현 | 사람 사이의 발화나 대화(얼마예요?, 공항에 가고 싶어요) |
| E | 간판으로 보기 어려운 이미지 | **이미지 축으로 따로 판정**(2.2). 같은 표현이라도 이미지 문제는 이미지를 바꿔 해결하므로 콘텐츠 유형과 섞지 않았다 |
| F | 판단 불가 | 자료 부족. 이번 감사에서는 **0건** |

### 2.2 이미지 판정(98장 전부 직접 확인)

| 코드 | 의미 |
|---|---|
| OK | 학습 표현이 이미지 속 간판·표지·화면에 분명하게 보임 |
| P | 표현이 보이지만 일부이거나 작아서 3열 썸네일에서 식별이 어려움 |
| X | **E 해당.** 학습 표현이 이미지에 없거나 판독 불가(간판 없는 사물·음식 사진, 다른 문구, 영문만 있는 경우) |
| U | 문구는 정확하지만 현실에서 보기 어려운 표지 형태이거나 상황이 충돌함(AI 이미지) |

### 2.3 실행 방법

- **데이터 추출:** 앱의 `integratedCards()`, `cardLesson()`, `cardPhoto()`, `integratedQuestions()`를 그대로 호출하는 일회용 읽기 전용 테스트를 프로젝트 밖(임시 폴더)에서 실행했다. 화면에 실제로 나오는 카드 115개, 레슨 구성, 이미지, 테스트 문항 134개와 선택지를 그대로 덤프했다. 프로젝트 파일은 만들거나 바꾸지 않았다.
- **이미지 확인:** 98장을 카테고리 라벨이 붙은 대조 시트로 확인했다. 작은 글씨가 있는 실사 8장과 회화 이미지 9장은 800×600 원본 크기나 확대 크롭으로 다시 확인했다.
- **추가 확인:** 테스트 화면에 나오는 예전 간판 그래픽(SVG 58개, `assets/signs/sign-0~5.jpg` 6장)도 렌더링해서 직접 확인했다.
- **기존 기록:** Codex의 "검수 완료"(`docs/AI_CARD_PHOTO_REPORT.md`, `CARD_PHOTO_STATUS.json`)는 참고만 했고 모든 판정을 다시 내렸다.

---

## 3. 보고서 D — 전체 콘텐츠 현황

### 3.1 카드 115개 분류(누락 없음 검증)

| 구분 | 카드 수 | 내역 |
|---|---:|---|
| 전체 학습 카드 | **115** | 간판 카드 80 + 표현 카드 11 + 대화 카드 24 |
| A 실제 간판 | **16** | 고유 13 |
| B 안내 표지 | **43** | 고유 38 |
| C 일반 단어 | **29** | 간판 카드로 분류된 21(고유 17) + 표현 카드 8 |
| D 회화·상황 | **27** | 대화 카드 24 + 표현 카드 3(공항에 가고 싶어요, 안녕하세요, 천천히 말해 주세요) |
| 합계 검증 | 16+43+29+27 = **115** ✓ | 간판 카드 80 = A16 + B43 + C21 ✓ |

### 3.2 원본 간판 68개 별도 집계

| 유형 | 고유 수 | 카드 수 |
|---|---:|---:|
| A 실제 간판 | 13 | 16 |
| B 안내 표지 | 38 | 43 |
| C 일반 단어·표현 | 17 | 21 |
| D 회화·상황 | 0 | 0 |
| F 판단 불가 | 0 | 0 |
| 합계 | **68** | **80** |
| (이미지 축) E — 레슨 이미지가 해당 간판을 보여주지 않음 | 11 | 14 |

같은 간판이 여러 카테고리에 들어가서 카드가 12개 더 많다. 영업중 3, 계산 3, 포장·메뉴·약국·편의점·출구·주차·매표소·안내 각 2.

### 3.3 요구 수치

| 항목 | 수치 | 비고 |
|---|---:|---|
| 전체 학습 카드 수 | 115 | |
| 실제 간판 카드 수(A) | 16 | 고유 13 |
| 안내 표지판 카드 수(B) | 43 | 고유 38 |
| 일반 단어 카드 수(C) | 29 | 그중 21개가 간판으로 분류됨 |
| 회화·상황 카드 수(D) | 27 | |
| **분류 오류 카드 수** | **21** | 간판 카드인데 A·B가 아님(고유 17). 보고서 A 참고 |
| **이미지가 간판(학습 문구)을 보여주지 않는 카드 수** | **16** | 이미지 X 판정. 간판 카드 14 + 그 사진을 빌려 쓰는 대화 카드 2. 실사 11장 |
| 이미지 문구가 부분적·작아 썸네일 식별이 어려운 카드 | 8 | 이미지 P 판정 |
| **이미지와 학습 표현이 불일치하는 카드 수** | **17** | X 16 + 상황 충돌 1(cafe-milk). 비현실적 연출 U는 16개 카드 별도 |
| **한국어 오류 이미지 수** | **0** | AI 80장의 철자 오류 없음. 실사의 한글도 오류 없음(문구가 학습 표현과 다른 것은 불일치로 집계) |
| **부적절한 단어·회화 연결 수** | **41건** | 단어 연결 21, 예문·회화 19, 번역 1행(5개 항목). 보고서 C |
| **종합 테스트에 영향을 주는 오류 수** | **30문항 + 구조적 1건** | 30개 문항(134개 중)에 콘텐츠 문제가 있음. 구조적 1건은 간판 문항 80개 전체의 이미지 불일치. 7장 |
| 판단 불가 항목 수 | 0 | |

### 3.4 이미지 98장 판정 집계

| 판정 | 실사 18 | AI 80 | 합계 |
|---|---:|---:|---:|
| OK | 3 | 64 | 67 |
| P 부분·작음 | 4 | 1 | 5 |
| X 문구 없음·판독 불가 | **11** | 0 | **11** |
| U 비현실적 연출·상황 충돌 | 0 | 15 | 15 |
| 합계 | 18 | 80 | **98** |

---

## 4. 원본 간판 68개 집중 감사

| # | 간판 ID | 표현 | 카테고리(카드 수) | 실제 분류 | 판정 근거 | 레슨 이미지 | 이미지 판정 | 권장 조치 |
|---|---|---|---|---|---|---|---|---|
| 1 | `sign:takeaway` | 포장 | restaurant, cafe (2) | C 일반 단어 | 서비스 방식 단어. 실제 안내문은 "포장 가능/포장 주문" 형태 | `assets/photos/sign-takeaway.jpg` (AI) | U — AI. 카운터 탁상 "포장" 팻말 — 실제는 "포장 가능/포장 주문" 문구가 일반적 | "포장 가능" 안내문(B)으로 재정의하거나 테이크아웃 카드의 단어·회화 단계로 이동 |
| 2 | `sign:gimbap` | 김밥 | restaurant (1) | C 일반 단어 | 음식 이름. 사진도 김밥 접시뿐 | `assets/photos/sign-gimbap.jpg` (실사) | X — 실사. 김밥 접시 음식 사진, 간판·문구 없음 | 분식(sign:snack-shop) 카드의 단어 단계로 이동 |
| 3 | `sign:menu` | 메뉴 | restaurant, cafe (2) | C 일반 단어 | 일반 외래어. 사진은 영문 메뉴판 | `assets/photos/sign-menu.jpg` (실사) | X — 실사. 영문 메뉴판(COFFEE/HAND DRIP/PASTA), 한글 "메뉴" 없음 | 식당·주문하는 곳 카드의 단어 단계로 이동 |
| 4 | `sign:open` | 영업중 | restaurant, cafe, shopping (3) | B 안내 표지 | 영업 상태 안내문 | `assets/photos/sign-open.jpg` (AI) | OK — AI. 유리문 "영업중" 아크릴 사인 | 유지(안내 표지) |
| 5 | `sign:checkout` | 계산 | restaurant, cafe, shopping (3) | C 일반 단어 | 행위 명사(계산하다). 장소 표지는 "계산대" | `assets/photos/sign-checkout.jpg` (AI) | OK — AI. 편의점 천장 "계산" 행잉 사인 | 계산대(sign:cashier) 카드의 단어 단계 + "계산해 주세요" 회화로 이동 |
| 6 | `sign:restaurant` | 식당 | restaurant (1) | A 실제 간판 | 업종 간판 | `assets/photos/sign-restaurant.jpg` (실사) | OK — 실사. "프랑스 식당 Salon de Choonja" 라이트박스 | 유지 |
| 7 | `sign:snack-shop` | 분식 | restaurant (1) | A 실제 간판 | 업종 간판(○○분식) | `assets/photos/sign-snack-shop.jpg` (실사) | X — 실사. "나도먹고너도먹고" 상호·오뎅·호떡, "분식" 글자 없음 | 유지, 사진 교체(“분식” 글자 있는 사진) |
| 8 | `sign:dine-in` | 매장 식사 | restaurant (1) | C 일반 단어 | 키오스크·주문 옵션 용어. 단독 간판으로는 거의 쓰이지 않음 | `assets/photos/sign-dine-in.jpg` (AI) | U — AI. 벽에 단독 "매장 식사" 간판 — 실제로는 거의 볼 수 없는 형태 | 주문(키오스크) 단어 단계로 이동, "매장/포장" 선택 학습으로 재구성 |
| 9 | `sign:order` | 주문 | restaurant (1) | C 일반 단어 | 행위 명사. "주문하는 곳"과 의미 중복 | `assets/photos/sign-order.jpg` (AI) | OK — AI. 키오스크 위 "주문" 사인 | 주문하는 곳(B)과 통합하거나 단어 단계로 이동 |
| 10 | `sign:self-service` | 셀프 | restaurant (1) | B 안내 표지 | "물은 셀프" 류 안내문 | `assets/photos/sign-self-service.jpg` (실사) | X — 실사. KFC 음료대 "COLA SELF"(영문), 한글 "셀프" 없음, 브랜드 노출 | 유지(안내 표지), 사진 교체, 예문 교체 |
| 11 | `sign:coffee` | 커피 | cafe (1) | C 일반 단어 | 음료 이름. 간판에서는 상호 일부(○○커피)로만 등장 | `assets/photos/sign-coffee.jpg` (실사) | P — 실사. 커피 트럭 "카톡커피 TAKI OUT COFFEE" — "커피"는 상호의 일부 | 카페(sign:cafe) 카드의 단어 단계로 이동, 커피 사진은 "상호 속 단어" 예시로만 사용 |
| 12 | `sign:cafe` | 카페 | cafe (1) | A 실제 간판 | 업종 간판 | `assets/photos/sign-cafe.jpg` (실사) | X — 실사. "Coffee shop 프린세스" 돌출 간판, "카페" 글자 없음 | 유지, 사진 교체(“카페” 글자 있는 사진) |
| 13 | `sign:order-counter` | 주문하는 곳 | cafe (1) | B 안내 표지 | 매장 내 위치 안내 | `assets/photos/sign-order-counter.jpg` (AI) | OK — AI. 행잉 "주문하는 곳" | 유지(안내 표지) |
| 14 | `sign:pickup` | 픽업 | cafe (1) | B 안내 표지 | 매장 내 위치 안내 | `assets/photos/sign-pickup.jpg` (AI) | OK — AI. 행잉 "픽업" | 유지(안내 표지) |
| 15 | `sign:decaf` | 디카페인 | cafe (1) | C 일반 단어 | 메뉴 용어 | `assets/photos/sign-decaf.jpg` (AI) | OK — AI. 탁상 메뉴 POP "디카페인" | 카페 카드의 단어 단계로 이동 |
| 16 | `sign:takeout` | 테이크아웃 | cafe (1) | B 안내 표지 | 창문·매장 안내 문구 | `assets/photos/sign-takeout.jpg` (AI) | OK — AI. 창문 데칼 "테이크아웃" | 유지(안내 표지), 포장과 같은 의미임을 단어 단계에서 연결 |
| 17 | `sign:exit` | 출구 | transport, directions (2) | B 안내 표지 | 방향·출입 안내 표지 | `assets/photos/sign-exit.jpg` (실사) | X — 실사. 석촌역 6번 출입구 기둥, "출구" 글자 판독 불가 | 유지(안내 표지), 사진 교체 |
| 18 | `sign:parking` | 주차 | transport, directions (2) | B 안내 표지 | 시설 안내 표지(주차장) | `assets/photos/sign-parking.jpg` (실사) | OK — 실사. "P 고객주차장 ←" | 유지(안내 표지) |
| 19 | `sign:subway` | 지하철 | transport (1) | B 안내 표지 | 지하철 입구 안내 표지 | `assets/photos/sign-subway.jpg` (실사) | P — 실사. 눈 오는 지하철 입구, "지하철입구" 세로 글자 작음 | 유지(안내 표지) |
| 20 | `sign:bus-stop` | 버스 정류장 | transport (1) | B 안내 표지 | 정류장 표지 | `assets/photos/sign-bus-stop.jpg` (실사) | X — 실사. 정류장 이름판(서빙고역교차로)만, "버스 정류장" 글자 없음 | 유지, 사진 교체(“버스 정류장”/버스 아이콘이 읽히는 사진) |
| 21 | `sign:platform` | 승강장 | transport (1) | B 안내 표지 | 역 구내 안내 표지 | `assets/photos/sign-platform.jpg` (실사) | X — 실사. 승강장의 역명판 "신촌", "승강장" 글자 없음 | 유지, 사진 교체(“승강장” 글자 있는 사진) |
| 22 | `sign:transfer` | 환승 | transport (1) | B 안내 표지 | 역 구내 안내 표지 | `assets/photos/sign-transfer.jpg` (실사) | P — 실사. 주 표지는 "갈아타는 곳", "환승"은 개찰구 측면·배너에 작게, 2009 타임스탬프 | 유지, 사진 교체 검토(현재 "갈아타는 곳"이 주 표지) |
| 23 | `sign:ticket-office` | 매표소 | transport, sightseeing (2) | A 실제 간판 | 시설 명칭 표지 | `assets/photos/sign-ticket-office.jpg` (실사) | X — 실사. 버스터미널 대합실 원경, "매표소" 판독 불가 | 유지, 사진 교체(“매표소” 글자 판독 불가) |
| 24 | `sign:card-top-up` | 교통카드 충전 | transport (1) | B 안내 표지 | 기계·시설 안내 | `assets/photos/sign-card-top-up.jpg` (AI) | OK — AI. 충전기 "교통카드 충전" | 유지(안내 표지) |
| 25 | `sign:taxi-stand` | 택시 승강장 | transport (1) | B 안내 표지 | 승차 안내 표지 | `assets/photos/sign-taxi-stand.jpg` (AI) | OK — AI. "택시 승강장" 표지 | 유지(안내 표지) |
| 26 | `sign:boarding` | 타는 곳 | transport (1) | B 안내 표지 | 승차 안내 표지 | `assets/photos/sign-boarding.jpg` (실사) | OK — 실사. 지하철 "타는 곳" 천장 표지 | 유지(안내 표지) |
| 27 | `sign:pharmacy` | 약국 | shopping, directions (2) | A 실제 간판 | 시설 간판 | `assets/photos/sign-pharmacy.jpg` (AI) | OK — AI. 녹십자 "약국" 간판 | 유지 |
| 28 | `sign:store` | 편의점 | shopping, directions (2) | A 실제 간판 | 시설 간판 | `assets/photos/sign-store.jpg` (AI) | OK — AI. "편의점" 간판(상호 없음) | 유지 |
| 29 | `sign:discount` | 할인 | shopping (1) | B 안내 표지 | 판촉 안내문 | `assets/photos/sign-discount.jpg` (AI) | OK — AI. 쇼윈도 "할인" 포스터 | 유지(안내 표지) |
| 30 | `sign:cashier` | 계산대 | shopping (1) | B 안내 표지 | 매장 내 위치 안내 | `assets/photos/sign-cashier.jpg` (AI) | OK — AI. 마트 "계산대" 행잉 사인 | 유지(안내 표지) |
| 31 | `sign:exchange` | 교환 | shopping (1) | C 일반 단어 | 절차 명사. 실제 안내문은 "교환·환불" 묶음 | `assets/photos/sign-exchange.jpg` (AI) | U — AI. 탁상 "교환" 팻말 — 실제는 "교환·환불" 안내가 일반적(경미) | 환불과 묶어 "교환·환불" 안내문(B) 1장으로 재정의하거나 쇼핑 단어 단계로 이동 |
| 32 | `sign:refund` | 환불 | shopping (1) | C 일반 단어 | 절차 명사. 실제 안내문은 "교환·환불" 묶음 | `assets/photos/sign-refund.jpg` (AI) | U — AI. 탁상 "환불" 팻말 — 실제는 "교환·환불" 안내가 일반적(경미) | 교환과 통합 또는 쇼핑 단어 단계로 이동 |
| 33 | `sign:tax-free` | 면세 | shopping (1) | B 안내 표지 | 면세 안내 표지(면세점이면 A) | `assets/photos/sign-tax-free.jpg` (AI) | OK — AI. 공항 "면세 TAX-FREE" 매장 | 유지(안내 표지) |
| 34 | `sign:card-payment` | 카드 결제 | shopping (1) | C 일반 단어 | 결제 방식 표현. 실제 안내문은 "카드 결제 가능/카드 전용" | `assets/photos/sign-card-payment.jpg` (AI) | OK — AI. 계산대 탁상 "카드 결제" | "카드 결제 가능" 안내문(B)으로 재정의하거나 계산대 단어 단계로 이동 |
| 35 | `sign:hotel` | 호텔 | stay (1) | A 실제 간판 | 시설 간판 | `assets/photos/sign-hotel.jpg` (AI) | OK — AI. "호텔" 간판(상호 없음) | 유지 |
| 36 | `sign:front-desk` | 프런트 | stay (1) | B 안내 표지 | 시설 내 위치 안내 | `assets/photos/sign-front-desk.jpg` (AI) | OK — AI. 데스크 명패 "프런트" | 유지(안내 표지) |
| 37 | `sign:check-in` | 체크인 | stay (1) | C 일반 단어 | 절차 명사. 실제 표지는 "체크인 카운터/Check-in" | `assets/photos/sign-check-in.jpg` (실사) | X — 실사. 호텔 로비, "체크인" 글자 없음, 인물 얼굴 블러 | 프런트 카드의 단어 단계 + 숙소 회화로 이동 |
| 38 | `sign:check-out` | 체크아웃 | stay (1) | C 일반 단어 | 절차 명사 | `assets/photos/sign-check-out.jpg` (AI) | U — AI. 탁상 "체크아웃" + 침대→ 아이콘 — 아이콘 의미 혼동 | 프런트 카드의 단어 단계 + 숙소 회화로 이동 |
| 39 | `sign:guest-room` | 객실 | stay (1) | C 일반 단어 | 일반 명사. 실제 표지는 호수 또는 "객실 301~320 →" 방향 표지 | `assets/photos/sign-guest-room.jpg` (AI) | U — AI. 객실 문 옆 "객실" 명판 — 실제 객실은 호수로 표시 | 호텔·엘리베이터 단어로 이동하거나 방향 안내 표지(B)로 재정의 |
| 40 | `sign:breakfast` | 조식 | stay (1) | C 일반 단어 | 일반 명사. 실제 표지는 "조식 2F/조식당" | `assets/photos/sign-breakfast.jpg` (실사) | X — 실사. 아침 식사 접시(영문 신문), 간판·문구 없음 | "조식 ○층" 안내 표지(B)로 재정의(새 이미지) 또는 호텔 단어로 이동 |
| 41 | `sign:elevator` | 엘리베이터 | stay (1) | B 안내 표지 | 시설 안내 표지 | `assets/photos/sign-elevator.jpg` (실사) | P — 실사. 지하철 통로 표지 속 "엘리베이터" 작음, 썸네일 식별 어려움 | 유지(안내 표지) |
| 42 | `sign:emergency-stairs` | 비상계단 | stay (1) | B 안내 표지 | 안전 표지 | `assets/photos/sign-emergency-stairs.jpg` (AI) | OK — AI. 방화문 "비상계단" | 유지(안내 표지) |
| 43 | `sign:wifi` | 와이파이 | stay (1) | C 일반 단어 | 설비 이름. 실제 안내문은 "무료 와이파이" + 비밀번호 | `assets/photos/sign-wifi.jpg` (AI) | OK — AI. 로비 탁상 "와이파이" | "무료 와이파이" 안내문(B)으로 재정의하거나 프런트 단어로 이동 |
| 44 | `sign:non-smoking-room` | 금연 객실 | stay (1) | B 안내 표지 | 객실 안내 표지 | `assets/photos/sign-non-smoking-room.jpg` (AI) | OK — AI. 객실 문 "금연 객실" | 유지(안내 표지), 연결 단어 교체 |
| 45 | `sign:entrance` | 입구 | directions (1) | B 안내 표지 | 출입 안내 표지 | `assets/photos/sign-entrance.jpg` (AI) | OK — AI. "입구 →" 표지 | 유지(안내 표지) |
| 46 | `sign:information` | 안내 | directions, everyday (2) | B 안내 표지 | 안내 데스크 표지 | `assets/photos/sign-information.jpg` (AI) | OK — AI. "ⓘ 안내" 데스크 | 유지(안내 표지) |
| 47 | `sign:crosswalk` | 횡단보도 | directions (1) | B 안내 표지 | 교통 표지 | `assets/photos/sign-crosswalk.jpg` (AI) | OK — AI. 횡단보도 교통표지 + "횡단보도" 보조판 | 유지(안내 표지) |
| 48 | `sign:underpass` | 지하도 | directions (1) | B 안내 표지 | 보행 안내 표지 | `assets/photos/sign-underpass.jpg` (AI) | OK — AI. "지하도 ↓" 표지 | 유지(안내 표지) |
| 49 | `sign:this-way` | 이쪽 | directions (1) | B 안내 표지 | 방향 안내(대상 없는 단독 "이쪽"은 드묾) | `assets/photos/sign-this-way.jpg` (AI) | U — AI. 대상 없는 단독 "이쪽 →" 표지(경미) | 유지 가능, "나가는 곳 →"처럼 대상이 있는 표지로 보완 |
| 50 | `sign:construction` | 공사 중 | directions (1) | B 안내 표지 | 공사 안내 표지 | `assets/photos/sign-construction.jpg` (AI) | OK — AI. 보도 "공사 중" 입간판 | 유지(안내 표지) |
| 51 | `sign:tourist-information` | 관광 안내소 | sightseeing (1) | A 실제 간판 | 시설 간판 | `assets/photos/sign-tourist-information.jpg` (AI) | OK — AI. 한옥형 "관광 안내소" | 유지 |
| 52 | `sign:museum` | 박물관 | sightseeing (1) | A 실제 간판 | 시설 간판 | `assets/photos/sign-museum.jpg` (AI) | OK — AI. 석재 "박물관" 표지석 | 유지 |
| 53 | `sign:admission-ticket` | 입장권 | sightseeing (1) | C 일반 단어 | 물건(표) 이름. 장소 표지는 "매표소" | `assets/photos/sign-admission-ticket.jpg` (AI) | OK — AI. 고궁 창구 위 "입장권" 현판 | 매표소 카드의 단어 단계로 이동 |
| 54 | `sign:opening-hours` | 운영 시간 | sightseeing (1) | B 안내 표지 | 운영 안내문 | `assets/photos/sign-opening-hours.jpg` (AI) | OK — AI. 출입문 "운영 시간 09:00–21:00" | 유지(안내 표지) |
| 55 | `sign:closed` | 휴관 | sightseeing (1) | B 안내 표지 | 운영 안내문 | `assets/photos/sign-closed.jpg` (AI) | OK — AI. 출입문 "휴관" 종이 안내 | 유지(안내 표지) |
| 56 | `sign:photos-allowed` | 사진 촬영 가능 | sightseeing (1) | B 안내 표지 | 행동 안내 표지 | `assets/photos/sign-photos-allowed.jpg` (AI) | OK — AI. 전시장 "사진 촬영 가능" 스탠드 | 유지(안내 표지) |
| 57 | `sign:no-photos` | 촬영 금지 | sightseeing (1) | B 안내 표지 | 금지 표지 | `assets/photos/sign-no-photos.jpg` (AI) | OK — AI. 전시실 입구 "촬영 금지" | 유지(안내 표지) |
| 58 | `sign:exhibition` | 전시실 | sightseeing (1) | B 안내 표지 | 시설 내 공간 명칭 표지 | `assets/photos/sign-exhibition.jpg` (AI) | OK — AI. 출입구 위 "전시실" 명판 | 유지(안내 표지) |
| 59 | `sign:park` | 공원 | sightseeing (1) | A 실제 간판 | 장소 표지(실제는 "○○공원") | `assets/photos/sign-park.jpg` (AI) | U — AI. 이름 없는 "공원" 표지석 — 실제는 "○○공원"(경미) | 유지 |
| 60 | `sign:restroom` | 화장실 | everyday (1) | B 안내 표지 | 시설 안내 표지 | `assets/photos/sign-restroom.jpg` (AI) | OK — AI. 공원 화장실 "화장실" 표지 | 유지(안내 표지) |
| 61 | `sign:men` | 남자 | everyday (1) | B 안내 표지 | 시설 안내 표지 | `assets/photos/sign-men.jpg` (AI) | OK — AI. "남자" 세로 표지 | 유지(안내 표지) |
| 62 | `sign:women` | 여자 | everyday (1) | B 안내 표지 | 시설 안내 표지 | `assets/photos/sign-women.jpg` (AI) | OK — AI. "여자" 표지 | 유지(안내 표지) |
| 63 | `sign:occupied` | 사용 중 | everyday (1) | B 안내 표지 | 상태 표시 | `assets/photos/sign-occupied.jpg` (AI) | P — AI. 화장실 잠금 표시 "사용 중" — 썸네일에서 글자 작음 | 유지(안내 표지) |
| 64 | `sign:lost-property` | 분실물 센터 | everyday (1) | A 실제 간판 | 시설 간판 | `assets/photos/sign-lost-property.jpg` (AI) | OK — AI. "분실물 센터" 창구 | 유지 |
| 65 | `sign:police-station` | 경찰서 | everyday (1) | A 실제 간판 | 시설 간판 | `assets/photos/sign-police-station.jpg` (AI) | OK — AI. "경찰서" 간판 | 유지 |
| 66 | `sign:hospital` | 병원 | everyday (1) | A 실제 간판 | 시설 간판 | `assets/photos/sign-hospital.jpg` (AI) | OK — AI. "+ 병원" 간판(병원명 없음) | 유지 |
| 67 | `sign:emergency-exit` | 비상구 | everyday (1) | B 안내 표지 | 안전 표지 | `assets/photos/sign-emergency-exit.jpg` (AI) | OK — AI. 문 "비상구" 녹색 표지 | 유지(안내 표지) |
| 68 | `sign:no-smoking` | 금연 | everyday (1) | B 안내 표지 | 금지 표지 | `assets/photos/sign-no-smoking.jpg` (AI) | OK — AI. 기둥 "금연" 표지 | 유지(안내 표지), 연결 단어 전면 교체 |

---

## 5. 카드 115개 전수표

"위치"는 카테고리 탭에서 통합 카드 그리드의 순서다(간판 → 연결 안 된 표현 → 대화 순). "레슨 단어/예문"은 `cardLesson()`이 실제로 보여주는 항목이다(`lessonExcluded` 적용 후).

| # | 카테고리 / 위치 | 카드 ID | 표현 | 현재 분류 | 실제 분류 | 판정 근거 | 이미지 (실사/AI) | 이미지 판정 | 레슨 단어 | 레슨 예문 | 수정 필요 / 권장 조치 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | restaurant #1 | `restaurant/sign/sign:takeaway` | 포장 | 간판(sign) | C 일반 단어 | 서비스 방식 단어. 실제 안내문은 "포장 가능/포장 주문" 형태 | `assets/photos/sign-takeaway.jpg` (AI) | U — AI. 카운터 탁상 "포장" 팻말 — 실제는 "포장 가능/포장 주문" 문구가 일반적 | — | 포장해 주세요. | **분류 오류 · 이미지 검토** — "포장 가능" 안내문(B)으로 재정의하거나 테이크아웃 카드의 단어·회화 단계로 이동 |
| 2 | restaurant #2 | `restaurant/sign/sign:gimbap` | 김밥 | 간판(sign) | C 일반 단어 | 음식 이름. 사진도 김밥 접시뿐 | `assets/photos/sign-gimbap.jpg` (실사) | X — 실사. 김밥 접시 음식 사진, 간판·문구 없음 | 밥 | 김밥 하나 주세요. | **분류 오류 · 이미지 교체** — 분식(sign:snack-shop) 카드의 단어 단계로 이동 |
| 3 | restaurant #3 | `restaurant/sign/sign:menu` | 메뉴 | 간판(sign) | C 일반 단어 | 일반 외래어. 사진은 영문 메뉴판 | `assets/photos/sign-menu.jpg` (실사) | X — 실사. 영문 메뉴판(COFFEE/HAND DRIP/PASTA), 한글 "메뉴" 없음 | 가격 | 메뉴 좀 볼 수 있을까요? / 얼마예요? | **분류 오류 · 이미지 교체** — 식당·주문하는 곳 카드의 단어 단계로 이동 |
| 4 | restaurant #4 | `restaurant/sign/sign:open` | 영업중 | 간판(sign) | B 안내 표지 | 영업 상태 안내문 | `assets/photos/sign-open.jpg` (AI) | OK — AI. 유리문 "영업중" 아크릴 사인 | — | 지금 영업중이에요. | 유지(안내 표지) |
| 5 | restaurant #5 | `restaurant/sign/sign:checkout` | 계산 | 간판(sign) | C 일반 단어 | 행위 명사(계산하다). 장소 표지는 "계산대" | `assets/photos/sign-checkout.jpg` (AI) | OK — AI. 편의점 천장 "계산" 행잉 사인 | — | 계산해 주세요. | **분류 오류** — 계산대(sign:cashier) 카드의 단어 단계 + "계산해 주세요" 회화로 이동 |
| 6 | restaurant #6 | `restaurant/sign/sign:restaurant` | 식당 | 간판(sign) | A 실제 간판 | 업종 간판 | `assets/photos/sign-restaurant.jpg` (실사) | OK — 실사. "프랑스 식당 Salon de Choonja" 라이트박스 | 테이블, 인분, 메뉴 | 메뉴 좀 볼 수 있을까요? | 유지 |
| 7 | restaurant #7 | `restaurant/sign/sign:snack-shop` | 분식 | 간판(sign) | A 실제 간판 | 업종 간판(○○분식) | `assets/photos/sign-snack-shop.jpg` (실사) | X — 실사. "나도먹고너도먹고" 상호·오뎅·호떡, "분식" 글자 없음 | 김밥, 맵다, 인분 | 김밥 하나 주세요. | **이미지 교체** — 유지, 사진 교체(“분식” 글자 있는 사진) |
| 8 | restaurant #8 | `restaurant/sign/sign:dine-in` | 매장 식사 | 간판(sign) | C 일반 단어 | 키오스크·주문 옵션 용어. 단독 간판으로는 거의 쓰이지 않음 | `assets/photos/sign-dine-in.jpg` (AI) | U — AI. 벽에 단독 "매장 식사" 간판 — 실제로는 거의 볼 수 없는 형태 | 테이블, 숟가락, 젓가락 | — | **분류 오류 · 이미지 검토** — 주문(키오스크) 단어 단계로 이동, "매장/포장" 선택 학습으로 재구성 |
| 9 | restaurant #9 | `restaurant/sign/sign:order` | 주문 | 간판(sign) | C 일반 단어 | 행위 명사. "주문하는 곳"과 의미 중복 | `assets/photos/sign-order.jpg` (AI) | OK — AI. 키오스크 위 "주문" 사인 | 메뉴, 인분 | 메뉴 좀 볼 수 있을까요? | **분류 오류** — 주문하는 곳(B)과 통합하거나 단어 단계로 이동 |
| 10 | restaurant #10 | `restaurant/sign/sign:self-service` | 셀프 | 간판(sign) | B 안내 표지 | "물은 셀프" 류 안내문 | `assets/photos/sign-self-service.jpg` (실사) | X — 실사. KFC 음료대 "COLA SELF"(영문), 한글 "셀프" 없음, 브랜드 노출 | 물, 숟가락, 젓가락 | 물 좀 주세요. | **이미지 교체** — 유지(안내 표지), 사진 교체, 예문 교체 |
| 11 | restaurant #11 | `restaurant/expression/vocab:side-dish` | 반찬 | 표현(expression) | C 일반 단어 | 음식 단어. AI 이미지가 "반찬" 팻말을 만들어 간판처럼 보임 | `assets/photos/expression-vocab-side-dish.jpg` (AI) | U — AI. 반찬 옆 "반찬" 탁상 팻말 — 현실에 없는 표지 | — | — | **이미지 검토** — 단어/회화 단계 유지 |
| 12 | restaurant #12 | `restaurant/dialogue/dialogue:takeaway` | Ordering to go | 대화(dialogue) | D 회화·상황 | 상황 회화 | `assets/photos/dialogue-dialogue-takeaway.jpg` (AI, 연결:sign:takeaway) | U — AI. 직원 대사 "드시고 가세요?"가 카운터 팻말로 인쇄됨 | — | — | **이미지 검토** — 회화 단계 유지 |
| 13 | restaurant #13 | `restaurant/dialogue/dialogue:restaurant-dine-in` | A table for two | 대화(dialogue) | D 회화·상황 | 상황 회화 | `assets/photos/dialogue-dialogue-restaurant-dine-in.jpg` (AI, 연결:sign:dine-in) | OK — AI. 회화 장면, 휴대폰/종이 한국어 문구 정확 | — | — | 회화 단계 유지 |
| 14 | restaurant #14 | `restaurant/dialogue/dialogue:restaurant-allergy` | Checking ingredients | 대화(dialogue) | D 회화·상황 | 상황 회화 | `assets/photos/dialogue-dialogue-restaurant-allergy.jpg` (AI) | OK — AI. 회화 장면, 휴대폰/종이 한국어 문구 정확 | — | — | 회화 단계 유지 |
| 15 | cafe #1 | `cafe/sign/sign:coffee` | 커피 | 간판(sign) | C 일반 단어 | 음료 이름. 간판에서는 상호 일부(○○커피)로만 등장 | `assets/photos/sign-coffee.jpg` (실사) | P — 실사. 커피 트럭 "카톡커피 TAKI OUT COFFEE" — "커피"는 상호의 일부 | 우유, 설탕 | 커피 한 잔 주세요. | **분류 오류 · 이미지 검토** — 카페(sign:cafe) 카드의 단어 단계로 이동, 커피 사진은 "상호 속 단어" 예시로만 사용 |
| 16 | cafe #2 | `cafe/sign/sign:takeaway` | 포장 | 간판(sign) | C 일반 단어 | 서비스 방식 단어. 실제 안내문은 "포장 가능/포장 주문" 형태 | `assets/photos/sign-takeaway.jpg` (AI) | U — AI. 카운터 탁상 "포장" 팻말 — 실제는 "포장 가능/포장 주문" 문구가 일반적 | 컵 | 포장해 주세요. | **분류 오류 · 이미지 검토** — "포장 가능" 안내문(B)으로 재정의하거나 테이크아웃 카드의 단어·회화 단계로 이동 |
| 17 | cafe #3 | `cafe/sign/sign:menu` | 메뉴 | 간판(sign) | C 일반 단어 | 일반 외래어. 사진은 영문 메뉴판 | `assets/photos/sign-menu.jpg` (실사) | X — 실사. 영문 메뉴판(COFFEE/HAND DRIP/PASTA), 한글 "메뉴" 없음 | 가격 | 메뉴 좀 볼 수 있을까요? / 얼마예요? | **분류 오류 · 이미지 교체** — 식당·주문하는 곳 카드의 단어 단계로 이동 |
| 18 | cafe #4 | `cafe/sign/sign:open` | 영업중 | 간판(sign) | B 안내 표지 | 영업 상태 안내문 | `assets/photos/sign-open.jpg` (AI) | OK — AI. 유리문 "영업중" 아크릴 사인 | — | 지금 영업중이에요. | 유지(안내 표지) |
| 19 | cafe #5 | `cafe/sign/sign:checkout` | 계산 | 간판(sign) | C 일반 단어 | 행위 명사(계산하다). 장소 표지는 "계산대" | `assets/photos/sign-checkout.jpg` (AI) | OK — AI. 편의점 천장 "계산" 행잉 사인 | — | 계산해 주세요. | **분류 오류** — 계산대(sign:cashier) 카드의 단어 단계 + "계산해 주세요" 회화로 이동 |
| 20 | cafe #6 | `cafe/sign/sign:cafe` | 카페 | 간판(sign) | A 실제 간판 | 업종 간판 | `assets/photos/sign-cafe.jpg` (실사) | X — 실사. "Coffee shop 프린세스" 돌출 간판, "카페" 글자 없음 | 커피, 차, 라테 | 커피 한 잔 주세요. | **이미지 교체** — 유지, 사진 교체(“카페” 글자 있는 사진) |
| 21 | cafe #7 | `cafe/sign/sign:order-counter` | 주문하는 곳 | 간판(sign) | B 안내 표지 | 매장 내 위치 안내 | `assets/photos/sign-order-counter.jpg` (AI) | OK — AI. 행잉 "주문하는 곳" | 메뉴, 크기 | 메뉴 좀 볼 수 있을까요? | 유지(안내 표지) |
| 22 | cafe #8 | `cafe/sign/sign:pickup` | 픽업 | 간판(sign) | B 안내 표지 | 매장 내 위치 안내 | `assets/photos/sign-pickup.jpg` (AI) | OK — AI. 행잉 "픽업" | 컵, 빨대, 커피 | 커피 한 잔 주세요. | 유지(안내 표지) |
| 23 | cafe #9 | `cafe/sign/sign:decaf` | 디카페인 | 간판(sign) | C 일반 단어 | 메뉴 용어 | `assets/photos/sign-decaf.jpg` (AI) | OK — AI. 탁상 메뉴 POP "디카페인" | 커피, 우유, 설탕 | 커피 한 잔 주세요. | **분류 오류** — 카페 카드의 단어 단계로 이동 |
| 24 | cafe #10 | `cafe/sign/sign:takeout` | 테이크아웃 | 간판(sign) | B 안내 표지 | 창문·매장 안내 문구 | `assets/photos/sign-takeout.jpg` (AI) | OK — AI. 창문 데칼 "테이크아웃" | 포장, 컵, 빨대 | 포장해 주세요. | 유지(안내 표지), 포장과 같은 의미임을 단어 단계에서 연결 |
| 25 | cafe #11 | `cafe/expression/water` | 물 | 표현(expression) | C 일반 단어 | 일반 단어 | `assets/photos/expression-water.jpg` (AI) | OK — AI. 물통 "물" 라벨(셀프바) | — | 물 좀 주세요. | 단어/회화 단계 유지 |
| 26 | cafe #12 | `cafe/expression/vocab:ice` | 얼음 | 표현(expression) | C 일반 단어 | 일반 단어 | `assets/photos/expression-vocab-ice.jpg` (AI) | OK — AI. 얼음통 "얼음" 라벨(셀프바) | — | — | 단어/회화 단계 유지 |
| 27 | cafe #13 | `cafe/expression/vocab:hot` | 뜨겁다 | 표현(expression) | C 일반 단어 | 형용사 사전형. 카페에서 그대로 쓰지 않음 | `assets/photos/expression-vocab-hot.jpg` (AI) | U — AI. 휴대폰 화면에 사전형 "뜨겁다" — 실제 발화·표지 아님 | — | — | **이미지 검토** — 단어/회화 단계 유지 |
| 28 | cafe #14 | `cafe/dialogue/dialogue:coffee` | Ordering a coffee | 대화(dialogue) | D 회화·상황 | 상황 회화 | `assets/photos/sign-coffee.jpg` (실사, 연결:sign:coffee) | P — 실사. 커피 트럭 "카톡커피 TAKI OUT COFFEE" — "커피"는 상호의 일부 | — | — | **이미지 검토** — 회화 단계 유지 |
| 29 | cafe #15 | `cafe/dialogue/dialogue:cafe-iced-latte` | Ordering an iced latte | 대화(dialogue) | D 회화·상황 | 상황 회화 | `assets/photos/dialogue-dialogue-cafe-iced-latte.jpg` (AI, 연결:sign:order-counter) | OK — AI. 회화 장면, 휴대폰/종이 한국어 문구 정확 | — | — | 회화 단계 유지 |
| 30 | cafe #16 | `cafe/dialogue/dialogue:cafe-milk` | Milk and sugar | 대화(dialogue) | D 회화·상황 | 상황 회화 | `assets/photos/dialogue-dialogue-cafe-milk.jpg` (AI) | U — AI. 매장 테이블·머그잔 장면 — 대화는 "포장해 주세요"로 끝나 상황 충돌 | — | — | **이미지 검토** — 회화 단계 유지 |
| 31 | transport #1 | `transport/sign/sign:exit` | 출구 | 간판(sign) | B 안내 표지 | 방향·출입 안내 표지 | `assets/photos/sign-exit.jpg` (실사) | X — 실사. 석촌역 6번 출입구 기둥, "출구" 글자 판독 불가 | 역 | 출구가 어디예요? | **이미지 교체** — 유지(안내 표지), 사진 교체 |
| 32 | transport #2 | `transport/sign/sign:parking` | 주차 | 간판(sign) | B 안내 표지 | 시설 안내 표지(주차장) | `assets/photos/sign-parking.jpg` (실사) | OK — 실사. "P 고객주차장 ←" | 요금 | 여기에 주차해도 돼요? | 유지(안내 표지) |
| 33 | transport #3 | `transport/sign/sign:subway` | 지하철 | 간판(sign) | B 안내 표지 | 지하철 입구 안내 표지 | `assets/photos/sign-subway.jpg` (실사) | P — 실사. 눈 오는 지하철 입구, "지하철입구" 세로 글자 작음 | 역, 노선 | 지하철역이 어디예요? | **이미지 검토** — 유지(안내 표지) |
| 34 | transport #4 | `transport/sign/sign:bus-stop` | 버스 정류장 | 간판(sign) | B 안내 표지 | 정류장 표지 | `assets/photos/sign-bus-stop.jpg` (실사) | X — 실사. 정류장 이름판(서빙고역교차로)만, "버스 정류장" 글자 없음 | 버스, 노선, 목적지 | — | **이미지 교체** — 유지, 사진 교체(“버스 정류장”/버스 아이콘이 읽히는 사진) |
| 35 | transport #5 | `transport/sign/sign:platform` | 승강장 | 간판(sign) | B 안내 표지 | 역 구내 안내 표지 | `assets/photos/sign-platform.jpg` (실사) | X — 실사. 승강장의 역명판 "신촌", "승강장" 글자 없음 | 목적지 | — | **이미지 교체** — 유지, 사진 교체(“승강장” 글자 있는 사진) |
| 36 | transport #6 | `transport/sign/sign:transfer` | 환승 | 간판(sign) | B 안내 표지 | 역 구내 안내 표지 | `assets/photos/sign-transfer.jpg` (실사) | P — 실사. 주 표지는 "갈아타는 곳", "환승"은 개찰구 측면·배너에 작게, 2009 타임스탬프 | 노선, 지하철 | 지하철역이 어디예요? | **이미지 검토** — 유지, 사진 교체 검토(현재 "갈아타는 곳"이 주 표지) |
| 37 | transport #7 | `transport/sign/sign:ticket-office` | 매표소 | 간판(sign) | A 실제 간판 | 시설 명칭 표지 | `assets/photos/sign-ticket-office.jpg` (실사) | X — 실사. 버스터미널 대합실 원경, "매표소" 판독 불가 | 표, 요금 | 표 한 장 주세요. | **이미지 교체** — 유지, 사진 교체(“매표소” 글자 판독 불가) |
| 38 | transport #8 | `transport/sign/sign:card-top-up` | 교통카드 충전 | 간판(sign) | B 안내 표지 | 기계·시설 안내 | `assets/photos/sign-card-top-up.jpg` (AI) | OK — AI. 충전기 "교통카드 충전" | 교통카드, 충전, 요금 | — | 유지(안내 표지) |
| 39 | transport #9 | `transport/sign/sign:taxi-stand` | 택시 승강장 | 간판(sign) | B 안내 표지 | 승차 안내 표지 | `assets/photos/sign-taxi-stand.jpg` (AI) | OK — AI. "택시 승강장" 표지 | 목적지, 요금, 승강장 | — | 유지(안내 표지) |
| 40 | transport #10 | `transport/sign/sign:boarding` | 타는 곳 | 간판(sign) | B 안내 표지 | 승차 안내 표지 | `assets/photos/sign-boarding.jpg` (실사) | OK — 실사. 지하철 "타는 곳" 천장 표지 | 승강장, 첫차, 막차 | — | 유지(안내 표지) |
| 41 | transport #11 | `transport/expression/travel:airport` | 공항에 가고 싶어요 | 표현(expression) | D 회화·상황 | 여행자 발화 문장 | `assets/photos/expression-travel-airport.jpg` (AI) | U — AI. 캐리어 위 "공항에 가고 싶어요" 팻말 — 비현실적 배치 | — | — | **이미지 검토** — 단어/회화 단계 유지 |
| 42 | transport #12 | `transport/dialogue/dialogue:transport` | Finding an exit | 대화(dialogue) | D 회화·상황 | 상황 회화 | `assets/photos/sign-exit.jpg` (실사, 연결:sign:exit) | X — 실사. 석촌역 6번 출입구 기둥, "출구" 글자 판독 불가 | — | — | **이미지 교체** — 회화 단계 유지 |
| 43 | transport #13 | `transport/dialogue/dialogue:transport-top-up` | Topping up a transport card | 대화(dialogue) | D 회화·상황 | 상황 회화 | `assets/photos/dialogue-dialogue-transport-top-up.jpg` (AI, 연결:sign:card-top-up) | OK — AI. 회화 장면, 휴대폰/종이 한국어 문구 정확 | — | — | 회화 단계 유지 |
| 44 | transport #14 | `transport/dialogue/dialogue:transport-transfer` | Finding a transfer platform | 대화(dialogue) | D 회화·상황 | 상황 회화 | `assets/photos/sign-transfer.jpg` (실사, 연결:sign:transfer) | P — 실사. 주 표지는 "갈아타는 곳", "환승"은 개찰구 측면·배너에 작게, 2009 타임스탬프 | — | — | **이미지 검토** — 회화 단계 유지 |
| 45 | shopping #1 | `shopping/sign/sign:pharmacy` | 약국 | 간판(sign) | A 실제 간판 | 시설 간판 | `assets/photos/sign-pharmacy.jpg` (AI) | OK — AI. 녹십자 "약국" 간판 | 약, 처방전, 감기 | 근처에 약국이 있어요? | 유지 |
| 46 | shopping #2 | `shopping/sign/sign:open` | 영업중 | 간판(sign) | B 안내 표지 | 영업 상태 안내문 | `assets/photos/sign-open.jpg` (AI) | OK — AI. 유리문 "영업중" 아크릴 사인 | — | 지금 영업중이에요. | 유지(안내 표지) |
| 47 | shopping #3 | `shopping/sign/sign:store` | 편의점 | 간판(sign) | A 실제 간판 | 시설 간판 | `assets/photos/sign-store.jpg` (AI) | OK — AI. "편의점" 간판(상호 없음) | 봉투, 가격 | 편의점에 가요. / 얼마예요? | 유지 |
| 48 | shopping #4 | `shopping/sign/sign:checkout` | 계산 | 간판(sign) | C 일반 단어 | 행위 명사(계산하다). 장소 표지는 "계산대" | `assets/photos/sign-checkout.jpg` (AI) | OK — AI. 편의점 천장 "계산" 행잉 사인 | 현금, 영수증 | 계산해 주세요. | **분류 오류** — 계산대(sign:cashier) 카드의 단어 단계 + "계산해 주세요" 회화로 이동 |
| 49 | shopping #5 | `shopping/sign/sign:discount` | 할인 | 간판(sign) | B 안내 표지 | 판촉 안내문 | `assets/photos/sign-discount.jpg` (AI) | OK — AI. 쇼윈도 "할인" 포스터 | 가격, 사이즈 | 얼마예요? | 유지(안내 표지) |
| 50 | shopping #6 | `shopping/sign/sign:cashier` | 계산대 | 간판(sign) | B 안내 표지 | 매장 내 위치 안내 | `assets/photos/sign-cashier.jpg` (AI) | OK — AI. 마트 "계산대" 행잉 사인 | 계산, 영수증, 현금 | 계산해 주세요. | 유지(안내 표지) |
| 51 | shopping #7 | `shopping/sign/sign:exchange` | 교환 | 간판(sign) | C 일반 단어 | 절차 명사. 실제 안내문은 "교환·환불" 묶음 | `assets/photos/sign-exchange.jpg` (AI) | U — AI. 탁상 "교환" 팻말 — 실제는 "교환·환불" 안내가 일반적(경미) | 영수증, 사이즈 | — | **분류 오류 · 이미지 검토** — 환불과 묶어 "교환·환불" 안내문(B) 1장으로 재정의하거나 쇼핑 단어 단계로 이동 |
| 52 | shopping #8 | `shopping/sign/sign:refund` | 환불 | 간판(sign) | C 일반 단어 | 절차 명사. 실제 안내문은 "교환·환불" 묶음 | `assets/photos/sign-refund.jpg` (AI) | U — AI. 탁상 "환불" 팻말 — 실제는 "교환·환불" 안내가 일반적(경미) | 영수증, 봉투 | — | **분류 오류 · 이미지 검토** — 교환과 통합 또는 쇼핑 단어 단계로 이동 |
| 53 | shopping #9 | `shopping/sign/sign:tax-free` | 면세 | 간판(sign) | B 안내 표지 | 면세 안내 표지(면세점이면 A) | `assets/photos/sign-tax-free.jpg` (AI) | OK — AI. 공항 "면세 TAX-FREE" 매장 | 가격, 영수증 | 얼마예요? | 유지(안내 표지) |
| 54 | shopping #10 | `shopping/sign/sign:card-payment` | 카드 결제 | 간판(sign) | C 일반 단어 | 결제 방식 표현. 실제 안내문은 "카드 결제 가능/카드 전용" | `assets/photos/sign-card-payment.jpg` (AI) | OK — AI. 계산대 탁상 "카드 결제" | 카드로 결제할게요, 영수증, 계산 | 카드로 결제할게요. / 계산해 주세요. | **분류 오류** — "카드 결제 가능" 안내문(B)으로 재정의하거나 계산대 단어 단계로 이동 |
| 55 | shopping #11 | `shopping/dialogue/dialogue:shopping` | Paying in a shop | 대화(dialogue) | D 회화·상황 | 상황 회화 | `assets/photos/dialogue-dialogue-shopping.jpg` (AI, 연결:sign:card-payment) | OK — AI. 회화 장면, 휴대폰/종이 한국어 문구 정확 | — | — | 회화 단계 유지 |
| 56 | shopping #12 | `shopping/dialogue/dialogue:shopping-exchange` | Exchanging a size | 대화(dialogue) | D 회화·상황 | 상황 회화 | `assets/photos/dialogue-dialogue-shopping-exchange.jpg` (AI, 연결:sign:exchange) | OK — AI. 회화 장면, 휴대폰/종이 한국어 문구 정확 | — | — | 회화 단계 유지 |
| 57 | shopping #13 | `shopping/dialogue/dialogue:shopping-pharmacy` | At a pharmacy | 대화(dialogue) | D 회화·상황 | 상황 회화 | `assets/photos/dialogue-dialogue-shopping-pharmacy.jpg` (AI, 연결:sign:pharmacy) | OK — AI. 회화 장면, 휴대폰/종이 한국어 문구 정확 | — | — | 회화 단계 유지 |
| 58 | stay #1 | `stay/sign/sign:hotel` | 호텔 | 간판(sign) | A 실제 간판 | 시설 간판 | `assets/photos/sign-hotel.jpg` (AI) | OK — AI. "호텔" 간판(상호 없음) | 예약, 방 | 예약했어요. / 빈방이 있어요? | 유지 |
| 59 | stay #2 | `stay/sign/sign:front-desk` | 프런트 | 간판(sign) | B 안내 표지 | 시설 내 위치 안내 | `assets/photos/sign-front-desk.jpg` (AI) | OK — AI. 데스크 명패 "프런트" | 예약, 열쇠 | 예약했어요. / 열쇠를 잃어버렸어요. | 유지(안내 표지) |
| 60 | stay #3 | `stay/sign/sign:check-in` | 체크인 | 간판(sign) | C 일반 단어 | 절차 명사. 실제 표지는 "체크인 카운터/Check-in" | `assets/photos/sign-check-in.jpg` (실사) | X — 실사. 호텔 로비, "체크인" 글자 없음, 인물 얼굴 블러 | 예약, 프런트 | 예약했어요. | **분류 오류 · 이미지 교체** — 프런트 카드의 단어 단계 + 숙소 회화로 이동 |
| 61 | stay #4 | `stay/sign/sign:check-out` | 체크아웃 | 간판(sign) | C 일반 단어 | 절차 명사 | `assets/photos/sign-check-out.jpg` (AI) | U — AI. 탁상 "체크아웃" + 침대→ 아이콘 — 아이콘 의미 혼동 | 짐, 열쇠 | 짐을 맡길 수 있을까요? / 열쇠를 잃어버렸어요. | **분류 오류 · 이미지 검토** — 프런트 카드의 단어 단계 + 숙소 회화로 이동 |
| 62 | stay #5 | `stay/sign/sign:guest-room` | 객실 | 간판(sign) | C 일반 단어 | 일반 명사. 실제 표지는 호수 또는 "객실 301~320 →" 방향 표지 | `assets/photos/sign-guest-room.jpg` (AI) | U — AI. 객실 문 옆 "객실" 명판 — 실제 객실은 호수로 표시 | 방, 층, 난방 | 빈방이 있어요? | **분류 오류 · 이미지 검토** — 호텔·엘리베이터 단어로 이동하거나 방향 안내 표지(B)로 재정의 |
| 63 | stay #6 | `stay/sign/sign:breakfast` | 조식 | 간판(sign) | C 일반 단어 | 일반 명사. 실제 표지는 "조식 2F/조식당" | `assets/photos/sign-breakfast.jpg` (실사) | X — 실사. 아침 식사 접시(영문 신문), 간판·문구 없음 | 층 | — | **분류 오류 · 이미지 교체** — "조식 ○층" 안내 표지(B)로 재정의(새 이미지) 또는 호텔 단어로 이동 |
| 64 | stay #7 | `stay/sign/sign:elevator` | 엘리베이터 | 간판(sign) | B 안내 표지 | 시설 안내 표지 | `assets/photos/sign-elevator.jpg` (실사) | P — 실사. 지하철 통로 표지 속 "엘리베이터" 작음, 썸네일 식별 어려움 | 층 | — | **이미지 검토** — 유지(안내 표지) |
| 65 | stay #8 | `stay/sign/sign:emergency-stairs` | 비상계단 | 간판(sign) | B 안내 표지 | 안전 표지 | `assets/photos/sign-emergency-stairs.jpg` (AI) | OK — AI. 방화문 "비상계단" | 층 | — | 유지(안내 표지) |
| 66 | stay #9 | `stay/sign/sign:wifi` | 와이파이 | 간판(sign) | C 일반 단어 | 설비 이름. 실제 안내문은 "무료 와이파이" + 비밀번호 | `assets/photos/sign-wifi.jpg` (AI) | OK — AI. 로비 탁상 "와이파이" | 비밀번호, 프런트 | — | **분류 오류** — "무료 와이파이" 안내문(B)으로 재정의하거나 프런트 단어로 이동 |
| 67 | stay #10 | `stay/sign/sign:non-smoking-room` | 금연 객실 | 간판(sign) | B 안내 표지 | 객실 안내 표지 | `assets/photos/sign-non-smoking-room.jpg` (AI) | OK — AI. 객실 문 "금연 객실" | 방, 에어컨, 수건 | 빈방이 있어요? | 유지(안내 표지), 연결 단어 교체 |
| 68 | stay #11 | `stay/dialogue/dialogue:stay` | Checking in | 대화(dialogue) | D 회화·상황 | 상황 회화 | `assets/photos/sign-check-in.jpg` (실사, 연결:sign:check-in) | X — 실사. 호텔 로비, "체크인" 글자 없음, 인물 얼굴 블러 | — | — | **이미지 교체** — 회화 단계 유지 |
| 69 | stay #12 | `stay/dialogue/dialogue:stay-check-in` | Checking in at the front desk | 대화(dialogue) | D 회화·상황 | 상황 회화 | `assets/photos/dialogue-dialogue-stay-check-in.jpg` (AI, 연결:sign:front-desk) | OK — AI. 회화 장면, 휴대폰/종이 한국어 문구 정확 | — | — | 회화 단계 유지 |
| 70 | stay #13 | `stay/dialogue/dialogue:stay-wifi-towels` | Asking for room essentials | 대화(dialogue) | D 회화·상황 | 상황 회화 | `assets/photos/dialogue-dialogue-stay-wifi-towels.jpg` (AI, 연결:sign:wifi) | OK — AI. 회화 장면, 휴대폰/종이 한국어 문구 정확 | — | — | 회화 단계 유지 |
| 71 | directions #1 | `directions/sign/sign:pharmacy` | 약국 | 간판(sign) | A 실제 간판 | 시설 간판 | `assets/photos/sign-pharmacy.jpg` (AI) | OK — AI. 녹십자 "약국" 간판 | — | 근처에 약국이 있어요? | 유지 |
| 72 | directions #2 | `directions/sign/sign:store` | 편의점 | 간판(sign) | A 실제 간판 | 시설 간판 | `assets/photos/sign-store.jpg` (AI) | OK — AI. "편의점" 간판(상호 없음) | — | 편의점에 가요. | 유지 |
| 73 | directions #3 | `directions/sign/sign:exit` | 출구 | 간판(sign) | B 안내 표지 | 방향·출입 안내 표지 | `assets/photos/sign-exit.jpg` (실사) | X — 실사. 석촌역 6번 출입구 기둥, "출구" 글자 판독 불가 | 근처 | 출구가 어디예요? | **이미지 교체** — 유지(안내 표지), 사진 교체 |
| 74 | directions #4 | `directions/sign/sign:parking` | 주차 | 간판(sign) | B 안내 표지 | 시설 안내 표지(주차장) | `assets/photos/sign-parking.jpg` (실사) | OK — 실사. "P 고객주차장 ←" | — | 여기에 주차해도 돼요? | 유지(안내 표지) |
| 75 | directions #5 | `directions/sign/sign:entrance` | 입구 | 간판(sign) | B 안내 표지 | 출입 안내 표지 | `assets/photos/sign-entrance.jpg` (AI) | OK — AI. "입구 →" 표지 | 근처, 똑바로 | 입구가 어디예요? | 유지(안내 표지) |
| 76 | directions #6 | `directions/sign/sign:information` | 안내 | 간판(sign) | B 안내 표지 | 안내 데스크 표지 | `assets/photos/sign-information.jpg` (AI) | OK — AI. "ⓘ 안내" 데스크 | 지도, 거리, 근처 | 지도 좀 볼 수 있을까요? | 유지(안내 표지) |
| 77 | directions #7 | `directions/sign/sign:crosswalk` | 횡단보도 | 간판(sign) | B 안내 표지 | 교통 표지 | `assets/photos/sign-crosswalk.jpg` (AI) | OK — AI. 횡단보도 교통표지 + "횡단보도" 보조판 | 왼쪽, 오른쪽 | — | 유지(안내 표지) |
| 78 | directions #8 | `directions/sign/sign:underpass` | 지하도 | 간판(sign) | B 안내 표지 | 보행 안내 표지 | `assets/photos/sign-underpass.jpg` (AI) | OK — AI. "지하도 ↓" 표지 | 똑바로, 거리, 출구 | 출구가 어디예요? | 유지(안내 표지) |
| 79 | directions #9 | `directions/sign/sign:this-way` | 이쪽 | 간판(sign) | B 안내 표지 | 방향 안내(대상 없는 단독 "이쪽"은 드묾) | `assets/photos/sign-this-way.jpg` (AI) | U — AI. 대상 없는 단독 "이쪽 →" 표지(경미) | 왼쪽, 오른쪽, 사거리 | — | **이미지 검토** — 유지 가능, "나가는 곳 →"처럼 대상이 있는 표지로 보완 |
| 80 | directions #10 | `directions/sign/sign:construction` | 공사 중 | 간판(sign) | B 안내 표지 | 공사 안내 표지 | `assets/photos/sign-construction.jpg` (AI) | OK — AI. 보도 "공사 중" 입간판 | 똑바로 | — | 유지(안내 표지) |
| 81 | directions #11 | `directions/expression/subway` | 지하철 | 표현(expression) | C 일반 단어 | 일반 단어(지하철 간판 사진 차용) | `assets/photos/sign-subway.jpg` (실사, 연결:sign:subway) | P — 실사. 눈 오는 지하철 입구, "지하철입구" 세로 글자 작음 | — | 지하철역이 어디예요? | **이미지 검토** — 단어/회화 단계 유지 |
| 82 | directions #12 | `directions/expression/museum` | 박물관 | 표현(expression) | C 일반 단어 | 일반 단어 | `assets/photos/expression-museum.jpg` (AI, 연결:sign:museum) | OK — AI. "박물관" 건물 간판 | — | 박물관에 가고 싶어요. | 단어/회화 단계 유지 |
| 83 | directions #13 | `directions/expression/restroom` | 화장실 | 표현(expression) | C 일반 단어 | 일반 단어 | `assets/photos/expression-restroom.jpg` (AI, 연결:sign:restroom) | OK — AI. "화장실" 픽토그램 표지 | — | 화장실이 어디예요? | 단어/회화 단계 유지 |
| 84 | directions #14 | `directions/dialogue/dialogue:directions` | Asking for directions | 대화(dialogue) | D 회화·상황 | 상황 회화 | `assets/photos/dialogue-dialogue-directions.jpg` (AI, 연결:sign:entrance) | OK — AI. 회화 장면, 휴대폰/종이 한국어 문구 정확 | — | — | 회화 단계 유지 |
| 85 | directions #15 | `directions/dialogue/dialogue:directions-crosswalk` | Finding the crosswalk | 대화(dialogue) | D 회화·상황 | 상황 회화 | `assets/photos/dialogue-dialogue-directions-crosswalk.jpg` (AI, 연결:sign:crosswalk) | OK — AI. 회화 장면, 휴대폰/종이 한국어 문구 정확 | — | — | 회화 단계 유지 |
| 86 | directions #16 | `directions/dialogue/dialogue:directions-construction` | Walking around construction | 대화(dialogue) | D 회화·상황 | 상황 회화 | `assets/photos/dialogue-dialogue-directions-construction.jpg` (AI, 연결:sign:construction) | OK — AI. 회화 장면, 휴대폰/종이 한국어 문구 정확 | — | — | 회화 단계 유지 |
| 87 | sightseeing #1 | `sightseeing/sign/sign:ticket-office` | 매표소 | 간판(sign) | A 실제 간판 | 시설 명칭 표지 | `assets/photos/sign-ticket-office.jpg` (실사) | X — 실사. 버스터미널 대합실 원경, "매표소" 판독 불가 | 입장료 | — | **이미지 교체** — 유지, 사진 교체(“매표소” 글자 판독 불가) |
| 88 | sightseeing #2 | `sightseeing/sign/sign:tourist-information` | 관광 안내소 | 간판(sign) | A 실제 간판 | 시설 간판 | `assets/photos/sign-tourist-information.jpg` (AI) | OK — AI. 한옥형 "관광 안내소" | 안내소, 지도, 안내원 | 지도 좀 볼 수 있을까요? | 유지 |
| 89 | sightseeing #3 | `sightseeing/sign/sign:museum` | 박물관 | 간판(sign) | A 실제 간판 | 시설 간판 | `assets/photos/sign-museum.jpg` (AI) | OK — AI. 석재 "박물관" 표지석 | 전시, 운영 시간 | 박물관에 가고 싶어요. | 유지 |
| 90 | sightseeing #4 | `sightseeing/sign/sign:admission-ticket` | 입장권 | 간판(sign) | C 일반 단어 | 물건(표) 이름. 장소 표지는 "매표소" | `assets/photos/sign-admission-ticket.jpg` (AI) | OK — AI. 고궁 창구 위 "입장권" 현판 | 입장료, 매표소, 입구 | 입구가 어디예요? | **분류 오류** — 매표소 카드의 단어 단계로 이동 |
| 91 | sightseeing #5 | `sightseeing/sign/sign:opening-hours` | 운영 시간 | 간판(sign) | B 안내 표지 | 운영 안내문 | `assets/photos/sign-opening-hours.jpg` (AI) | OK — AI. 출입문 "운영 시간 09:00–21:00" | 휴관일 | — | 유지(안내 표지) |
| 92 | sightseeing #6 | `sightseeing/sign/sign:closed` | 휴관 | 간판(sign) | B 안내 표지 | 운영 안내문 | `assets/photos/sign-closed.jpg` (AI) | OK — AI. 출입문 "휴관" 종이 안내 | 휴관일, 운영 시간, 박물관 | 박물관에 가고 싶어요. | 유지(안내 표지) |
| 93 | sightseeing #7 | `sightseeing/sign/sign:photos-allowed` | 사진 촬영 가능 | 간판(sign) | B 안내 표지 | 행동 안내 표지 | `assets/photos/sign-photos-allowed.jpg` (AI) | OK — AI. 전시장 "사진 촬영 가능" 스탠드 | 사진, 사진 촬영, 플래시 | 사진을 찍어도 돼요? | 유지(안내 표지) |
| 94 | sightseeing #8 | `sightseeing/sign/sign:no-photos` | 촬영 금지 | 간판(sign) | B 안내 표지 | 금지 표지 | `assets/photos/sign-no-photos.jpg` (AI) | OK — AI. 전시실 입구 "촬영 금지" | 사진, 플래시, 전시 | 사진을 찍어도 돼요? | 유지(안내 표지) |
| 95 | sightseeing #9 | `sightseeing/sign/sign:exhibition` | 전시실 | 간판(sign) | B 안내 표지 | 시설 내 공간 명칭 표지 | `assets/photos/sign-exhibition.jpg` (AI) | OK — AI. 출입구 위 "전시실" 명판 | 전시, 안내원, 입장료 | — | 유지(안내 표지) |
| 96 | sightseeing #10 | `sightseeing/sign/sign:park` | 공원 | 간판(sign) | A 실제 간판 | 장소 표지(실제는 "○○공원") | `assets/photos/sign-park.jpg` (AI) | U — AI. 이름 없는 "공원" 표지석 — 실제는 "○○공원"(경미) | 벤치, 전망대 | — | **이미지 검토** — 유지 |
| 97 | sightseeing #11 | `sightseeing/dialogue/dialogue:photo` | Asking to take a photo | 대화(dialogue) | D 회화·상황 | 상황 회화 | `assets/photos/dialogue-dialogue-photo.jpg` (AI, 연결:sign:photos-allowed) | OK — AI. 회화 장면, 휴대폰/종이 한국어 문구 정확 | — | — | 회화 단계 유지 |
| 98 | sightseeing #12 | `sightseeing/dialogue/dialogue:sightseeing-tickets` | Buying museum tickets | 대화(dialogue) | D 회화·상황 | 상황 회화 | `assets/photos/dialogue-dialogue-sightseeing-tickets.jpg` (AI, 연결:sign:admission-ticket) | OK — AI. 회화 장면, 휴대폰/종이 한국어 문구 정확 | — | — | 회화 단계 유지 |
| 99 | sightseeing #13 | `sightseeing/dialogue/dialogue:sightseeing-photos` | Asking about photography | 대화(dialogue) | D 회화·상황 | 상황 회화 | `assets/photos/dialogue-dialogue-sightseeing-photos.jpg` (AI, 연결:sign:exhibition) | OK — AI. 회화 장면, 휴대폰/종이 한국어 문구 정확 | — | — | 회화 단계 유지 |
| 100 | everyday #1 | `everyday/sign/sign:information` | 안내 | 간판(sign) | B 안내 표지 | 안내 데스크 표지 | `assets/photos/sign-information.jpg` (AI) | OK — AI. "ⓘ 안내" 데스크 | — | — | 유지(안내 표지) |
| 101 | everyday #2 | `everyday/sign/sign:restroom` | 화장실 | 간판(sign) | B 안내 표지 | 시설 안내 표지 | `assets/photos/sign-restroom.jpg` (AI) | OK — AI. 공원 화장실 "화장실" 표지 | 남자, 여자 | 화장실이 어디예요? | 유지(안내 표지) |
| 102 | everyday #3 | `everyday/sign/sign:men` | 남자 | 간판(sign) | B 안내 표지 | 시설 안내 표지 | `assets/photos/sign-men.jpg` (AI) | OK — AI. "남자" 세로 표지 | 화장실 | 화장실이 어디예요? | 유지(안내 표지) |
| 103 | everyday #4 | `everyday/sign/sign:women` | 여자 | 간판(sign) | B 안내 표지 | 시설 안내 표지 | `assets/photos/sign-women.jpg` (AI) | OK — AI. "여자" 표지 | 화장실 | 화장실이 어디예요? | 유지(안내 표지) |
| 104 | everyday #5 | `everyday/sign/sign:occupied` | 사용 중 | 간판(sign) | B 안내 표지 | 상태 표시 | `assets/photos/sign-occupied.jpg` (AI) | P — AI. 화장실 잠금 표시 "사용 중" — 썸네일에서 글자 작음 | 화장실, 죄송합니다 | 화장실이 어디예요? / 죄송합니다. | **이미지 검토** — 유지(안내 표지) |
| 105 | everyday #6 | `everyday/sign/sign:lost-property` | 분실물 센터 | 간판(sign) | A 실제 간판 | 시설 간판 | `assets/photos/sign-lost-property.jpg` (AI) | OK — AI. "분실물 센터" 창구 | 분실물, 전화, 물건 | — | 유지 |
| 106 | everyday #7 | `everyday/sign/sign:police-station` | 경찰서 | 간판(sign) | A 실제 간판 | 시설 간판 | `assets/photos/sign-police-station.jpg` (AI) | OK — AI. "경찰서" 간판 | 경찰, 주소, 도와주세요 | 도와주세요. | 유지 |
| 107 | everyday #8 | `everyday/sign/sign:hospital` | 병원 | 간판(sign) | A 실제 간판 | 시설 간판 | `assets/photos/sign-hospital.jpg` (AI) | OK — AI. "+ 병원" 간판(병원명 없음) | 전화, 도와주세요 | 도와주세요. | 유지 |
| 108 | everyday #9 | `everyday/sign/sign:emergency-exit` | 비상구 | 간판(sign) | B 안내 표지 | 안전 표지 | `assets/photos/sign-emergency-exit.jpg` (AI) | OK — AI. 문 "비상구" 녹색 표지 | 도와주세요 | 도와주세요. | 유지(안내 표지) |
| 109 | everyday #10 | `everyday/sign/sign:no-smoking` | 금연 | 간판(sign) | B 안내 표지 | 금지 표지 | `assets/photos/sign-no-smoking.jpg` (AI) | OK — AI. 기둥 "금연" 표지 | — | — | 유지(안내 표지), 연결 단어 전면 교체 |
| 110 | everyday #11 | `everyday/expression/hello` | 안녕하세요 | 표현(expression) | D 회화·상황 | 인사 표현 | `assets/photos/expression-hello.jpg` (AI) | U — AI. 접수대 탁상 "안녕하세요" 팻말 — 인사말을 표지로 표현 | — | — | **이미지 검토** — 단어/회화 단계 유지 |
| 111 | everyday #12 | `everyday/expression/travel:slowly` | 천천히 말해 주세요 | 표현(expression) | D 회화·상황 | 요청 표현 | `assets/photos/expression-travel-slowly.jpg` (AI) | OK — AI. 휴대폰 "천천히 말해 주세요" | — | — | 단어/회화 단계 유지 |
| 112 | everyday #13 | `everyday/expression/vocab:english` | 영어 | 표현(expression) | C 일반 단어 | 일반 단어 | `assets/photos/expression-vocab-english.jpg` (AI) | U — AI. 안내 데스크 "영어" 팻말 — 의미(영어 안내 창구?) 모호 | — | — | **이미지 검토** — 단어/회화 단계 유지 |
| 113 | everyday #14 | `everyday/dialogue/dialogue:greeting` | A simple greeting | 대화(dialogue) | D 회화·상황 | 상황 회화 | `assets/photos/dialogue-dialogue-greeting.jpg` (AI) | OK — AI. 회화 장면, 휴대폰/종이 한국어 문구 정확 | — | — | 회화 단계 유지 |
| 114 | everyday #15 | `everyday/dialogue/dialogue:everyday-lost-phone` | A lost phone | 대화(dialogue) | D 회화·상황 | 상황 회화 | `assets/photos/dialogue-dialogue-everyday-lost-phone.jpg` (AI, 연결:sign:lost-property) | OK — AI. 회화 장면, 휴대폰/종이 한국어 문구 정확 | — | — | 회화 단계 유지 |
| 115 | everyday #16 | `everyday/dialogue/dialogue:everyday-restroom` | Finding an available restroom | 대화(dialogue) | D 회화·상황 | 상황 회화 | `assets/photos/dialogue-dialogue-everyday-restroom.jpg` (AI, 연결:sign:occupied) | OK — AI. 회화 장면, 휴대폰/종이 한국어 문구 정확 | — | — | 회화 단계 유지 |

---

## 6. 이미지 98장 전수 시각 검수

| # | 이미지 파일 | 출처 | 판정 | 이미지 내용·문제 | 연결 카드 |
|---|---|---|---|---|---|
| 1 | `assets/photos/dialogue-dialogue-cafe-iced-latte.jpg` | AI | OK | AI. 회화 장면, 휴대폰/종이 한국어 문구 정확 | `cafe/dialogue/dialogue:cafe-iced-latte` |
| 2 | `assets/photos/dialogue-dialogue-cafe-milk.jpg` | AI | U | AI. 매장 테이블·머그잔 장면 — 대화는 "포장해 주세요"로 끝나 상황 충돌 | `cafe/dialogue/dialogue:cafe-milk` |
| 3 | `assets/photos/dialogue-dialogue-directions-construction.jpg` | AI | OK | AI. 회화 장면, 휴대폰/종이 한국어 문구 정확 | `directions/dialogue/dialogue:directions-construction` |
| 4 | `assets/photos/dialogue-dialogue-directions-crosswalk.jpg` | AI | OK | AI. 회화 장면, 휴대폰/종이 한국어 문구 정확 | `directions/dialogue/dialogue:directions-crosswalk` |
| 5 | `assets/photos/dialogue-dialogue-directions.jpg` | AI | OK | AI. 회화 장면, 휴대폰/종이 한국어 문구 정확 | `directions/dialogue/dialogue:directions` |
| 6 | `assets/photos/dialogue-dialogue-everyday-lost-phone.jpg` | AI | OK | AI. 회화 장면, 휴대폰/종이 한국어 문구 정확 | `everyday/dialogue/dialogue:everyday-lost-phone` |
| 7 | `assets/photos/dialogue-dialogue-everyday-restroom.jpg` | AI | OK | AI. 회화 장면, 휴대폰/종이 한국어 문구 정확 | `everyday/dialogue/dialogue:everyday-restroom` |
| 8 | `assets/photos/dialogue-dialogue-greeting.jpg` | AI | OK | AI. 회화 장면, 휴대폰/종이 한국어 문구 정확 | `everyday/dialogue/dialogue:greeting` |
| 9 | `assets/photos/dialogue-dialogue-photo.jpg` | AI | OK | AI. 회화 장면, 휴대폰/종이 한국어 문구 정확 | `sightseeing/dialogue/dialogue:photo` |
| 10 | `assets/photos/dialogue-dialogue-restaurant-allergy.jpg` | AI | OK | AI. 회화 장면, 휴대폰/종이 한국어 문구 정확 | `restaurant/dialogue/dialogue:restaurant-allergy` |
| 11 | `assets/photos/dialogue-dialogue-restaurant-dine-in.jpg` | AI | OK | AI. 회화 장면, 휴대폰/종이 한국어 문구 정확 | `restaurant/dialogue/dialogue:restaurant-dine-in` |
| 12 | `assets/photos/dialogue-dialogue-shopping-exchange.jpg` | AI | OK | AI. 회화 장면, 휴대폰/종이 한국어 문구 정확 | `shopping/dialogue/dialogue:shopping-exchange` |
| 13 | `assets/photos/dialogue-dialogue-shopping-pharmacy.jpg` | AI | OK | AI. 회화 장면, 휴대폰/종이 한국어 문구 정확 | `shopping/dialogue/dialogue:shopping-pharmacy` |
| 14 | `assets/photos/dialogue-dialogue-shopping.jpg` | AI | OK | AI. 회화 장면, 휴대폰/종이 한국어 문구 정확 | `shopping/dialogue/dialogue:shopping` |
| 15 | `assets/photos/dialogue-dialogue-sightseeing-photos.jpg` | AI | OK | AI. 회화 장면, 휴대폰/종이 한국어 문구 정확 | `sightseeing/dialogue/dialogue:sightseeing-photos` |
| 16 | `assets/photos/dialogue-dialogue-sightseeing-tickets.jpg` | AI | OK | AI. 회화 장면, 휴대폰/종이 한국어 문구 정확 | `sightseeing/dialogue/dialogue:sightseeing-tickets` |
| 17 | `assets/photos/dialogue-dialogue-stay-check-in.jpg` | AI | OK | AI. 회화 장면, 휴대폰/종이 한국어 문구 정확 | `stay/dialogue/dialogue:stay-check-in` |
| 18 | `assets/photos/dialogue-dialogue-stay-wifi-towels.jpg` | AI | OK | AI. 회화 장면, 휴대폰/종이 한국어 문구 정확 | `stay/dialogue/dialogue:stay-wifi-towels` |
| 19 | `assets/photos/dialogue-dialogue-takeaway.jpg` | AI | U | AI. 직원 대사 "드시고 가세요?"가 카운터 팻말로 인쇄됨 | `restaurant/dialogue/dialogue:takeaway` |
| 20 | `assets/photos/dialogue-dialogue-transport-top-up.jpg` | AI | OK | AI. 회화 장면, 휴대폰/종이 한국어 문구 정확 | `transport/dialogue/dialogue:transport-top-up` |
| 21 | `assets/photos/expression-hello.jpg` | AI | U | AI. 접수대 탁상 "안녕하세요" 팻말 — 인사말을 표지로 표현 | `everyday/expression/hello` |
| 22 | `assets/photos/expression-museum.jpg` | AI | OK | AI. "박물관" 건물 간판 | `directions/expression/museum` |
| 23 | `assets/photos/expression-restroom.jpg` | AI | OK | AI. "화장실" 픽토그램 표지 | `directions/expression/restroom` |
| 24 | `assets/photos/expression-travel-airport.jpg` | AI | U | AI. 캐리어 위 "공항에 가고 싶어요" 팻말 — 비현실적 배치 | `transport/expression/travel:airport` |
| 25 | `assets/photos/expression-travel-slowly.jpg` | AI | OK | AI. 휴대폰 "천천히 말해 주세요" | `everyday/expression/travel:slowly` |
| 26 | `assets/photos/expression-vocab-english.jpg` | AI | U | AI. 안내 데스크 "영어" 팻말 — 의미(영어 안내 창구?) 모호 | `everyday/expression/vocab:english` |
| 27 | `assets/photos/expression-vocab-hot.jpg` | AI | U | AI. 휴대폰 화면에 사전형 "뜨겁다" — 실제 발화·표지 아님 | `cafe/expression/vocab:hot` |
| 28 | `assets/photos/expression-vocab-ice.jpg` | AI | OK | AI. 얼음통 "얼음" 라벨(셀프바) | `cafe/expression/vocab:ice` |
| 29 | `assets/photos/expression-vocab-side-dish.jpg` | AI | U | AI. 반찬 옆 "반찬" 탁상 팻말 — 현실에 없는 표지 | `restaurant/expression/vocab:side-dish` |
| 30 | `assets/photos/expression-water.jpg` | AI | OK | AI. 물통 "물" 라벨(셀프바) | `cafe/expression/water` |
| 31 | `assets/photos/sign-admission-ticket.jpg` | AI | OK | AI. 고궁 창구 위 "입장권" 현판 | `sightseeing/sign/sign:admission-ticket` |
| 32 | `assets/photos/sign-boarding.jpg` | 실사 | OK | 실사. 지하철 "타는 곳" 천장 표지 | `transport/sign/sign:boarding` |
| 33 | `assets/photos/sign-breakfast.jpg` | 실사 | X | 실사. 아침 식사 접시(영문 신문), 간판·문구 없음 | `stay/sign/sign:breakfast` |
| 34 | `assets/photos/sign-bus-stop.jpg` | 실사 | X | 실사. 정류장 이름판(서빙고역교차로)만, "버스 정류장" 글자 없음 | `transport/sign/sign:bus-stop` |
| 35 | `assets/photos/sign-cafe.jpg` | 실사 | X | 실사. "Coffee shop 프린세스" 돌출 간판, "카페" 글자 없음 | `cafe/sign/sign:cafe` |
| 36 | `assets/photos/sign-card-payment.jpg` | AI | OK | AI. 계산대 탁상 "카드 결제" | `shopping/sign/sign:card-payment` |
| 37 | `assets/photos/sign-card-top-up.jpg` | AI | OK | AI. 충전기 "교통카드 충전" | `transport/sign/sign:card-top-up` |
| 38 | `assets/photos/sign-cashier.jpg` | AI | OK | AI. 마트 "계산대" 행잉 사인 | `shopping/sign/sign:cashier` |
| 39 | `assets/photos/sign-check-in.jpg` | 실사 | X | 실사. 호텔 로비, "체크인" 글자 없음, 인물 얼굴 블러 | `stay/sign/sign:check-in`, `stay/dialogue/dialogue:stay` |
| 40 | `assets/photos/sign-check-out.jpg` | AI | U | AI. 탁상 "체크아웃" + 침대→ 아이콘 — 아이콘 의미 혼동 | `stay/sign/sign:check-out` |
| 41 | `assets/photos/sign-checkout.jpg` | AI | OK | AI. 편의점 천장 "계산" 행잉 사인 | `restaurant/sign/sign:checkout`, `cafe/sign/sign:checkout`, `shopping/sign/sign:checkout` |
| 42 | `assets/photos/sign-closed.jpg` | AI | OK | AI. 출입문 "휴관" 종이 안내 | `sightseeing/sign/sign:closed` |
| 43 | `assets/photos/sign-coffee.jpg` | 실사 | P | 실사. 커피 트럭 "카톡커피 TAKI OUT COFFEE" — "커피"는 상호의 일부 | `cafe/sign/sign:coffee`, `cafe/dialogue/dialogue:coffee` |
| 44 | `assets/photos/sign-construction.jpg` | AI | OK | AI. 보도 "공사 중" 입간판 | `directions/sign/sign:construction` |
| 45 | `assets/photos/sign-crosswalk.jpg` | AI | OK | AI. 횡단보도 교통표지 + "횡단보도" 보조판 | `directions/sign/sign:crosswalk` |
| 46 | `assets/photos/sign-decaf.jpg` | AI | OK | AI. 탁상 메뉴 POP "디카페인" | `cafe/sign/sign:decaf` |
| 47 | `assets/photos/sign-dine-in.jpg` | AI | U | AI. 벽에 단독 "매장 식사" 간판 — 실제로는 거의 볼 수 없는 형태 | `restaurant/sign/sign:dine-in` |
| 48 | `assets/photos/sign-discount.jpg` | AI | OK | AI. 쇼윈도 "할인" 포스터 | `shopping/sign/sign:discount` |
| 49 | `assets/photos/sign-elevator.jpg` | 실사 | P | 실사. 지하철 통로 표지 속 "엘리베이터" 작음, 썸네일 식별 어려움 | `stay/sign/sign:elevator` |
| 50 | `assets/photos/sign-emergency-exit.jpg` | AI | OK | AI. 문 "비상구" 녹색 표지 | `everyday/sign/sign:emergency-exit` |
| 51 | `assets/photos/sign-emergency-stairs.jpg` | AI | OK | AI. 방화문 "비상계단" | `stay/sign/sign:emergency-stairs` |
| 52 | `assets/photos/sign-entrance.jpg` | AI | OK | AI. "입구 →" 표지 | `directions/sign/sign:entrance` |
| 53 | `assets/photos/sign-exchange.jpg` | AI | U | AI. 탁상 "교환" 팻말 — 실제는 "교환·환불" 안내가 일반적(경미) | `shopping/sign/sign:exchange` |
| 54 | `assets/photos/sign-exhibition.jpg` | AI | OK | AI. 출입구 위 "전시실" 명판 | `sightseeing/sign/sign:exhibition` |
| 55 | `assets/photos/sign-exit.jpg` | 실사 | X | 실사. 석촌역 6번 출입구 기둥, "출구" 글자 판독 불가 | `transport/sign/sign:exit`, `transport/dialogue/dialogue:transport`, `directions/sign/sign:exit` |
| 56 | `assets/photos/sign-front-desk.jpg` | AI | OK | AI. 데스크 명패 "프런트" | `stay/sign/sign:front-desk` |
| 57 | `assets/photos/sign-gimbap.jpg` | 실사 | X | 실사. 김밥 접시 음식 사진, 간판·문구 없음 | `restaurant/sign/sign:gimbap` |
| 58 | `assets/photos/sign-guest-room.jpg` | AI | U | AI. 객실 문 옆 "객실" 명판 — 실제 객실은 호수로 표시 | `stay/sign/sign:guest-room` |
| 59 | `assets/photos/sign-hospital.jpg` | AI | OK | AI. "+ 병원" 간판(병원명 없음) | `everyday/sign/sign:hospital` |
| 60 | `assets/photos/sign-hotel.jpg` | AI | OK | AI. "호텔" 간판(상호 없음) | `stay/sign/sign:hotel` |
| 61 | `assets/photos/sign-information.jpg` | AI | OK | AI. "ⓘ 안내" 데스크 | `directions/sign/sign:information`, `everyday/sign/sign:information` |
| 62 | `assets/photos/sign-lost-property.jpg` | AI | OK | AI. "분실물 센터" 창구 | `everyday/sign/sign:lost-property` |
| 63 | `assets/photos/sign-men.jpg` | AI | OK | AI. "남자" 세로 표지 | `everyday/sign/sign:men` |
| 64 | `assets/photos/sign-menu.jpg` | 실사 | X | 실사. 영문 메뉴판(COFFEE/HAND DRIP/PASTA), 한글 "메뉴" 없음 | `restaurant/sign/sign:menu`, `cafe/sign/sign:menu` |
| 65 | `assets/photos/sign-museum.jpg` | AI | OK | AI. 석재 "박물관" 표지석 | `sightseeing/sign/sign:museum` |
| 66 | `assets/photos/sign-no-photos.jpg` | AI | OK | AI. 전시실 입구 "촬영 금지" | `sightseeing/sign/sign:no-photos` |
| 67 | `assets/photos/sign-no-smoking.jpg` | AI | OK | AI. 기둥 "금연" 표지 | `everyday/sign/sign:no-smoking` |
| 68 | `assets/photos/sign-non-smoking-room.jpg` | AI | OK | AI. 객실 문 "금연 객실" | `stay/sign/sign:non-smoking-room` |
| 69 | `assets/photos/sign-occupied.jpg` | AI | P | AI. 화장실 잠금 표시 "사용 중" — 썸네일에서 글자 작음 | `everyday/sign/sign:occupied` |
| 70 | `assets/photos/sign-open.jpg` | AI | OK | AI. 유리문 "영업중" 아크릴 사인 | `restaurant/sign/sign:open`, `cafe/sign/sign:open`, `shopping/sign/sign:open` |
| 71 | `assets/photos/sign-opening-hours.jpg` | AI | OK | AI. 출입문 "운영 시간 09:00–21:00" | `sightseeing/sign/sign:opening-hours` |
| 72 | `assets/photos/sign-order-counter.jpg` | AI | OK | AI. 행잉 "주문하는 곳" | `cafe/sign/sign:order-counter` |
| 73 | `assets/photos/sign-order.jpg` | AI | OK | AI. 키오스크 위 "주문" 사인 | `restaurant/sign/sign:order` |
| 74 | `assets/photos/sign-park.jpg` | AI | U | AI. 이름 없는 "공원" 표지석 — 실제는 "○○공원"(경미) | `sightseeing/sign/sign:park` |
| 75 | `assets/photos/sign-parking.jpg` | 실사 | OK | 실사. "P 고객주차장 ←" | `transport/sign/sign:parking`, `directions/sign/sign:parking` |
| 76 | `assets/photos/sign-pharmacy.jpg` | AI | OK | AI. 녹십자 "약국" 간판 | `shopping/sign/sign:pharmacy`, `directions/sign/sign:pharmacy` |
| 77 | `assets/photos/sign-photos-allowed.jpg` | AI | OK | AI. 전시장 "사진 촬영 가능" 스탠드 | `sightseeing/sign/sign:photos-allowed` |
| 78 | `assets/photos/sign-pickup.jpg` | AI | OK | AI. 행잉 "픽업" | `cafe/sign/sign:pickup` |
| 79 | `assets/photos/sign-platform.jpg` | 실사 | X | 실사. 승강장의 역명판 "신촌", "승강장" 글자 없음 | `transport/sign/sign:platform` |
| 80 | `assets/photos/sign-police-station.jpg` | AI | OK | AI. "경찰서" 간판 | `everyday/sign/sign:police-station` |
| 81 | `assets/photos/sign-refund.jpg` | AI | U | AI. 탁상 "환불" 팻말 — 실제는 "교환·환불" 안내가 일반적(경미) | `shopping/sign/sign:refund` |
| 82 | `assets/photos/sign-restaurant.jpg` | 실사 | OK | 실사. "프랑스 식당 Salon de Choonja" 라이트박스 | `restaurant/sign/sign:restaurant` |
| 83 | `assets/photos/sign-restroom.jpg` | AI | OK | AI. 공원 화장실 "화장실" 표지 | `everyday/sign/sign:restroom` |
| 84 | `assets/photos/sign-self-service.jpg` | 실사 | X | 실사. KFC 음료대 "COLA SELF"(영문), 한글 "셀프" 없음, 브랜드 노출 | `restaurant/sign/sign:self-service` |
| 85 | `assets/photos/sign-snack-shop.jpg` | 실사 | X | 실사. "나도먹고너도먹고" 상호·오뎅·호떡, "분식" 글자 없음 | `restaurant/sign/sign:snack-shop` |
| 86 | `assets/photos/sign-store.jpg` | AI | OK | AI. "편의점" 간판(상호 없음) | `shopping/sign/sign:store`, `directions/sign/sign:store` |
| 87 | `assets/photos/sign-subway.jpg` | 실사 | P | 실사. 눈 오는 지하철 입구, "지하철입구" 세로 글자 작음 | `transport/sign/sign:subway`, `directions/expression/subway` |
| 88 | `assets/photos/sign-takeaway.jpg` | AI | U | AI. 카운터 탁상 "포장" 팻말 — 실제는 "포장 가능/포장 주문" 문구가 일반적 | `restaurant/sign/sign:takeaway`, `cafe/sign/sign:takeaway` |
| 89 | `assets/photos/sign-takeout.jpg` | AI | OK | AI. 창문 데칼 "테이크아웃" | `cafe/sign/sign:takeout` |
| 90 | `assets/photos/sign-tax-free.jpg` | AI | OK | AI. 공항 "면세 TAX-FREE" 매장 | `shopping/sign/sign:tax-free` |
| 91 | `assets/photos/sign-taxi-stand.jpg` | AI | OK | AI. "택시 승강장" 표지 | `transport/sign/sign:taxi-stand` |
| 92 | `assets/photos/sign-this-way.jpg` | AI | U | AI. 대상 없는 단독 "이쪽 →" 표지(경미) | `directions/sign/sign:this-way` |
| 93 | `assets/photos/sign-ticket-office.jpg` | 실사 | X | 실사. 버스터미널 대합실 원경, "매표소" 판독 불가 | `transport/sign/sign:ticket-office`, `sightseeing/sign/sign:ticket-office` |
| 94 | `assets/photos/sign-tourist-information.jpg` | AI | OK | AI. 한옥형 "관광 안내소" | `sightseeing/sign/sign:tourist-information` |
| 95 | `assets/photos/sign-transfer.jpg` | 실사 | P | 실사. 주 표지는 "갈아타는 곳", "환승"은 개찰구 측면·배너에 작게, 2009 타임스탬프 | `transport/sign/sign:transfer`, `transport/dialogue/dialogue:transport-transfer` |
| 96 | `assets/photos/sign-underpass.jpg` | AI | OK | AI. "지하도 ↓" 표지 | `directions/sign/sign:underpass` |
| 97 | `assets/photos/sign-wifi.jpg` | AI | OK | AI. 로비 탁상 "와이파이" | `stay/sign/sign:wifi` |
| 98 | `assets/photos/sign-women.jpg` | AI | OK | AI. "여자" 표지 | `everyday/sign/sign:women` |

### 6.1 보고서 B — 이미지와 내용이 불일치하는 카드

| 카드 ID | 이미지 파일 | 이미지 내용 | 학습 표현 | 불일치 원인 | 권장 조치 |
|---|---|---|---|---|---|
| `restaurant/sign/sign:gimbap` | `assets/photos/sign-gimbap.jpg` (실사) | 김밥 접시 클로즈업 | 김밥 | 간판이 없는 음식 사진 | C로 재분류(분식 단어). 간판 카드로 둔다면 "김밥" 간판 사진으로 교체(예전 `sign-1.jpg`에는 김밥 간판이 있음) |
| `restaurant/sign/sign:menu`, `cafe/sign/sign:menu` | `assets/photos/sign-menu.jpg` (실사) | 영문 메뉴판 COFFEE/HAND DRIP/PASTA | 메뉴 | 한글 "메뉴"가 없음 | C로 재분류. 이미지를 둔다면 한글 메뉴판 사진으로 교체 |
| `stay/sign/sign:breakfast` | `assets/photos/sign-breakfast.jpg` (실사) | 아침 식사 접시, 영문 신문 | 조식 | 간판이 없는 음식 사진 | "조식 2F" 안내 표지 사진으로 교체하거나 C로 재분류 |
| `stay/sign/sign:check-in` | `assets/photos/sign-check-in.jpg` (실사) | 호텔 로비·데스크 원경 | 체크인 | "체크인" 문구 없음 | "체크인/Check-in 카운터" 표지 사진으로 교체 또는 C로 재분류 |
| `stay/dialogue/dialogue:stay` | `assets/photos/sign-check-in.jpg` (실사, 연결) | 위와 같음 | 예약했어요 대화 | 회화 장면이 아님(대화 카드 중 유일한 무인물 실사) | 체크인 회화 AI 장면(`dialogue-dialogue-stay-check-in.jpg`)과 같은 형식으로 정리 |
| `cafe/sign/sign:cafe` | `assets/photos/sign-cafe.jpg` (실사) | "Coffee shop 프린세스 4F" 돌출 간판 | 카페 | 간판 문구가 "카페"가 아님 | "카페" 글자가 있는 간판 사진으로 교체 |
| `restaurant/sign/sign:snack-shop` | `assets/photos/sign-snack-shop.jpg` (실사) | "나도먹고너도먹고" 상호, 오뎅·호떡 | 분식 | "분식" 글자 없음, 전화번호 노출 | "○○분식" 간판 사진으로 교체 |
| `restaurant/sign/sign:self-service` | `assets/photos/sign-self-service.jpg` (실사) | KFC 음료 디스펜서 "COLA SELF", 코카콜라 로고 | 셀프 | 한글 "셀프" 없음, 브랜드 노출 | "물은 셀프" 안내문 사진으로 교체 |
| `transport/sign/sign:bus-stop` | `assets/photos/sign-bus-stop.jpg` (실사) | 정류장 이름판 "서빙고역교차로" | 버스 정류장 | "버스 정류장" 문구 없음 | 버스 정류장 표지가 보이는 사진으로 교체 |
| `transport/sign/sign:platform` | `assets/photos/sign-platform.jpg` (실사) | 승강장 벽 역명판 "신촌" | 승강장 | "승강장" 문구 없음. 역명판을 간판으로 오인하게 함 | "○호선 승강장/타는 곳" 표지 사진으로 교체 |
| `transport/sign/sign:exit`, `directions/sign/sign:exit` | `assets/photos/sign-exit.jpg` (실사) | 석촌역 6번 출입구 기둥 | 출구 | "출구" 글자 판독 불가 | "○번 출구" 글자가 큰 사진으로 교체(예전 `sign-4.jpg`의 "↑ 출구"가 오히려 명확함) |
| `transport/dialogue/dialogue:transport` | `assets/photos/sign-exit.jpg` (실사, 연결) | 위와 같음 | 출구가 어디예요? | 위와 같음 | 위와 같음 |
| `transport/sign/sign:ticket-office`, `sightseeing/sign/sign:ticket-office` | `assets/photos/sign-ticket-office.jpg` (실사) | 버스터미널 대합실 원경 | 매표소 | "매표소" 판독 불가 | "매표소" 간판이 정면으로 보이는 사진으로 교체 |
| `cafe/dialogue/dialogue:cafe-milk` | `assets/photos/dialogue-dialogue-cafe-milk.jpg` (AI) | 매장 테이블 위 머그잔·우유·설탕 | 우유 따로 → "포장해 주세요" | 매장 안에서 마시는 장면인데 대화는 포장으로 끝남 | 대화 마지막 줄을 매장용으로 바꾸거나 이미지를 테이크아웃 컵 장면으로 교체 |

**부분 일치(P) — 썸네일 식별이 어려움:** `sign-coffee.jpg`(커피 트럭 상호 "카톡커피"의 일부. `cafe/sign/sign:coffee`, `cafe/dialogue/dialogue:coffee`), `sign-subway.jpg`(작은 세로 글자 "지하철입구". `transport/sign/sign:subway`, `directions/expression/subway`), `sign-transfer.jpg`(주 표지가 "갈아타는 곳"이고 2009 타임스탬프가 남아 있음. `transport/sign/sign:transfer`, `transport/dialogue/dialogue:transport-transfer`), `sign-elevator.jpg`(통로 표지 속 작은 글자. `stay/sign/sign:elevator`), `sign-occupied.jpg`(잠금 표시 글자가 작음. `everyday/sign/sign:occupied`).

**비현실적 연출(U) — 철자는 정확하지만 실제 간판처럼 보이지 않음:**

| 이미지 | 연결 카드 | 문제 |
|---|---|---|
| `assets/photos/expression-vocab-side-dish.jpg` | `restaurant/expression/vocab:side-dish` | 반찬 옆 "반찬" 탁상 팻말. 현실에 없는 표지라 일반 단어를 간판처럼 보이게 함 |
| `assets/photos/expression-hello.jpg` | `everyday/expression/hello` | 접수대에 "안녕하세요" 팻말. 인사말을 표지로 표현 |
| `assets/photos/expression-travel-airport.jpg` | `transport/expression/travel:airport` | 캐리어 위 "공항에 가고 싶어요" 팻말 |
| `assets/photos/expression-vocab-english.jpg` | `everyday/expression/vocab:english` | 안내 데스크 "영어" 팻말. 영어 안내 창구인지, 영어라는 단어인지 모호 |
| `assets/photos/expression-vocab-hot.jpg` | `cafe/expression/vocab:hot` | 휴대폰 화면의 사전형 "뜨겁다". 실제 발화나 표지가 아님 |
| `assets/photos/dialogue-dialogue-takeaway.jpg` | `restaurant/dialogue/dialogue:takeaway` | 직원 대사 "드시고 가세요?"가 카운터 팻말로 인쇄됨 |
| `assets/photos/sign-dine-in.jpg` | `restaurant/sign/sign:dine-in` | 벽에 단독 "매장 식사" 간판. 실제로는 키오스크 선택지 |
| `assets/photos/sign-guest-room.jpg` | `stay/sign/sign:guest-room` | 객실 문 옆 "객실" 명판. 실제 객실은 호수로 표시 |
| `assets/photos/sign-check-out.jpg` | `stay/sign/sign:check-out` | 침대→ 아이콘이 붙은 탁상 "체크아웃". 아이콘 의미 혼동 |
| `assets/photos/sign-takeaway.jpg` | `restaurant/sign/sign:takeaway`, `cafe/sign/sign:takeaway` | 단어만 있는 탁상 "포장" 팻말(경미) |
| `assets/photos/sign-exchange.jpg`, `sign-refund.jpg` | `shopping/sign/sign:exchange`, `shopping/sign/sign:refund` | 단어만 있는 탁상 팻말. 실제로는 "교환·환불" 묶음 안내(경미) |
| `assets/photos/sign-this-way.jpg` | `directions/sign/sign:this-way` | 대상 없는 단독 "이쪽 →"(경미) |
| `assets/photos/sign-park.jpg` | `sightseeing/sign/sign:park` | 이름 없는 "공원" 표지석(경미) |

**하나의 이미지를 여러 카드가 함께 쓰는 경우:** 같은 간판이 다른 카테고리에 들어간 경우(12개)는 의미가 같아 문제없다. 사진을 빌려 쓰는 5개 카드 중 `dialogue:stay`와 `dialogue:transport`는 X 이미지를 이어받고, `expression/subway`, `dialogue:coffee`, `dialogue:transport-transfer`는 P 이미지를 이어받는다.

---

## 7. 종합 테스트 콘텐츠 검토

현재 테스트는 카테고리별 134문항이다. 간판 80, 단어 14, 문구 8, 상황 24, 상황 속 표현 8. `IntegratedQuestion.localized()`가 실제로 만드는 선택지까지 모두 확인했다.

| # | 문제 | 영향 문항 | 근거 | 권장 |
|---|---|---|---|---|
| T1 | **간판이 아닌 콘텐츠를 간판 문제로 출제** | 21 | 간판 카드면 무조건 `IntegratedQuestionKind.sign`이 되고, 화면 질문은 "What does this sign mean?"이다. 대상: 커피, 포장×2, 김밥, 메뉴×2, 계산×3, 매장 식사, 주문, 디카페인, 교환, 환불, 카드 결제, 체크인, 체크아웃, 객실, 조식, 와이파이, 입장권 | C로 재분류하면 단어 문항(`cMeaningQuestion`)으로 출제 |
| T2 | **테스트 이미지가 레슨 이미지와 다름(구조적)** | 간판 80문항 전부 | `reference_category_test.dart:416-417`이 `SignPhoto(card: q.target.word!)`로 `Word.image`(예전 SVG 그래픽, `assets/signs/sign-N.jpg`)를 보여준다. 레슨과 그리드는 `cardPhoto()`(새 사진)를 쓴다. SVG 58개는 합성 그래픽 표지라 엄밀하게는 E 유형이다. 한국어는 정확함 | 테스트도 `cardPhoto()`를 쓰도록 맞추고, 이미지 X 판정 11장을 먼저 교체 |
| T3 | **정답과 거의 같은 뜻의 오답(상황 문제)** | 4 | `stay/situation/dialogue:stay` ↔ `dialogue:stay-check-in`("Checking in" vs "Checking in at the front desk"), `sightseeing/situation/dialogue:photo` ↔ `dialogue:sightseeing-photos`("Asking to take a photo" vs "Asking about photography"). 서로의 오답으로 나옴 | 대화 제목을 구분되게 바꾸거나 같은 상황 대화끼리는 오답에서 제외 |
| T4 | **이미지상 두 답이 모두 맞을 수 있음** | 2 | `everyday/sign/sign:men` 선택지에 "Restroom"이 있다. 이미지는 남자 화장실이다. `everyday/sign/sign:restroom` 선택지에 "Men"이 있다 | 화장실·남자·여자를 서로의 오답에서 제외 |
| T5 | **유사 의미 판정 규칙(primaryLink)의 잘못된 묶음** | 0(현재) / 향후 위험 | 첫 연결 단어가 같으면 같은 뜻으로 보고 오답에서 뺀다. 그런데 연결 단어가 억지로 붙어 있어서 엉뚱하게 묶인다. **사진 촬영 가능↔촬영 금지(반대말)**, 횡단보도↔공사 중, 화장실↔사용 중, 김밥↔분식, 식당↔매장 식사. 가장 중요한 대비 학습(가능/금지)이 테스트에서 영원히 나오지 않는다. 금연의 첫 연결 단어는 "죄송합니다"라서, 앞으로 이 단어를 첫 연결로 가진 표지가 생기면 그 표지도 오답에서 빠진다 | 연결 단어 정리(보고서 C) 후 명시적인 동의어 표로 바꿈 |
| T6 | 의미가 겹치는 오답 | 2 | `transport/sign/sign:platform`, `sign:boarding`의 오답에 "택시 승강장(Taxi stand)"이 들어감. "승강장"을 공유하고 둘 다 타는 곳이라 경미한 혼동 | 경미. 유지 가능 |
| T7 | 같은 항목이 한 테스트에 두 번 나옴 | 1 | 쇼핑 테스트가 약국을 간판 문항(`shopping/sign/sign:pharmacy`)과 단어 문항(`shopping/word/pharmacy`)으로 두 번 물음 | 보충 단어 문항은 간판이 아닌 단어를 고르도록 |
| T8 | 분류 오류가 향후 문항으로 퍼질 위험 | — | 표현 카드 이미지(반찬·안녕하세요·영어·공항)가 간판처럼 생겼다. 나중에 이미지 기반 단어 문제를 추가하면 이것들이 "간판"처럼 출제된다 | 표현·회화 이미지는 사람·사물 장면으로 유지하고 가짜 팻말은 피함 |

- **합계:** 콘텐츠 문제가 있는 문항은 30개다(T1 21 + T3 4 + T4 2 + T6 2 + T7 1, 서로 겹치지 않음). 여기에 간판 문항 80개 전체에 걸친 구조적 이미지 불일치(T2) 1건이 있다.
- **이미지와 정답 의미 불일치:** 테스트에 나오는 SVG와 예전 이미지 6장은 모두 정답 문구가 정확하다. 레슨 사진 X 판정 11장은 테스트에 나오지 않는다. 따라서 "레슨에서 본 사진과 테스트 사진이 다르다"(T2)는 문제가 남는다.

---

## 8. 보고서 C — 단어 및 회화 연결 문제(전체 41건)

"레슨 제외"는 `lessonExcluded`에 들어 있어 미니 레슨에는 안 나오는 항목이다. 하지만 `signVocabularyLinks` 데이터에는 그대로 남아 있어 테스트의 유사 의미 판정(T5)과 데이터 재사용에 영향을 준다.

| # | 카드 ID | 관련 단어·문장 | 문제 | 개선 제안 |
|---|---|---|---|---|
| C1 | `restaurant/cafe/shopping/sign/sign:open` | 계산, 가격 | 영업 상태와 무관(레슨 제외, 데이터에 남음) | 연결 삭제, "영업시간·휴무" 연결 |
| C2 | `everyday/sign/sign:no-smoking` | 죄송합니다, 감사합니다, 한국어 | 셋 다 무관. 레슨이 간판 1단계뿐 | 흡연 구역, 담배, 금지로 교체 |
| C3 | `stay/sign/sign:non-smoking-room` | 에어컨, 수건 | 금연과 무관한데 레슨에 표시됨 | 금연·흡연 구역·객실로 교체 |
| C4 | `stay/sign/sign:emergency-stairs` | 열쇠, 방 | 무관(레슨 제외) | 비상구, 계단으로 교체 |
| C5 | `directions/sign/sign:construction` | 횡단보도, 근처, 똑바로 | 횡단보도·근처는 무관(레슨 제외), 첫 연결이 횡단보도라 T5 오묶음 | "돌아가세요/우회" 연결 |
| C6 | `everyday/sign/sign:occupied` | 죄송합니다(예문 "죄송합니다."), 물건 | 사용 중과 연결 약함. 물건은 무관(레슨 제외) | "잠시 기다려 주세요"(이미 대화에 있음) 연결 |
| C7 | `restaurant/sign/sign:self-service` | 예문 "물 좀 주세요." | **셀프(직접 가져감)와 정면 충돌** | "물은 셀프예요." / "물은 어디에 있어요?" |
| C8 | `cafe/sign/sign:pickup` | 예문 "커피 한 잔 주세요." | 주문 문장이라 픽업대와 상황이 다름 | "제 커피 나왔어요?"류 |
| C9 | `cafe/sign/sign:decaf` | 우유, 설탕 / "커피 한 잔 주세요." | 디카페인 고유 표현이 없음 | "디카페인으로 주세요." |
| C10 | `shopping/sign/sign:card-payment` | "카드로 결제할게요"(단어 단계) | 문장(D)이 단어 목록에 들어감 | 단어 "카드", 문장은 예문 단계로 |
| C11 | `shopping/sign/sign:tax-free` | 가격, "얼마예요?", 현금(레슨 제외) | 면세와 연결 약함 | 여권, 환급, 영수증 |
| C12 | `shopping/sign/sign:discount` | 사이즈 | 할인과 무관 | 정가, 세일 |
| C13 | `shopping/sign/sign:refund` | 봉투 | 환불과 무관 | 영수증, 카드 취소 |
| C14 | `everyday/sign/sign:hospital` | 전화 | 연결 약함 | 접수, 진료, 아파요 |
| C15 | `everyday/sign/sign:lost-property` | 전화(Phone) | 대화는 "휴대전화"를 쓰는데 단어는 "전화"라 불일치 | 휴대전화 |
| C16 | `everyday/sign/sign:emergency-exit` | 도와주세요, 주소(레슨 제외) | 주소는 무관. "도와주세요."가 경찰서·병원과 중복 | 대피, 계단 |
| C17 | `stay/sign/sign:breakfast` | 프런트(레슨 제외), 층 | 예문 없음, 연결 약함 | "조식은 몇 시부터예요?" |
| C18 | `stay/sign/sign:wifi` | 프런트, 비밀번호 | 예문 없음. 대화의 "와이파이 비밀번호도 알려 주세요"가 연결 안 됨 | 그 대화 문장 연결 |
| C19 | `stay/sign/sign:guest-room` | 예문 "빈방이 있어요?" | 객실 표지가 아니라 예약 문의 상황 | "제 방은 몇 층이에요?" |
| C20 | `stay/sign/sign:check-out`, `sign:front-desk` | 예문 "열쇠를 잃어버렸어요." | 체크아웃 상황과 맞지 않음 | "체크아웃할게요." |
| C21 | `transport/sign/sign:transfer` | 예문 "지하철역이 어디예요?" | 환승과 무관 | "어디서 갈아타요?" |
| C22 | `transport/sign/sign:parking`, `directions/sign/sign:parking` | 목적지(레슨 제외), 요금 | 목적지는 무관. 길 찾기 버전은 단어 0개 | 주차장, 주차 요금 |
| C23 | `transport/sign/sign:platform` | 요금(레슨 제외) | 무관. 예문 없음 | "○호선 타는 곳이 어디예요?" |
| C24 | `transport/sign/sign:taxi-stand` | 승강장(영어 "Platform") | 택시 맥락에서 "Platform" 번역은 혼동 | 택시, "○○로 가 주세요" |
| C25 | `sightseeing/sign/sign:admission-ticket` | 예문 "입구가 어디예요?" | 연결 약함 | "입장권 두 장 주세요."(대화에 있음) |
| C26 | `sightseeing/sign/sign:closed` | 예문 "박물관에 가고 싶어요." | 휴관과 맞지 않음 | "오늘 휴관이에요?" |
| C27 | `sightseeing/sign/sign:opening-hours` | 안내원(레슨 제외) | 무관. 예문 없음 | "몇 시까지 해요?" |
| C28 | `everyday/sign/sign:information` | 안내, 주소(레슨 제외) | 레슨이 간판 1단계뿐(내용 부족) | 안내 데스크, "도와주실 수 있나요?" |
| C29 | `directions/sign/sign:pharmacy`, `sign:store`, `sign:parking` | 자기 단어만 있음 | 카테고리 필터로 연결이 모두 빠져 내용 부족 | 길 찾기 단어(근처, 건너편) 연결 |
| C30 | `sign:gimbap`(맵다), `sign:menu`(알레르기), `sign:order`(밥), `sign:order-counter`(우유), `sign:elevator`(방), `sign:men`·`sign:women`(안내) | 각 괄호 안 단어 | 레슨에서는 제외됐지만 데이터에 남은 억지 연결 | 링크 데이터에서 정리 |
| C31 | 여러 카드 | "메뉴 좀 볼 수 있을까요?"×5, "커피 한 잔 주세요."×4(+대화), "화장실이 어디예요?"×4(+표현), "얼마예요?"×5, "도와주세요."×3, "빈방이 있어요?"×3, "예약했어요."×3 | 같은 예문 반복 | 카드마다 고유 예문 1개 |
| C32 | `shopping/sign/sign:store`, `directions/sign/sign:store` | 예문 "편의점에 가요." | 여행 실용성 낮음 | "근처에 편의점이 있어요?" |
| C33 | `sign:open` | 예문 "지금 영업중이에요." | 가게 측 발화. 문장 안에서는 "영업 중이에요"로 띄어 써야 함 | "지금 영업해요?" |
| C34 | `cafe/expression/vocab:hot` | 뜨겁다 | 형용사 사전형. 카페에서는 "따뜻한 거/핫"으로 말함 | "따뜻한 걸로 주세요." |
| C35 | `vocab:ice`, `vocab:side-dish`, `vocab:english` | 예문 없음 | 단어 1단계뿐 | "얼음 빼 주세요" / "반찬 더 주세요" / "영어 할 줄 아세요?" |
| C36 | `everyday/dialogue/dialogue:greeting` | 안녕하세요 → 안녕하세요 → 천천히 말해 주세요 | 상대가 인사만 했는데 "천천히 말해 주세요"로 이어져 부자연스러움 | 상대 대사를 긴 문장으로 바꿈 |
| C37 | `cafe/dialogue/dialogue:cafe-milk` | "…포장해 주세요." | 이미지(매장 테이블)와 충돌 | 6.1 참고 |
| C38 | `stay/dialogue/dialogue:stay-check-in` | "김민수예요." | 외국인 여행자 대사에 한국 이름(경미) | 이름 자리를 일반화 |
| C39 | `everyday/dialogue/dialogue:everyday-lost-phone` | 휴대전화 ↔ 단어 "전화" | 용어 불일치(C15와 연동) | 휴대전화로 통일 |
| C40 | 번역 5건 | `sign:exchange` "Exchange", `sign:snack-shop` "Korean snack food"(일본어·중국어 동일), `sign:police-station` 중국어 간체 "派出所", `sign:closed` "Closed today", `sign:order` "Order here" | 환전과 혼동 / 간판인데 음식으로 설명 / 파출소는 경찰서보다 작은 기관 / "today" 추가 / 주문 = order | "Exchange (items)", "Snack bar (bunsik)", "警察局", "Closed", "Order" |
| C41 | `vocab:help-desk` | 내용은 "안내 (Information / guidance)" | ID와 의미 불일치(화면 노출 없음) | ID 유지, 주석으로 명시 |

---

## 9. 개선 방향 제안(결정은 사용자에게)

**아직 아무것도 바꾸지 않았다.** 아래는 감사 결과를 바탕으로 한 제안이다.

1. **4단 콘텐츠 구조**
   - **실제 간판(A, 13):** 간판 중심 미니 레슨 유지. 상호가 함께 있는 사진이 적합하다.
   - **안내 표지(B, 38):** "안내 표지" 유형 배지나 섹션으로 구분해서 유지. 삭제 대상 아님.
   - **일반 단어(C, 17 + 표현 8):** 간판 카드에서 빼서 관련 간판의 "단어" 단계로 옮김. 이동처는 보고서 A에 항목별로 적었다. 예: 김밥→분식, 체크인·체크아웃→프런트, 입장권→매표소, 계산→계산대, 디카페인·커피→카페.
   - **회화(D, 27):** 실전 회화 단계로 유지.
2. **재정의하면 B로 살릴 수 있는 C 항목(이미지 교체 필요):** 포장→"포장 가능", 카드 결제→"카드 결제 가능", 교환+환불→"교환·환불", 와이파이→"무료 와이파이", 조식→"조식 2F", 객실→"객실 301~320 →".
3. **이미지 우선 교체 11장(실사 X):** gimbap, menu, breakfast, check-in, cafe, snack-shop, self-service, bus-stop, platform, exit, ticket-office. 이 중 exit·menu·gimbap은 예전 `assets/signs/sign-1.jpg`, `sign-4.jpg`가 오히려 더 명확하다.
4. **테스트:** 간판 문항은 A·B에만 내고, C는 단어 문항으로 냄. 테스트 이미지는 `cardPhoto()`로 통일(T2). 상황 제목 중복 정리(T3). 화장실 계열은 서로의 오답에서 제외(T4). primaryLink 대신 명시적인 동의어 표 사용(T5).
5. **연결 데이터 정리:** 보고서 C의 C1–C30을 정리하면 `lessonExcluded` 예외 목록(19개)도 대부분 필요 없어진다.
6. **AI 이미지 원칙:** 일반 단어나 회화를 가짜 팻말로 만들지 않는다(반찬·안녕하세요·영어·공항·드시고 가세요). 표현·회화는 사람과 사물 장면으로 표현한다.

---

## 10. 한계와 참고

- 이미지는 800×600 앱 자산 기준으로 판정했다. AI 원본 PNG(1448×1086)는 앱에 나오지 않아 따로 보지 않았다.
- 3열 썸네일 식별성은 앱 실행 화면이 아니라 축소 시트로 판단했다. 실제 기기에서는 확인하지 않았다.
- 중국어 번체(대만·홍콩)와 일본어 번역은 간판 68개와 단어 표만 점검했다. 대화 전체의 다국어 번역은 표본 확인 수준이다.
- 분류는 감사자의 판단이다. B/C 경계 항목(포장, 계산, 카드 결제, 와이파이, 조식, 주문)은 실제 사용 형태 기준으로 C로 판정했고, 같은 문구로 안내문을 만들면 B로 바뀔 수 있다고 함께 적었다.

---

## 부록 — 시각 검토 자료

이미지와 학습 내용을 함께 보는 정적 HTML과 대조표 PNG는 `output/visual-audit/`에 있다(gitignore 대상, 로컬 전용). `index.html`을 브라우저로 열면 된다. 구성은 그 폴더의 `README.md` 참고.
