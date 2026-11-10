# Traversation — 간판이 아닌 콘텐츠 전체 목록 (보고서 A)

- 감사일: 2026-11-10 · 읽기 전용 감사(데이터·코드 변경 없음)
- 근거와 전체 카드표: [SIGN_CONTENT_FULL_AUDIT.md](SIGN_CONTENT_FULL_AUDIT.md)
- 기준: A 실제 간판 / B 안내 표지 / C 일반 단어·표현 / D 회화·상황 / E 간판으로 보기 어려운 이미지 / F 판단 불가(0건)

이 문서는 **A(실제 간판)가 아닌 콘텐츠 전부**를 적는다. 카드 115개 중 A는 16개뿐이다. 나머지 99개를 아래 네 표에 빠짐없이 나눠 담았다.

| 표 | 내용 | 카드 수 | 처리 우선순위 |
|---|---|---:|---|
| A-1 | **간판으로 분류됐지만 일반 단어(C)인 카드** | **21** | 최우선(분류 오류) |
| A-2 | 간판 카드가 아닌 일반 단어·회화(C·D) | 35 | 간판 학습과 분리돼 있으므로 이미지만 점검 |
| A-3 | 안내 표지판(B) — 학습 가치 있음, 삭제 대상 아님 | 43 | 유형 구분만 |
| A-4 | E — 이미지가 간판을 보여주지 않거나 간판처럼 꾸며낸 경우 | 16 + 16 | 이미지 교체·검토(A~D 유형과 겹쳐 집계) |

검증: A 16 + A-1 21 + A-2 35 + A-3 43 = **115** ✓. 원본 간판 68 = A 13 + B 38 + C 17 ✓.

---

## A-1. 간판으로 분류됐지만 실제로는 일반 단어(C) — 21개 카드 / 고유 17개

이 21개 카드는 지금 미니 레슨의 첫 단계가 "간판"이고, 종합 테스트에서는 "이 간판은 무슨 뜻인가요?"로 출제된다.

| 카드 ID | 카테고리 | 표현 | 현재 분류 | 실제 분류 | 문제 | 권장 조치 |
|---|---|---|---|---|---|---|
| `restaurant/sign/sign:takeaway` | restaurant | 포장 | 간판(sign) | C 일반 단어 | 서비스 방식 단어. 실제 안내문은 "포장 가능/포장 주문" 형태; 이미지 U: AI. 카운터 탁상 "포장" 팻말 — 실제는 "포장 가능/포장 주문" 문구가 일반적 (`assets/photos/sign-takeaway.jpg` (AI)) | "포장 가능" 안내문(B)으로 재정의하거나 테이크아웃 카드의 단어·회화 단계로 이동 |
| `restaurant/sign/sign:gimbap` | restaurant | 김밥 | 간판(sign) | C 일반 단어 | 음식 이름. 사진도 김밥 접시뿐; 이미지 X: 실사. 김밥 접시 음식 사진, 간판·문구 없음 (`assets/photos/sign-gimbap.jpg` (실사)) | 분식(sign:snack-shop) 카드의 단어 단계로 이동 |
| `restaurant/sign/sign:menu` | restaurant | 메뉴 | 간판(sign) | C 일반 단어 | 일반 외래어. 사진은 영문 메뉴판; 이미지 X: 실사. 영문 메뉴판(COFFEE/HAND DRIP/PASTA), 한글 "메뉴" 없음 (`assets/photos/sign-menu.jpg` (실사)) | 식당·주문하는 곳 카드의 단어 단계로 이동 |
| `restaurant/sign/sign:checkout` | restaurant | 계산 | 간판(sign) | C 일반 단어 | 행위 명사(계산하다). 장소 표지는 "계산대" | 계산대(sign:cashier) 카드의 단어 단계 + "계산해 주세요" 회화로 이동 |
| `restaurant/sign/sign:dine-in` | restaurant | 매장 식사 | 간판(sign) | C 일반 단어 | 키오스크·주문 옵션 용어. 단독 간판으로는 거의 쓰이지 않음; 이미지 U: AI. 벽에 단독 "매장 식사" 간판 — 실제로는 거의 볼 수 없는 형태 (`assets/photos/sign-dine-in.jpg` (AI)) | 주문(키오스크) 단어 단계로 이동, "매장/포장" 선택 학습으로 재구성 |
| `restaurant/sign/sign:order` | restaurant | 주문 | 간판(sign) | C 일반 단어 | 행위 명사. "주문하는 곳"과 의미 중복 | 주문하는 곳(B)과 통합하거나 단어 단계로 이동 |
| `cafe/sign/sign:coffee` | cafe | 커피 | 간판(sign) | C 일반 단어 | 음료 이름. 간판에서는 상호 일부(○○커피)로만 등장; 이미지 P: 실사. 커피 트럭 "카톡커피 TAKI OUT COFFEE" — "커피"는 상호의 일부 (`assets/photos/sign-coffee.jpg` (실사)) | 카페(sign:cafe) 카드의 단어 단계로 이동, 커피 사진은 "상호 속 단어" 예시로만 사용 |
| `cafe/sign/sign:takeaway` | cafe | 포장 | 간판(sign) | C 일반 단어 | 서비스 방식 단어. 실제 안내문은 "포장 가능/포장 주문" 형태; 이미지 U: AI. 카운터 탁상 "포장" 팻말 — 실제는 "포장 가능/포장 주문" 문구가 일반적 (`assets/photos/sign-takeaway.jpg` (AI)) | "포장 가능" 안내문(B)으로 재정의하거나 테이크아웃 카드의 단어·회화 단계로 이동 |
| `cafe/sign/sign:menu` | cafe | 메뉴 | 간판(sign) | C 일반 단어 | 일반 외래어. 사진은 영문 메뉴판; 이미지 X: 실사. 영문 메뉴판(COFFEE/HAND DRIP/PASTA), 한글 "메뉴" 없음 (`assets/photos/sign-menu.jpg` (실사)) | 식당·주문하는 곳 카드의 단어 단계로 이동 |
| `cafe/sign/sign:checkout` | cafe | 계산 | 간판(sign) | C 일반 단어 | 행위 명사(계산하다). 장소 표지는 "계산대" | 계산대(sign:cashier) 카드의 단어 단계 + "계산해 주세요" 회화로 이동 |
| `cafe/sign/sign:decaf` | cafe | 디카페인 | 간판(sign) | C 일반 단어 | 메뉴 용어 | 카페 카드의 단어 단계로 이동 |
| `shopping/sign/sign:checkout` | shopping | 계산 | 간판(sign) | C 일반 단어 | 행위 명사(계산하다). 장소 표지는 "계산대" | 계산대(sign:cashier) 카드의 단어 단계 + "계산해 주세요" 회화로 이동 |
| `shopping/sign/sign:exchange` | shopping | 교환 | 간판(sign) | C 일반 단어 | 절차 명사. 실제 안내문은 "교환·환불" 묶음; 이미지 U: AI. 탁상 "교환" 팻말 — 실제는 "교환·환불" 안내가 일반적(경미) (`assets/photos/sign-exchange.jpg` (AI)) | 환불과 묶어 "교환·환불" 안내문(B) 1장으로 재정의하거나 쇼핑 단어 단계로 이동 |
| `shopping/sign/sign:refund` | shopping | 환불 | 간판(sign) | C 일반 단어 | 절차 명사. 실제 안내문은 "교환·환불" 묶음; 이미지 U: AI. 탁상 "환불" 팻말 — 실제는 "교환·환불" 안내가 일반적(경미) (`assets/photos/sign-refund.jpg` (AI)) | 교환과 통합 또는 쇼핑 단어 단계로 이동 |
| `shopping/sign/sign:card-payment` | shopping | 카드 결제 | 간판(sign) | C 일반 단어 | 결제 방식 표현. 실제 안내문은 "카드 결제 가능/카드 전용" | "카드 결제 가능" 안내문(B)으로 재정의하거나 계산대 단어 단계로 이동 |
| `stay/sign/sign:check-in` | stay | 체크인 | 간판(sign) | C 일반 단어 | 절차 명사. 실제 표지는 "체크인 카운터/Check-in"; 이미지 X: 실사. 호텔 로비, "체크인" 글자 없음, 인물 얼굴 블러 (`assets/photos/sign-check-in.jpg` (실사)) | 프런트 카드의 단어 단계 + 숙소 회화로 이동 |
| `stay/sign/sign:check-out` | stay | 체크아웃 | 간판(sign) | C 일반 단어 | 절차 명사; 이미지 U: AI. 탁상 "체크아웃" + 침대→ 아이콘 — 아이콘 의미 혼동 (`assets/photos/sign-check-out.jpg` (AI)) | 프런트 카드의 단어 단계 + 숙소 회화로 이동 |
| `stay/sign/sign:guest-room` | stay | 객실 | 간판(sign) | C 일반 단어 | 일반 명사. 실제 표지는 호수 또는 "객실 301~320 →" 방향 표지; 이미지 U: AI. 객실 문 옆 "객실" 명판 — 실제 객실은 호수로 표시 (`assets/photos/sign-guest-room.jpg` (AI)) | 호텔·엘리베이터 단어로 이동하거나 방향 안내 표지(B)로 재정의 |
| `stay/sign/sign:breakfast` | stay | 조식 | 간판(sign) | C 일반 단어 | 일반 명사. 실제 표지는 "조식 2F/조식당"; 이미지 X: 실사. 아침 식사 접시(영문 신문), 간판·문구 없음 (`assets/photos/sign-breakfast.jpg` (실사)) | "조식 ○층" 안내 표지(B)로 재정의(새 이미지) 또는 호텔 단어로 이동 |
| `stay/sign/sign:wifi` | stay | 와이파이 | 간판(sign) | C 일반 단어 | 설비 이름. 실제 안내문은 "무료 와이파이" + 비밀번호 | "무료 와이파이" 안내문(B)으로 재정의하거나 프런트 단어로 이동 |
| `sightseeing/sign/sign:admission-ticket` | sightseeing | 입장권 | 간판(sign) | C 일반 단어 | 물건(표) 이름. 장소 표지는 "매표소" | 매표소 카드의 단어 단계로 이동 |

---

## A-2. 간판 카드가 아닌 일반 단어·회화 — 35개 카드

코드에서도 간판으로 분류되지 않은 표현 카드 11개와 대화 카드 24개다. 분류 오류는 아니다. 다만 **표현 카드 5개는 AI 이미지가 가짜 팻말이나 화면 글씨로 단어를 간판처럼 보이게 만든다**(★ 표시).

| 카드 ID | 카테고리 | 표현 | 현재 분류 | 실제 분류 | 문제 | 권장 조치 |
|---|---|---|---|---|---|---|
| `restaurant/expression/vocab:side-dish` | restaurant | 반찬 ★ | 표현(expression) | C 일반 단어 | 음식 단어. AI 이미지가 "반찬" 팻말을 만들어 간판처럼 보임; 이미지 U: AI. 반찬 옆 "반찬" 탁상 팻말 — 현실에 없는 표지 (`assets/photos/expression-vocab-side-dish.jpg` (AI)) | 단어/회화 단계 유지; 가짜 팻말 대신 사람·사물 장면 이미지로 교체 검토 |
| `restaurant/dialogue/dialogue:takeaway` | restaurant | Ordering to go | 대화(dialogue) | D 회화·상황 | 상황 회화; 이미지 U: AI. 직원 대사 "드시고 가세요?"가 카운터 팻말로 인쇄됨 (`assets/photos/dialogue-dialogue-takeaway.jpg` (AI)) | 회화 단계 유지; 이미지 교체·정리 검토 |
| `restaurant/dialogue/dialogue:restaurant-dine-in` | restaurant | A table for two | 대화(dialogue) | D 회화·상황 | 상황 회화 | 회화 단계 유지 |
| `restaurant/dialogue/dialogue:restaurant-allergy` | restaurant | Checking ingredients | 대화(dialogue) | D 회화·상황 | 상황 회화 | 회화 단계 유지 |
| `cafe/expression/water` | cafe | 물 | 표현(expression) | C 일반 단어 | 일반 단어 | 단어/회화 단계 유지 |
| `cafe/expression/vocab:ice` | cafe | 얼음 | 표현(expression) | C 일반 단어 | 일반 단어 | 단어/회화 단계 유지 |
| `cafe/expression/vocab:hot` | cafe | 뜨겁다 ★ | 표현(expression) | C 일반 단어 | 형용사 사전형. 카페에서 그대로 쓰지 않음; 이미지 U: AI. 휴대폰 화면에 사전형 "뜨겁다" — 실제 발화·표지 아님 (`assets/photos/expression-vocab-hot.jpg` (AI)) | 단어/회화 단계 유지; 가짜 팻말 대신 사람·사물 장면 이미지로 교체 검토 |
| `cafe/dialogue/dialogue:coffee` | cafe | Ordering a coffee | 대화(dialogue) | D 회화·상황 | 상황 회화; 이미지 P: 실사. 커피 트럭 "카톡커피 TAKI OUT COFFEE" — "커피"는 상호의 일부 (`assets/photos/sign-coffee.jpg` (실사)) | 회화 단계 유지 |
| `cafe/dialogue/dialogue:cafe-iced-latte` | cafe | Ordering an iced latte | 대화(dialogue) | D 회화·상황 | 상황 회화 | 회화 단계 유지 |
| `cafe/dialogue/dialogue:cafe-milk` | cafe | Milk and sugar | 대화(dialogue) | D 회화·상황 | 상황 회화; 이미지 U: AI. 매장 테이블·머그잔 장면 — 대화는 "포장해 주세요"로 끝나 상황 충돌 (`assets/photos/dialogue-dialogue-cafe-milk.jpg` (AI)) | 회화 단계 유지; 이미지 교체·정리 검토 |
| `transport/expression/travel:airport` | transport | 공항에 가고 싶어요 ★ | 표현(expression) | D 회화·상황 | 여행자 발화 문장; 이미지 U: AI. 캐리어 위 "공항에 가고 싶어요" 팻말 — 비현실적 배치 (`assets/photos/expression-travel-airport.jpg` (AI)) | 단어/회화 단계 유지; 가짜 팻말 대신 사람·사물 장면 이미지로 교체 검토 |
| `transport/dialogue/dialogue:transport` | transport | Finding an exit | 대화(dialogue) | D 회화·상황 | 상황 회화; 이미지 X: 실사. 석촌역 6번 출입구 기둥, "출구" 글자 판독 불가 (`assets/photos/sign-exit.jpg` (실사)) | 회화 단계 유지; 이미지 교체·정리 검토 |
| `transport/dialogue/dialogue:transport-top-up` | transport | Topping up a transport card | 대화(dialogue) | D 회화·상황 | 상황 회화 | 회화 단계 유지 |
| `transport/dialogue/dialogue:transport-transfer` | transport | Finding a transfer platform | 대화(dialogue) | D 회화·상황 | 상황 회화; 이미지 P: 실사. 주 표지는 "갈아타는 곳", "환승"은 개찰구 측면·배너에 작게, 2009 타임스탬프 (`assets/photos/sign-transfer.jpg` (실사)) | 회화 단계 유지 |
| `shopping/dialogue/dialogue:shopping` | shopping | Paying in a shop | 대화(dialogue) | D 회화·상황 | 상황 회화 | 회화 단계 유지 |
| `shopping/dialogue/dialogue:shopping-exchange` | shopping | Exchanging a size | 대화(dialogue) | D 회화·상황 | 상황 회화 | 회화 단계 유지 |
| `shopping/dialogue/dialogue:shopping-pharmacy` | shopping | At a pharmacy | 대화(dialogue) | D 회화·상황 | 상황 회화 | 회화 단계 유지 |
| `stay/dialogue/dialogue:stay` | stay | Checking in | 대화(dialogue) | D 회화·상황 | 상황 회화; 이미지 X: 실사. 호텔 로비, "체크인" 글자 없음, 인물 얼굴 블러 (`assets/photos/sign-check-in.jpg` (실사)) | 회화 단계 유지; 이미지 교체·정리 검토 |
| `stay/dialogue/dialogue:stay-check-in` | stay | Checking in at the front desk | 대화(dialogue) | D 회화·상황 | 상황 회화 | 회화 단계 유지 |
| `stay/dialogue/dialogue:stay-wifi-towels` | stay | Asking for room essentials | 대화(dialogue) | D 회화·상황 | 상황 회화 | 회화 단계 유지 |
| `directions/expression/subway` | directions | 지하철 | 표현(expression) | C 일반 단어 | 일반 단어(지하철 간판 사진 차용); 이미지 P: 실사. 눈 오는 지하철 입구, "지하철입구" 세로 글자 작음 (`assets/photos/sign-subway.jpg` (실사)) | 단어/회화 단계 유지 |
| `directions/expression/museum` | directions | 박물관 | 표현(expression) | C 일반 단어 | 일반 단어 | 단어/회화 단계 유지 |
| `directions/expression/restroom` | directions | 화장실 | 표현(expression) | C 일반 단어 | 일반 단어 | 단어/회화 단계 유지 |
| `directions/dialogue/dialogue:directions` | directions | Asking for directions | 대화(dialogue) | D 회화·상황 | 상황 회화 | 회화 단계 유지 |
| `directions/dialogue/dialogue:directions-crosswalk` | directions | Finding the crosswalk | 대화(dialogue) | D 회화·상황 | 상황 회화 | 회화 단계 유지 |
| `directions/dialogue/dialogue:directions-construction` | directions | Walking around construction | 대화(dialogue) | D 회화·상황 | 상황 회화 | 회화 단계 유지 |
| `sightseeing/dialogue/dialogue:photo` | sightseeing | Asking to take a photo | 대화(dialogue) | D 회화·상황 | 상황 회화 | 회화 단계 유지 |
| `sightseeing/dialogue/dialogue:sightseeing-tickets` | sightseeing | Buying museum tickets | 대화(dialogue) | D 회화·상황 | 상황 회화 | 회화 단계 유지 |
| `sightseeing/dialogue/dialogue:sightseeing-photos` | sightseeing | Asking about photography | 대화(dialogue) | D 회화·상황 | 상황 회화 | 회화 단계 유지 |
| `everyday/expression/hello` | everyday | 안녕하세요 ★ | 표현(expression) | D 회화·상황 | 인사 표현; 이미지 U: AI. 접수대 탁상 "안녕하세요" 팻말 — 인사말을 표지로 표현 (`assets/photos/expression-hello.jpg` (AI)) | 단어/회화 단계 유지; 가짜 팻말 대신 사람·사물 장면 이미지로 교체 검토 |
| `everyday/expression/travel:slowly` | everyday | 천천히 말해 주세요 | 표현(expression) | D 회화·상황 | 요청 표현 | 단어/회화 단계 유지 |
| `everyday/expression/vocab:english` | everyday | 영어 ★ | 표현(expression) | C 일반 단어 | 일반 단어; 이미지 U: AI. 안내 데스크 "영어" 팻말 — 의미(영어 안내 창구?) 모호 (`assets/photos/expression-vocab-english.jpg` (AI)) | 단어/회화 단계 유지; 가짜 팻말 대신 사람·사물 장면 이미지로 교체 검토 |
| `everyday/dialogue/dialogue:greeting` | everyday | A simple greeting | 대화(dialogue) | D 회화·상황 | 상황 회화 | 회화 단계 유지 |
| `everyday/dialogue/dialogue:everyday-lost-phone` | everyday | A lost phone | 대화(dialogue) | D 회화·상황 | 상황 회화 | 회화 단계 유지 |
| `everyday/dialogue/dialogue:everyday-restroom` | everyday | Finding an available restroom | 대화(dialogue) | D 회화·상황 | 상황 회화 | 회화 단계 유지 |

---

## A-3. 안내 표지판(B) — 43개 카드 / 고유 38개

엄밀한 의미의 상점·시설 간판은 아니지만 여행 한국어 학습 가치가 높다. **삭제 대상이 아니다.** "안내 표지" 유형으로 구분하는 것만 제안한다. 이미지 문제가 있는 항목은 표에 함께 적었다.

| 카드 ID | 카테고리 | 표현 | 현재 분류 | 실제 분류 | 문제 | 권장 조치 |
|---|---|---|---|---|---|---|
| `restaurant/sign/sign:open` | restaurant | 영업중 | 간판(sign) | B 안내 표지 | 영업 상태 안내문 | 유지(안내 표지) |
| `restaurant/sign/sign:self-service` | restaurant | 셀프 | 간판(sign) | B 안내 표지 | "물은 셀프" 류 안내문; 이미지 X: 실사. KFC 음료대 "COLA SELF"(영문), 한글 "셀프" 없음, 브랜드 노출 (`assets/photos/sign-self-service.jpg` (실사)) | 유지(안내 표지), 사진 교체, 예문 교체 |
| `cafe/sign/sign:open` | cafe | 영업중 | 간판(sign) | B 안내 표지 | 영업 상태 안내문 | 유지(안내 표지) |
| `cafe/sign/sign:order-counter` | cafe | 주문하는 곳 | 간판(sign) | B 안내 표지 | 매장 내 위치 안내 | 유지(안내 표지) |
| `cafe/sign/sign:pickup` | cafe | 픽업 | 간판(sign) | B 안내 표지 | 매장 내 위치 안내 | 유지(안내 표지) |
| `cafe/sign/sign:takeout` | cafe | 테이크아웃 | 간판(sign) | B 안내 표지 | 창문·매장 안내 문구 | 유지(안내 표지), 포장과 같은 의미임을 단어 단계에서 연결 |
| `transport/sign/sign:exit` | transport | 출구 | 간판(sign) | B 안내 표지 | 방향·출입 안내 표지; 이미지 X: 실사. 석촌역 6번 출입구 기둥, "출구" 글자 판독 불가 (`assets/photos/sign-exit.jpg` (실사)) | 유지(안내 표지), 사진 교체 |
| `transport/sign/sign:parking` | transport | 주차 | 간판(sign) | B 안내 표지 | 시설 안내 표지(주차장) | 유지(안내 표지) |
| `transport/sign/sign:subway` | transport | 지하철 | 간판(sign) | B 안내 표지 | 지하철 입구 안내 표지; 이미지 P: 실사. 눈 오는 지하철 입구, "지하철입구" 세로 글자 작음 (`assets/photos/sign-subway.jpg` (실사)) | 유지(안내 표지) |
| `transport/sign/sign:bus-stop` | transport | 버스 정류장 | 간판(sign) | B 안내 표지 | 정류장 표지; 이미지 X: 실사. 정류장 이름판(서빙고역교차로)만, "버스 정류장" 글자 없음 (`assets/photos/sign-bus-stop.jpg` (실사)) | 유지, 사진 교체(“버스 정류장”/버스 아이콘이 읽히는 사진) |
| `transport/sign/sign:platform` | transport | 승강장 | 간판(sign) | B 안내 표지 | 역 구내 안내 표지; 이미지 X: 실사. 승강장의 역명판 "신촌", "승강장" 글자 없음 (`assets/photos/sign-platform.jpg` (실사)) | 유지, 사진 교체(“승강장” 글자 있는 사진) |
| `transport/sign/sign:transfer` | transport | 환승 | 간판(sign) | B 안내 표지 | 역 구내 안내 표지; 이미지 P: 실사. 주 표지는 "갈아타는 곳", "환승"은 개찰구 측면·배너에 작게, 2009 타임스탬프 (`assets/photos/sign-transfer.jpg` (실사)) | 유지, 사진 교체 검토(현재 "갈아타는 곳"이 주 표지) |
| `transport/sign/sign:card-top-up` | transport | 교통카드 충전 | 간판(sign) | B 안내 표지 | 기계·시설 안내 | 유지(안내 표지) |
| `transport/sign/sign:taxi-stand` | transport | 택시 승강장 | 간판(sign) | B 안내 표지 | 승차 안내 표지 | 유지(안내 표지) |
| `transport/sign/sign:boarding` | transport | 타는 곳 | 간판(sign) | B 안내 표지 | 승차 안내 표지 | 유지(안내 표지) |
| `shopping/sign/sign:open` | shopping | 영업중 | 간판(sign) | B 안내 표지 | 영업 상태 안내문 | 유지(안내 표지) |
| `shopping/sign/sign:discount` | shopping | 할인 | 간판(sign) | B 안내 표지 | 판촉 안내문 | 유지(안내 표지) |
| `shopping/sign/sign:cashier` | shopping | 계산대 | 간판(sign) | B 안내 표지 | 매장 내 위치 안내 | 유지(안내 표지) |
| `shopping/sign/sign:tax-free` | shopping | 면세 | 간판(sign) | B 안내 표지 | 면세 안내 표지(면세점이면 A) | 유지(안내 표지) |
| `stay/sign/sign:front-desk` | stay | 프런트 | 간판(sign) | B 안내 표지 | 시설 내 위치 안내 | 유지(안내 표지) |
| `stay/sign/sign:elevator` | stay | 엘리베이터 | 간판(sign) | B 안내 표지 | 시설 안내 표지; 이미지 P: 실사. 지하철 통로 표지 속 "엘리베이터" 작음, 썸네일 식별 어려움 (`assets/photos/sign-elevator.jpg` (실사)) | 유지(안내 표지) |
| `stay/sign/sign:emergency-stairs` | stay | 비상계단 | 간판(sign) | B 안내 표지 | 안전 표지 | 유지(안내 표지) |
| `stay/sign/sign:non-smoking-room` | stay | 금연 객실 | 간판(sign) | B 안내 표지 | 객실 안내 표지 | 유지(안내 표지), 연결 단어 교체 |
| `directions/sign/sign:exit` | directions | 출구 | 간판(sign) | B 안내 표지 | 방향·출입 안내 표지; 이미지 X: 실사. 석촌역 6번 출입구 기둥, "출구" 글자 판독 불가 (`assets/photos/sign-exit.jpg` (실사)) | 유지(안내 표지), 사진 교체 |
| `directions/sign/sign:parking` | directions | 주차 | 간판(sign) | B 안내 표지 | 시설 안내 표지(주차장) | 유지(안내 표지) |
| `directions/sign/sign:entrance` | directions | 입구 | 간판(sign) | B 안내 표지 | 출입 안내 표지 | 유지(안내 표지) |
| `directions/sign/sign:information` | directions | 안내 | 간판(sign) | B 안내 표지 | 안내 데스크 표지 | 유지(안내 표지) |
| `directions/sign/sign:crosswalk` | directions | 횡단보도 | 간판(sign) | B 안내 표지 | 교통 표지 | 유지(안내 표지) |
| `directions/sign/sign:underpass` | directions | 지하도 | 간판(sign) | B 안내 표지 | 보행 안내 표지 | 유지(안내 표지) |
| `directions/sign/sign:this-way` | directions | 이쪽 | 간판(sign) | B 안내 표지 | 방향 안내(대상 없는 단독 "이쪽"은 드묾); 이미지 U: AI. 대상 없는 단독 "이쪽 →" 표지(경미) (`assets/photos/sign-this-way.jpg` (AI)) | 유지 가능, "나가는 곳 →"처럼 대상이 있는 표지로 보완 |
| `directions/sign/sign:construction` | directions | 공사 중 | 간판(sign) | B 안내 표지 | 공사 안내 표지 | 유지(안내 표지) |
| `sightseeing/sign/sign:opening-hours` | sightseeing | 운영 시간 | 간판(sign) | B 안내 표지 | 운영 안내문 | 유지(안내 표지) |
| `sightseeing/sign/sign:closed` | sightseeing | 휴관 | 간판(sign) | B 안내 표지 | 운영 안내문 | 유지(안내 표지) |
| `sightseeing/sign/sign:photos-allowed` | sightseeing | 사진 촬영 가능 | 간판(sign) | B 안내 표지 | 행동 안내 표지 | 유지(안내 표지) |
| `sightseeing/sign/sign:no-photos` | sightseeing | 촬영 금지 | 간판(sign) | B 안내 표지 | 금지 표지 | 유지(안내 표지) |
| `sightseeing/sign/sign:exhibition` | sightseeing | 전시실 | 간판(sign) | B 안내 표지 | 시설 내 공간 명칭 표지 | 유지(안내 표지) |
| `everyday/sign/sign:information` | everyday | 안내 | 간판(sign) | B 안내 표지 | 안내 데스크 표지 | 유지(안내 표지) |
| `everyday/sign/sign:restroom` | everyday | 화장실 | 간판(sign) | B 안내 표지 | 시설 안내 표지 | 유지(안내 표지) |
| `everyday/sign/sign:men` | everyday | 남자 | 간판(sign) | B 안내 표지 | 시설 안내 표지 | 유지(안내 표지) |
| `everyday/sign/sign:women` | everyday | 여자 | 간판(sign) | B 안내 표지 | 시설 안내 표지 | 유지(안내 표지) |
| `everyday/sign/sign:occupied` | everyday | 사용 중 | 간판(sign) | B 안내 표지 | 상태 표시; 이미지 P: AI. 화장실 잠금 표시 "사용 중" — 썸네일에서 글자 작음 (`assets/photos/sign-occupied.jpg` (AI)) | 유지(안내 표지) |
| `everyday/sign/sign:emergency-exit` | everyday | 비상구 | 간판(sign) | B 안내 표지 | 안전 표지 | 유지(안내 표지) |
| `everyday/sign/sign:no-smoking` | everyday | 금연 | 간판(sign) | B 안내 표지 | 금지 표지 | 유지(안내 표지), 연결 단어 전면 교체 |

---

## A-4. E — 간판으로 보기 어려운 이미지

### A-4-1. 이미지에 학습 표현이 없거나 판독 불가(X) — 이미지 11장, 카드 16개

| 이미지 파일 | 출처 | 이미지 내용 | 연결 카드 | 학습 표현 | 권장 조치 |
|---|---|---|---|---|---|
| `assets/photos/sign-gimbap.jpg` | 실사 | 실사. 김밥 접시 음식 사진, 간판·문구 없음 | `restaurant/sign/sign:gimbap` | 김밥 | 학습 표현이 크게 보이는 실제 간판·표지 사진으로 교체(또는 C로 재분류 시 장면 이미지로 전환) |
| `assets/photos/sign-menu.jpg` | 실사 | 실사. 영문 메뉴판(COFFEE/HAND DRIP/PASTA), 한글 "메뉴" 없음 | `restaurant/sign/sign:menu`, `cafe/sign/sign:menu` | 메뉴 | 학습 표현이 크게 보이는 실제 간판·표지 사진으로 교체(또는 C로 재분류 시 장면 이미지로 전환) |
| `assets/photos/sign-snack-shop.jpg` | 실사 | 실사. "나도먹고너도먹고" 상호·오뎅·호떡, "분식" 글자 없음 | `restaurant/sign/sign:snack-shop` | 분식 | 학습 표현이 크게 보이는 실제 간판·표지 사진으로 교체(또는 C로 재분류 시 장면 이미지로 전환) |
| `assets/photos/sign-self-service.jpg` | 실사 | 실사. KFC 음료대 "COLA SELF"(영문), 한글 "셀프" 없음, 브랜드 노출 | `restaurant/sign/sign:self-service` | 셀프 | 학습 표현이 크게 보이는 실제 간판·표지 사진으로 교체(또는 C로 재분류 시 장면 이미지로 전환) |
| `assets/photos/sign-cafe.jpg` | 실사 | 실사. "Coffee shop 프린세스" 돌출 간판, "카페" 글자 없음 | `cafe/sign/sign:cafe` | 카페 | 학습 표현이 크게 보이는 실제 간판·표지 사진으로 교체(또는 C로 재분류 시 장면 이미지로 전환) |
| `assets/photos/sign-exit.jpg` | 실사 | 실사. 석촌역 6번 출입구 기둥, "출구" 글자 판독 불가 | `transport/sign/sign:exit`, `transport/dialogue/dialogue:transport`, `directions/sign/sign:exit` | Finding an exit, 출구 | 학습 표현이 크게 보이는 실제 간판·표지 사진으로 교체(또는 C로 재분류 시 장면 이미지로 전환) |
| `assets/photos/sign-bus-stop.jpg` | 실사 | 실사. 정류장 이름판(서빙고역교차로)만, "버스 정류장" 글자 없음 | `transport/sign/sign:bus-stop` | 버스 정류장 | 학습 표현이 크게 보이는 실제 간판·표지 사진으로 교체(또는 C로 재분류 시 장면 이미지로 전환) |
| `assets/photos/sign-platform.jpg` | 실사 | 실사. 승강장의 역명판 "신촌", "승강장" 글자 없음 | `transport/sign/sign:platform` | 승강장 | 학습 표현이 크게 보이는 실제 간판·표지 사진으로 교체(또는 C로 재분류 시 장면 이미지로 전환) |
| `assets/photos/sign-ticket-office.jpg` | 실사 | 실사. 버스터미널 대합실 원경, "매표소" 판독 불가 | `transport/sign/sign:ticket-office`, `sightseeing/sign/sign:ticket-office` | 매표소 | 학습 표현이 크게 보이는 실제 간판·표지 사진으로 교체(또는 C로 재분류 시 장면 이미지로 전환) |
| `assets/photos/sign-check-in.jpg` | 실사 | 실사. 호텔 로비, "체크인" 글자 없음, 인물 얼굴 블러 | `stay/sign/sign:check-in`, `stay/dialogue/dialogue:stay` | Checking in, 체크인 | 학습 표현이 크게 보이는 실제 간판·표지 사진으로 교체(또는 C로 재분류 시 장면 이미지로 전환) |
| `assets/photos/sign-breakfast.jpg` | 실사 | 실사. 아침 식사 접시(영문 신문), 간판·문구 없음 | `stay/sign/sign:breakfast` | 조식 | 학습 표현이 크게 보이는 실제 간판·표지 사진으로 교체(또는 C로 재분류 시 장면 이미지로 전환) |

### A-4-2. 문구는 정확하지만 실제 간판처럼 보이지 않는 연출(U) — 이미지 15장, 카드 16개

| 이미지 파일 | 출처 | 이미지 내용 | 연결 카드 | 학습 표현 | 권장 조치 |
|---|---|---|---|---|---|
| `assets/photos/sign-takeaway.jpg` | AI | AI. 카운터 탁상 "포장" 팻말 — 실제는 "포장 가능/포장 주문" 문구가 일반적 | `restaurant/sign/sign:takeaway`, `cafe/sign/sign:takeaway` | 포장 | 실제로 존재하는 형태의 표지로 다시 생성하거나, 단어·회화는 사람·사물 장면으로 교체 |
| `assets/photos/sign-dine-in.jpg` | AI | AI. 벽에 단독 "매장 식사" 간판 — 실제로는 거의 볼 수 없는 형태 | `restaurant/sign/sign:dine-in` | 매장 식사 | 실제로 존재하는 형태의 표지로 다시 생성하거나, 단어·회화는 사람·사물 장면으로 교체 |
| `assets/photos/expression-vocab-side-dish.jpg` | AI | AI. 반찬 옆 "반찬" 탁상 팻말 — 현실에 없는 표지 | `restaurant/expression/vocab:side-dish` | 반찬 | 실제로 존재하는 형태의 표지로 다시 생성하거나, 단어·회화는 사람·사물 장면으로 교체 |
| `assets/photos/dialogue-dialogue-takeaway.jpg` | AI | AI. 직원 대사 "드시고 가세요?"가 카운터 팻말로 인쇄됨 | `restaurant/dialogue/dialogue:takeaway` | Ordering to go | 실제로 존재하는 형태의 표지로 다시 생성하거나, 단어·회화는 사람·사물 장면으로 교체 |
| `assets/photos/expression-vocab-hot.jpg` | AI | AI. 휴대폰 화면에 사전형 "뜨겁다" — 실제 발화·표지 아님 | `cafe/expression/vocab:hot` | 뜨겁다 | 실제로 존재하는 형태의 표지로 다시 생성하거나, 단어·회화는 사람·사물 장면으로 교체 |
| `assets/photos/dialogue-dialogue-cafe-milk.jpg` | AI | AI. 매장 테이블·머그잔 장면 — 대화는 "포장해 주세요"로 끝나 상황 충돌 | `cafe/dialogue/dialogue:cafe-milk` | Milk and sugar | 실제로 존재하는 형태의 표지로 다시 생성하거나, 단어·회화는 사람·사물 장면으로 교체 |
| `assets/photos/expression-travel-airport.jpg` | AI | AI. 캐리어 위 "공항에 가고 싶어요" 팻말 — 비현실적 배치 | `transport/expression/travel:airport` | 공항에 가고 싶어요 | 실제로 존재하는 형태의 표지로 다시 생성하거나, 단어·회화는 사람·사물 장면으로 교체 |
| `assets/photos/sign-exchange.jpg` | AI | AI. 탁상 "교환" 팻말 — 실제는 "교환·환불" 안내가 일반적(경미) | `shopping/sign/sign:exchange` | 교환 | 실제로 존재하는 형태의 표지로 다시 생성하거나, 단어·회화는 사람·사물 장면으로 교체 |
| `assets/photos/sign-refund.jpg` | AI | AI. 탁상 "환불" 팻말 — 실제는 "교환·환불" 안내가 일반적(경미) | `shopping/sign/sign:refund` | 환불 | 실제로 존재하는 형태의 표지로 다시 생성하거나, 단어·회화는 사람·사물 장면으로 교체 |
| `assets/photos/sign-check-out.jpg` | AI | AI. 탁상 "체크아웃" + 침대→ 아이콘 — 아이콘 의미 혼동 | `stay/sign/sign:check-out` | 체크아웃 | 실제로 존재하는 형태의 표지로 다시 생성하거나, 단어·회화는 사람·사물 장면으로 교체 |
| `assets/photos/sign-guest-room.jpg` | AI | AI. 객실 문 옆 "객실" 명판 — 실제 객실은 호수로 표시 | `stay/sign/sign:guest-room` | 객실 | 실제로 존재하는 형태의 표지로 다시 생성하거나, 단어·회화는 사람·사물 장면으로 교체 |
| `assets/photos/sign-this-way.jpg` | AI | AI. 대상 없는 단독 "이쪽 →" 표지(경미) | `directions/sign/sign:this-way` | 이쪽 | 실제로 존재하는 형태의 표지로 다시 생성하거나, 단어·회화는 사람·사물 장면으로 교체 |
| `assets/photos/sign-park.jpg` | AI | AI. 이름 없는 "공원" 표지석 — 실제는 "○○공원"(경미) | `sightseeing/sign/sign:park` | 공원 | 실제로 존재하는 형태의 표지로 다시 생성하거나, 단어·회화는 사람·사물 장면으로 교체 |
| `assets/photos/expression-hello.jpg` | AI | AI. 접수대 탁상 "안녕하세요" 팻말 — 인사말을 표지로 표현 | `everyday/expression/hello` | 안녕하세요 | 실제로 존재하는 형태의 표지로 다시 생성하거나, 단어·회화는 사람·사물 장면으로 교체 |
| `assets/photos/expression-vocab-english.jpg` | AI | AI. 안내 데스크 "영어" 팻말 — 의미(영어 안내 창구?) 모호 | `everyday/expression/vocab:english` | 영어 | 실제로 존재하는 형태의 표지로 다시 생성하거나, 단어·회화는 사람·사물 장면으로 교체 |

### A-4-3. 문구가 일부·작아 썸네일에서 식별이 어려움(P) — 이미지 5장, 카드 8개

| 이미지 파일 | 출처 | 이미지 내용 | 연결 카드 | 학습 표현 | 권장 조치 |
|---|---|---|---|---|---|
| `assets/photos/sign-coffee.jpg` | 실사 | 실사. 커피 트럭 "카톡커피 TAKI OUT COFFEE" — "커피"는 상호의 일부 | `cafe/sign/sign:coffee`, `cafe/dialogue/dialogue:coffee` | Ordering a coffee, 커피 | 문구가 크게 보이도록 다시 자르거나 교체 |
| `assets/photos/sign-subway.jpg` | 실사 | 실사. 눈 오는 지하철 입구, "지하철입구" 세로 글자 작음 | `transport/sign/sign:subway`, `directions/expression/subway` | 지하철 | 문구가 크게 보이도록 다시 자르거나 교체 |
| `assets/photos/sign-transfer.jpg` | 실사 | 실사. 주 표지는 "갈아타는 곳", "환승"은 개찰구 측면·배너에 작게, 2009 타임스탬프 | `transport/sign/sign:transfer`, `transport/dialogue/dialogue:transport-transfer` | Finding a transfer platform, 환승 | 문구가 크게 보이도록 다시 자르거나 교체 |
| `assets/photos/sign-elevator.jpg` | 실사 | 실사. 지하철 통로 표지 속 "엘리베이터" 작음, 썸네일 식별 어려움 | `stay/sign/sign:elevator` | 엘리베이터 | 문구가 크게 보이도록 다시 자르거나 교체 |
| `assets/photos/sign-occupied.jpg` | AI | AI. 화장실 잠금 표시 "사용 중" — 썸네일에서 글자 작음 | `everyday/sign/sign:occupied` | 사용 중 | 문구가 크게 보이도록 다시 자르거나 교체 |

### A-4-4. 테스트 전용 그래픽 표지

종합 테스트의 간판 문항 80개는 레슨 사진 대신 `Word.image`를 보여준다. 대부분 `assets/signs/expanded/*.svg` 58개다. 한국어는 정확하지만 **실제 간판이 아니라 합성 그래픽**이다. 나머지는 예전 AI 간판 이미지 `assets/signs/sign-0~5.jpg` 6장이며, 커피·김밥·약국·편의점·출구·주차 간판이 크게 보이고 일부는 잘라서 보여준다. 자세한 내용은 감사 문서 7장 T2에 있다.

---

## A 해당(실제 간판) — 참고용 16개 카드 / 고유 13개

| 카드 ID | 표현 | 이미지 | 이미지 판정 |
|---|---|---|---|
| `restaurant/sign/sign:restaurant` | 식당 | `assets/photos/sign-restaurant.jpg` (실사) | OK — 실사. "프랑스 식당 Salon de Choonja" 라이트박스 |
| `restaurant/sign/sign:snack-shop` | 분식 | `assets/photos/sign-snack-shop.jpg` (실사) | X — 실사. "나도먹고너도먹고" 상호·오뎅·호떡, "분식" 글자 없음 |
| `cafe/sign/sign:cafe` | 카페 | `assets/photos/sign-cafe.jpg` (실사) | X — 실사. "Coffee shop 프린세스" 돌출 간판, "카페" 글자 없음 |
| `transport/sign/sign:ticket-office` | 매표소 | `assets/photos/sign-ticket-office.jpg` (실사) | X — 실사. 버스터미널 대합실 원경, "매표소" 판독 불가 |
| `shopping/sign/sign:pharmacy` | 약국 | `assets/photos/sign-pharmacy.jpg` (AI) | OK — AI. 녹십자 "약국" 간판 |
| `shopping/sign/sign:store` | 편의점 | `assets/photos/sign-store.jpg` (AI) | OK — AI. "편의점" 간판(상호 없음) |
| `stay/sign/sign:hotel` | 호텔 | `assets/photos/sign-hotel.jpg` (AI) | OK — AI. "호텔" 간판(상호 없음) |
| `directions/sign/sign:pharmacy` | 약국 | `assets/photos/sign-pharmacy.jpg` (AI) | OK — AI. 녹십자 "약국" 간판 |
| `directions/sign/sign:store` | 편의점 | `assets/photos/sign-store.jpg` (AI) | OK — AI. "편의점" 간판(상호 없음) |
| `sightseeing/sign/sign:ticket-office` | 매표소 | `assets/photos/sign-ticket-office.jpg` (실사) | X — 실사. 버스터미널 대합실 원경, "매표소" 판독 불가 |
| `sightseeing/sign/sign:tourist-information` | 관광 안내소 | `assets/photos/sign-tourist-information.jpg` (AI) | OK — AI. 한옥형 "관광 안내소" |
| `sightseeing/sign/sign:museum` | 박물관 | `assets/photos/sign-museum.jpg` (AI) | OK — AI. 석재 "박물관" 표지석 |
| `sightseeing/sign/sign:park` | 공원 | `assets/photos/sign-park.jpg` (AI) | U — AI. 이름 없는 "공원" 표지석 — 실제는 "○○공원"(경미) |
| `everyday/sign/sign:lost-property` | 분실물 센터 | `assets/photos/sign-lost-property.jpg` (AI) | OK — AI. "분실물 센터" 창구 |
| `everyday/sign/sign:police-station` | 경찰서 | `assets/photos/sign-police-station.jpg` (AI) | OK — AI. "경찰서" 간판 |
| `everyday/sign/sign:hospital` | 병원 | `assets/photos/sign-hospital.jpg` (AI) | OK — AI. "+ 병원" 간판(병원명 없음) |
