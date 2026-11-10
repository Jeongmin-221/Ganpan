# 카드 확인 문제(미니 테스트) — 2026-11-11

모든 학습 카드는 이제 4단계다: **간판 → 관련 단어 → 실전 회화 → 확인 문제 1개 → 카드 완료**.

- 문제 정의: `flutter_app/lib/data/sign_curriculum.dart` (`CardQuiz`, `cardQuizzes`)
- 화면: `flutter_app/lib/reference/reference_card_quiz.dart` (`CardQuizView`)
- 테스트: `flutter_app/test/card_quiz_test.dart`
- 화면 자료(위젯 테스트 렌더, 한국어 UI): `docs/screenshots/card-quiz-states.png` — 간판/단어/회화 유형별 질문·오답·정답 상태. 테스트 환경 렌더라 SOS 라벨 등 일부 영문 글꼴이 빈 상자로 보인다. 실제 기기 화면 아님.

## 동작

| 상태 | 화면 |
|---|---|
| 질문 | 상단 "4/4단계 · 확인 문제", 질문, 내용(간판 사진 / 단어 / 상대방 대사), 큰 선택지 3개, **정답 확인**(선택 전 흐리게 비활성). 아래쪽 **학습 완료**도 정답 전에는 흐리게 비활성 |
| 선택 | 선택한 버튼 강조, 다른 선택지로 바꿀 수 있음 |
| 오답 | 고른 선택지 빨간 테두리와 ✕, "다시 생각해 보세요!" + 유형별 짧은 힌트. 다른 답을 고르면 바로 다시 시도. 저장되는 것 없음 |
| 오답 2번 | 정답 선택지에 초록 테두리 표시 + "정답을 표시했어요. 골라서 확인해 보세요." 그래도 직접 골라서 확인해야 통과(보기만 해서는 완료 안 됨) |
| 정답 | 초록 테두리와 ✓, "정답이에요!" 체크 아이콘 260ms 확대 애니메이션(동작 줄이기 설정 시 없음). 선택지 잠김, **학습 완료** 활성화 |
| 학습 완료 | 'quiz' 단계를 저장하면서 카드 완료(기존 완료 화면, 진행률, 오늘 학습 수) |

- 정답 판정은 표시 순서가 아니라 선택지 ID(간판 ID, 단어 ID, 대화 줄 ID)로 한다. 표시 순서는 카드마다 고정된 회전.
- 같은 선택에 대해 정답 확인은 한 번만 처리된다(반복 탭 무시). 정답 후에는 선택지를 바꿀 수 없다.
- 완료한 카드를 다시 볼 때는 문제를 풀지 않아도 목록으로 돌아갈 수 있다.
- 간판 유형은 글자가 읽히는 사진(`PhotoReview.verified`)이 있는 카드에만 냈다. SVG 그림은 쓰지 않는다.

## 진행률과 기존 기록

- 카드 단계: 간판 25% · 단어 50% · 회화 75% · 확인 문제 100%. 그리드는 `0/4`~`4/4`.
- 저장 형식은 그대로다(`ganpan.integrated.learning.v1`). 별도 데이터 변환이 필요 없어 반복 실행에 안전하다.
  - **이미 완료한 카드**는 완료 목록에 있으므로 그대로 완료(4/4)로 표시된다. 다시 풀 필요 없음.
  - **진행 중이던 카드**는 저장된 단계(간판·단어·회화)가 유지되고 다음 단계부터 이어진다. 회화까지 마친 기록은 3/4로, 확인 문제만 남는다(3단계 기록을 완료로 잘못 보지 않음).
  - 컬렉션(획득), 완료일, 종합 테스트 기록은 바뀌지 않는다.
- 카테고리 종합 테스트는 그대로다(문항 구성·해금 조건·보상 동일). 카드 확인 문제와 별개.

## 38개 카드 문제 목록

유형 분포: A 간판 의미 14 · B 관련 단어 16 · C 실전 회화 8. 선택지는 모두 학습한 콘텐츠이며, 6개 언어 모두에서 세 선택지의 표시 문구가 서로 다름을 테스트로 확인했다. 회화 유형 선택지는 한국어 문장이라 언어와 무관하다.

| # | 카드 | 유형 | 문제(보여주는 것) | 정답 | 오답 |
|---|---|---|---|---|---|
| 1 | 식당 `restaurant/sign/sign:restaurant` | A 간판 의미 | 사진 `assets/photos/sign-restaurant.jpg` | 식당 = Restaurant | 호텔 = Hotel / 카페 = Cafe |
| 2 | 분식 `restaurant/sign/sign:snack-shop` | C 실전 회화 | 상대: 드시고 가세요? | 아니요, 포장해 주세요. | 지금 영업해요? / 물은 어디 있어요? |
| 3 | 셀프 `restaurant/sign/sign:self-service` | B 관련 단어 | '반찬'의 뜻 | 반찬 = Side dish | 숟가락 = Spoon / 물 = Water |
| 4 | 영업중 `restaurant/sign/sign:open` | A 간판 의미 | 사진 `assets/photos/sign-open.jpg` | 영업중 = Open for business | 면세 = Tax-free / 할인 = Discount |
| 5 | 카페 `cafe/sign/sign:cafe` | B 관련 단어 | '디카페인'의 뜻 | 디카페인 = Decaf | 아이스 = Iced (cold drink) / 포장 = Takeaway / to go |
| 6 | 주문하는 곳 `cafe/sign/sign:order-counter` | C 실전 회화 | 상대: 어떤 크기로 드릴까요? | 작은 걸로요. 얼음은 조금만 넣어 주세요. | 아니요, 포장이요. 영수증도 주세요. / 감사합니다. 빨대는 어디 있어요? |
| 7 | 픽업 `cafe/sign/sign:pickup` | A 간판 의미 | 사진 `assets/photos/sign-pickup.jpg` | 픽업 = Pick-up counter | 계산대 = Checkout counter / 주문하는 곳 = Order counter |
| 8 | 출구 `transport/sign/sign:exit` | A 간판 의미 | 사진 `assets/signs/sign-4.jpg` | 출구 = Exit | 환승 = Transfer / 입구 = Entrance |
| 9 | 지하철 `transport/sign/sign:subway` | B 관련 단어 | '호선'의 뜻 | 호선 = (Subway) line number | 방면 = Bound for (direction of a line) / 노선 = Route |
| 10 | 환승 `transport/sign/sign:transfer` | B 관련 단어 | '승강장'의 뜻 | 승강장 = Platform | 층 = Floor of a building / 방향 = Direction |
| 11 | 타는 곳 `transport/sign/sign:boarding` | B 관련 단어 | '막차'의 뜻 | 막차 = Last service | 방면 = Bound for (direction of a line) / 첫차 = First service |
| 12 | 교통카드 충전 `transport/sign/sign:card-top-up` | C 실전 회화 | 상대: 얼마를 충전하시겠어요? | 만 원 충전해 주세요. | 명동까지 가 주세요. / 막차는 몇 시예요? |
| 13 | 버스 정류장 `transport/sign/sign:bus-stop` | B 관련 단어 | '공항'의 뜻 | 공항 = Airport | 택시 = Taxi / 버스 = Bus |
| 14 | 택시 승강장 `transport/sign/sign:taxi-stand` | A 간판 의미 | 사진 `assets/photos/sign-taxi-stand.jpg` | 택시 승강장 = Taxi stand | 교통카드 충전 = Transport card top-up / 버스 정류장 = Bus stop |
| 15 | 약국 `shopping/sign/sign:pharmacy` | B 관련 단어 | '처방전'의 뜻 | 처방전 = Prescription | 영수증 = Receipt / 감기약 = Cold medicine |
| 16 | 편의점 `shopping/sign/sign:store` | A 간판 의미 | 사진 `assets/photos/sign-store.jpg` | 편의점 = Convenience store | 계산대 = Checkout counter / 약국 = Pharmacy |
| 17 | 계산대 `shopping/sign/sign:cashier` | A 간판 의미 | 사진 `assets/photos/sign-cashier.jpg` | 계산대 = Checkout counter | 할인 = Discount / 면세 = Tax-free |
| 18 | 할인 `shopping/sign/sign:discount` | B 관련 단어 | '세일'의 뜻 | 세일 = Sale | 가격 = Price / 사이즈 = Clothing size |
| 19 | 면세 `shopping/sign/sign:tax-free` | C 실전 회화 | 상대: 네, 여권 있으세요? | 네, 여기 있어요. | 다른 사이즈도 있어요? / 네, 하나 주세요. |
| 20 | 호텔 `stay/sign/sign:hotel` | C 실전 회화 | 상대: 여권 좀 보여 주시겠어요? | 네, 여기요. 조식은 몇 시부터예요? | 실례합니다. 엘리베이터가 어디에 있어요? / 수건 한 장 더 받을 수 있을까요? |
| 21 | 프런트 `stay/sign/sign:front-desk` | B 관련 단어 | '비밀번호'의 뜻 | 비밀번호 = Password | 와이파이 = Wi-Fi / 수건 = Towel |
| 22 | 엘리베이터 `stay/sign/sign:elevator` | B 관련 단어 | '올라가다'의 뜻 | 올라가다 = To go up | 층 = Floor of a building / 내려가다 = To go down |
| 23 | 입구 `directions/sign/sign:entrance` | A 간판 의미 | 사진 `assets/photos/sign-entrance.jpg` | 입구 = Entrance | 지하도 = Underpass / 출구 = Exit |
| 24 | 횡단보도 `directions/sign/sign:crosswalk` | A 간판 의미 | 사진 `assets/photos/sign-crosswalk.jpg` | 횡단보도 = Crosswalk | 지하도 = Underpass / 공사 중 = Under construction |
| 25 | 지하도 `directions/sign/sign:underpass` | B 관련 단어 | '건너편'의 뜻 | 건너편 = Across the street (other side) | 계단 = Stairs / 근처 = Nearby |
| 26 | 공사 중 `directions/sign/sign:construction` | B 관련 단어 | '돌아가다'의 뜻 | 돌아가다 = To go around (take a detour) | 길 = Road / way / 건너편 = Across the street (other side) |
| 27 | 안내 `directions/sign/sign:information` | A 간판 의미 | 사진 `assets/photos/sign-information.jpg` | 안내 = Information | 횡단보도 = Crosswalk / 입구 = Entrance |
| 28 | 매표소 `sightseeing/sign/sign:ticket-office` | C 실전 회화 | 상대: 성인 두 분이세요? | 네. 입장료가 얼마예요? | 영상도 안 돼요? / 지금 특별 전시도 해요? |
| 29 | 관광 안내소 `sightseeing/sign/sign:tourist-information` | B 관련 단어 | '추천'의 뜻 | 추천 = Recommendation | 관광지 = Tourist attraction / 전시 = Exhibition |
| 30 | 박물관 `sightseeing/sign/sign:museum` | A 간판 의미 | 사진 `assets/photos/sign-museum.jpg` | 박물관 = Museum | 매표소 = Ticket office / 관광 안내소 = Tourist information |
| 31 | 사진 촬영 가능 `sightseeing/sign/sign:photos-allowed` | A 간판 의미 | 사진 `assets/photos/sign-photos-allowed.jpg` | 사진 촬영 가능 = Photography allowed | 촬영 금지 = No photography / 금연 = No smoking |
| 32 | 촬영 금지 `sightseeing/sign/sign:no-photos` | B 관련 단어 | '영상'의 뜻 | 영상 = Video | 플래시 = Flash / 사진 = Photo |
| 33 | 화장실 `everyday/sign/sign:restroom` | A 간판 의미 | 사진 `assets/photos/sign-restroom.jpg` | 화장실 = Restroom | 비상구 = Emergency exit / 분실물 센터 = Lost property office |
| 34 | 분실물 센터 `everyday/sign/sign:lost-property` | C 실전 회화 | 상대: 어디에서 잃어버리셨어요? | 2호선 지하철에서요. | 비상구가 어디예요? / 흡연 구역은 어디예요? |
| 35 | 경찰서 `everyday/sign/sign:police-station` | B 관련 단어 | '신고'의 뜻 | 신고 = Report (to the police) | 지갑 = Wallet / 경찰 = Police |
| 36 | 병원 `everyday/sign/sign:hospital` | C 실전 회화 | 상대: 네, 먼저 접수해 주세요. 여권 있으세요? | 네, 여기 있어요. | 여기서 담배 피워도 돼요? / 실례합니다. 화장실을 이용해도 되나요? |
| 37 | 비상구 `everyday/sign/sign:emergency-exit` | A 간판 의미 | 사진 `assets/photos/sign-emergency-exit.jpg` | 비상구 = Emergency exit | 화장실 = Restroom / 금연 = No smoking |
| 38 | 금연 `everyday/sign/sign:no-smoking` | B 관련 단어 | '흡연 구역'의 뜻 | 흡연 구역 = Smoking area | 담배 = Cigarette / 화재 = Fire (emergency) |

## 6개 언어

새 화면 문구 10개(단계 이름, 단어 질문, 회화 질문, 정답 확인, 정답/오답, 힌트 3개, 정답 표시 안내)를 영어·한국어·일본어·중국어 간체·대만 번체·홍콩 번체로 작성했다(`flutter_app/tool/submission_messages.tsv`). 선택지 의미는 기존 6개 언어 콘텐츠 번역을 그대로 쓴다. 원어민 검토는 하지 않았다.

함께 고친 것: 포장 카드 장소 설명의 홍콩 번체 `咖啡店窗户上` → `咖啡店窗戶上` (`flutter_app/tool/traditional_zh.tsv` m130의 홍콩 열만).

## 간판 이미지 8장 — 미완료

이 작업 환경에는 이미지 생성 도구가 없어 분식·셀프·카페·버스 정류장·매표소·엘리베이터·지하철·환승 8장을 만들지 않았다. 지시대로 외부 이미지 검색이나 다른 대체 이미지는 쓰지 않았다. 카드 연결과 기존 98장은 그대로다(교체 대상 6장은 계속 연습용 그림, 지하철·환승은 기존 사진). 이미지 생성 기능이 있는 환경에서 `docs/SIGN_CURRICULUM.md`의 교체 목록대로 만든 뒤 `PhotoReview`를 `verified`로 바꾸면 레슨·간판 탭·종합 테스트·확인 문제(간판 유형)에 바로 쓰인다.

## 검증

| 항목 | 결과 |
|---|---|
| 38개 카드 각 1문제, 정답 1개, 선택지 3개, 6개 언어 표시 문구 중복 없음 | PASS (단위 테스트) |
| 학습한 내용만 출제, 간판 유형은 판독 가능한 사진 | PASS (단위 테스트) |
| 선택·오답 재시도·반복 탭 무시·정답 표시·정답 후 잠금·완료 | PASS (위젯 테스트) |
| 기존 완료 유지, 3단계 기록 이어하기, 재실행 복구, 종합 테스트 문항 수 불변 | PASS (단위·위젯 테스트) |
| 전체 테스트 | 412 통과 / 18 실패 — 18개는 모두 이번 작업 이전부터 있던 실패, 새 실패 0 |
| 정적 분석 | 문제 없음 |
| 디버그 APK | 에셋 222/222, 패키징 24/24 클래스(`tool/check_apk_packaging.py`), `.gguf` 미포함 |
| 실기기 동작·애니메이션 체감·TTS | **NOT TESTED** |
| 이미지 8장 | **NOT DONE** (이미지 생성 도구 없음) |
