# Traversation 간판 중심 학습 커리큘럼

2026-11-11. 카드 하나가 하나의 여행 장면이다: **간판 → 그 장소에서 쓰는 단어 → 그 장소의 짧은 실전 회화**.
근거: `docs/SIGN_CONTENT_FULL_AUDIT.md`, `docs/NON_SIGN_CONTENT_LIST.md`(2026-11-10 감사).

- 정의: `flutter_app/lib/data/sign_curriculum.dart` (`signCurriculum`, `retiredCards`, `signLessonPhotoOverrides`)
- 단어·회화 원문과 6개 언어 번역: `flutter_app/tool/expanded_vocabulary.tsv`, `flutter_app/tool/expanded_dialogues.json`
  → `tool/generate_expanded_content.py`, `tool/generate_localization.py`, `flutter gen-l10n`으로 생성
- 검증: `flutter_app/test/sign_curriculum_test.dart`

## 요약

| 항목 | 이전 | 이후 |
|---|---:|---:|
| 학습 카드 | 115 | **38** |
| 실제 간판(장소) 카드 | 16 | 12 |
| 안내 표지 카드 | 43 | 26 |
| 일반 단어를 간판으로 둔 카드 | 21 | **0** |
| 독립 표현·대화 카드 | 35 | **0** (각 카드의 2·3단계로 통합) |
| 카드 단계 | 1~3단계(간판/단어/예문 또는 대화) | 모든 카드 3단계: 간판 → 단어 2~4개 → 회화 2~4줄 |
| 새 단어 / 새 회화 | — | 43개 / 28개 (기존 회화 10개 재사용, 약국 회화 수정) |

카드 ID는 모두 이전 레이아웃에 있던 ID이다(`{category}/sign/{signId}`). 그래서 남은 카드의 완료·컬렉션 기록이 그대로 이어진다.

## 카드 목록 — 카테고리별 단어와 회화

### 식당 (restaurant) — 4장

**1. 식당** · Restaurant · 간판 · `restaurant/sign/sign:restaurant`  
이미지: `assets/photos/sign-restaurant.jpg` — ✅ 판독 가능  
단어: 자리(Seat / table), 메뉴(Menu), 주문(Order), 계산(Payment / checkout)  
회화 «Getting a table» `dialogue:card-restaurant`
> Traveler: 두 명인데 자리 있어요? — There are two of us. Do you have a table?  
> Staff: 네, 이쪽으로 앉으세요. — Yes, please sit over here.  
> Traveler: 메뉴판 좀 주세요. — Could I have the menu, please?  

**2. 분식** · Snack bar (bunsik shop) · 간판 · `restaurant/sign/sign:snack-shop`  
이미지: `assets/photos/sign-snack-shop.jpg` — ✕ 교체 필요(연습용 그림 표시, 테스트는 사진 없이)  
단어: 김밥(Gimbap), 떡볶이(Tteokbokki (spicy rice cakes)), 인분(Serving for one person), 포장(Takeaway / to go)  
회화 «Ordering at a snack bar» `dialogue:card-snack-shop`
> Traveler: 김밥 한 줄이랑 떡볶이 1인분 주세요. — One roll of gimbap and one serving of tteokbokki, please.  
> Staff: 드시고 가세요? — Will you eat here?  
> Traveler: 아니요, 포장해 주세요. — No, to go, please.  

**3. 셀프** · Self-service · 안내 표지 · `restaurant/sign/sign:self-service`  
이미지: `assets/photos/sign-self-service.jpg` — ✕ 교체 필요(연습용 그림 표시, 테스트는 사진 없이)  
단어: 물(Water), 반찬(Side dish), 숟가락(Spoon), 젓가락(Chopsticks)  
회화 «Self-service water and side dishes» `dialogue:card-self-service`
> Traveler: 물은 어디 있어요? — Where is the water?  
> Staff: 물은 셀프예요. 저쪽에 있어요. — Water is self-service. It's over there.  
> Traveler: 반찬도 더 가져가도 돼요? — Can I take more side dishes too?  
> Staff: 네, 드실 만큼 가져가세요. — Yes, take as much as you'll eat.  

**4. 영업중** · Open for business · 안내 표지 · `restaurant/sign/sign:open`  
이미지: `assets/photos/sign-open.jpg` — ✅ 판독 가능  
단어: 영업시간(Business hours), 브레이크 타임(Break time (closed between lunch and dinner))  
회화 «Asking if it's open» `dialogue:card-open`
> Traveler: 지금 영업해요? — Are you open now?  
> Staff: 네, 들어오세요. — Yes, come on in.  
> Traveler: 영업시간이 어떻게 돼요? — What are your business hours?  
> Staff: 밤 10시까지예요. 3시부터 5시까지는 브레이크 타임이에요. — We're open until 10 p.m. Break time is from 3 to 5.  


### 카페 (cafe) — 3장

**5. 카페** · Cafe · 간판 · `cafe/sign/sign:cafe`  
이미지: `assets/photos/sign-cafe.jpg` — ✕ 교체 필요(연습용 그림 표시, 테스트는 사진 없이)  
단어: 아이스(Iced (cold drink)), 디카페인(Decaf), 포장(Takeaway / to go)  
회화 «Ordering a decaf to go» `dialogue:card-cafe`
> Traveler: 디카페인 아이스 아메리카노 한 잔 주세요. — One iced decaf americano, please.  
> Staff: 매장에서 드시고 가세요? — Will you have it here?  
> Traveler: 아니요, 포장이요. 영수증도 주세요. — No, to go. And the receipt too, please.  

**6. 주문하는 곳** · Order counter · 안내 표지 · `cafe/sign/sign:order-counter`  
이미지: `assets/photos/sign-order-counter.jpg` — ✅ 판독 가능  
단어: 라테(Latte), 크기(Size), 얼음(Ice), 우유(Milk)  
회화 «Ordering an iced latte» `dialogue:cafe-iced-latte`
> Traveler: 아이스 라테 한 잔 주세요. — One iced latte, please.  
> Staff: 어떤 크기로 드릴까요? — What size would you like?  
> Traveler: 작은 걸로요. 얼음은 조금만 넣어 주세요. — A small one. Just a little ice, please.  

**7. 픽업** · Pick-up counter · 안내 표지 · `cafe/sign/sign:pickup`  
이미지: `assets/photos/sign-pickup.jpg` — ✅ 판독 가능  
단어: 진동벨(Buzzer (order pager)), 빨대(Straw), 컵(Cup)  
회화 «Picking up a drink» `dialogue:card-pickup`
> Staff: 주문하신 음료 나왔습니다. — Your drink is ready.  
> Traveler: 감사합니다. 빨대는 어디 있어요? — Thank you. Where are the straws?  
> Staff: 왼쪽 선반에 있어요. — They're on the shelf to the left.  


### 교통 (transport) — 7장

**8. 출구** · Exit · 안내 표지 · `transport/sign/sign:exit`  
이미지: `assets/signs/sign-4.jpg (기존 AI 출구 이미지로 교체 연결)` — ✅ 판독 가능  
단어: 역(Station), 방향(Direction)  
회화 «Finding exit 2» `dialogue:card-exit`
> Traveler: 시청역 2번 출구가 어디예요? — Where is exit 2 of City Hall Station?  
> Staff: 이쪽 방향으로 쭉 가세요. — Go straight in this direction.  
> Traveler: 감사합니다. — Thank you.  

**9. 지하철** · Subway · 안내 표지 · `transport/sign/sign:subway`  
이미지: `assets/photos/sign-subway.jpg` — △ 글자 작음(레슨만, 테스트는 사진 없이)  
단어: 호선((Subway) line number), 노선(Route)  
회화 «Which subway line?» `dialogue:card-subway`
> Traveler: 서울역에 가려면 몇 호선을 타야 해요? — Which line do I take to get to Seoul Station?  
> Staff: 4호선을 타세요. — Take Line 4.  
> Traveler: 노선도는 어디에 있어요? — Where is the route map?  
> Staff: 개찰구 옆에 있어요. — It's next to the ticket gates.  

**10. 환승** · Transfer · 안내 표지 · `transport/sign/sign:transfer`  
이미지: `assets/photos/sign-transfer.jpg` — △ 글자 작음(레슨만, 테스트는 사진 없이)  
단어: 승강장(Platform), 층(Floor of a building)  
회화 «Finding a transfer platform» `dialogue:transport-transfer`
> Traveler: 2호선으로 환승하려면 어디로 가야 해요? — Where should I go to transfer to Line 2?  
> Staff: 환승 표지를 따라가세요. — Please follow the transfer signs.  
> Traveler: 감사합니다. 승강장은 아래층에 있나요? — Thank you. Is the platform downstairs?  

**11. 타는 곳** · Boarding area · 안내 표지 · `transport/sign/sign:boarding`  
이미지: `assets/photos/sign-boarding.jpg` — ✅ 판독 가능  
단어: 방면(Bound for (direction of a line)), 첫차(First service), 막차(Last service)  
회화 «Finding the boarding area» `dialogue:card-boarding`
> Traveler: 강남 방면 타는 곳이 어디예요? — Where do I board for Gangnam?  
> Staff: 계단 내려가서 오른쪽이에요. — Go down the stairs; it's on the right.  
> Traveler: 막차는 몇 시예요? — What time is the last train?  
> Staff: 밤 12시쯤이에요. — Around midnight.  

**12. 교통카드 충전** · Transport card top-up · 안내 표지 · `transport/sign/sign:card-top-up`  
이미지: `assets/photos/sign-card-top-up.jpg` — ✅ 판독 가능  
단어: 교통카드(Transport card), 충전(Top-up)  
회화 «Topping up a transport card» `dialogue:transport-top-up`
> Traveler: 교통카드를 충전하고 싶어요. — I would like to top up my transport card.  
> Staff: 얼마를 충전하시겠어요? — How much would you like to add?  
> Traveler: 만 원 충전해 주세요. — Please add ten thousand won.  

**13. 버스 정류장** · Bus stop · 안내 표지 · `transport/sign/sign:bus-stop`  
이미지: `assets/photos/sign-bus-stop.jpg` — ✕ 교체 필요(연습용 그림 표시, 테스트는 사진 없이)  
단어: 버스(Bus), 공항(Airport)  
회화 «Taking the airport bus» `dialogue:card-bus-stop`
> Traveler: 공항에 가고 싶어요. 여기서 공항버스를 타요? — I want to go to the airport. Do I take the airport bus here?  
> Local: 네, 6001번 버스를 타세요. — Yes, take bus number 6001.  
> Traveler: 감사합니다. — Thank you.  

**14. 택시 승강장** · Taxi stand · 안내 표지 · `transport/sign/sign:taxi-stand`  
이미지: `assets/photos/sign-taxi-stand.jpg` — ✅ 판독 가능  
단어: 택시(Taxi), 목적지(Destination), 요금(Fare)  
회화 «Taking a taxi» `dialogue:card-taxi-stand`
> Traveler: 명동까지 가 주세요. — To Myeongdong, please.  
> Driver: 네, 안전벨트 매 주세요. — Sure. Please fasten your seat belt.  
> Traveler: 요금은 카드로 내도 돼요? — Can I pay the fare by card?  
> Driver: 네, 됩니다. — Yes, you can.  


### 쇼핑 (shopping) — 5장

**15. 약국** · Pharmacy · 간판 · `shopping/sign/sign:pharmacy`  
이미지: `assets/photos/sign-pharmacy.jpg` — ✅ 판독 가능  
단어: 감기약(Cold medicine), 처방전(Prescription), 기침(Cough), 복용법(How to take (medicine))  
회화 «At a pharmacy» `dialogue:shopping-pharmacy`
> Traveler: 감기약이 있나요? — Do you have medicine for a cold?  
> Pharmacist: 처방전 있으세요? — Do you have a prescription?  
> Traveler: 아니요, 없어요. 기침이 나요. — No, I don't. I have a cough.  
> Pharmacist: 그럼 이 약을 하루 세 번, 식후에 드세요. — Then take this medicine three times a day after meals.  

**16. 편의점** · Convenience store · 간판 · `shopping/sign/sign:store`  
이미지: `assets/photos/sign-store.jpg` — ✅ 판독 가능  
단어: 봉투(Bag), 영수증(Receipt)  
회화 «Paying at a convenience store» `dialogue:card-store`
> Staff: 봉투 필요하세요? — Do you need a bag?  
> Traveler: 네, 하나 주세요. — Yes, one please.  
> Staff: 영수증 드릴까요? — Would you like the receipt?  
> Traveler: 아니요, 괜찮아요. — No, that's fine.  

**17. 계산대** · Checkout counter · 안내 표지 · `shopping/sign/sign:cashier`  
이미지: `assets/photos/sign-cashier.jpg` — ✅ 판독 가능  
단어: 계산(Payment / checkout), 카드(Card (for payment)), 현금(Cash)  
회화 «Paying in a shop» `dialogue:shopping`
> Traveler: 계산해 주세요. — I would like to pay, please.  
> Staff: 카드로 결제하시겠어요? — Would you like to pay by card?  
> Traveler: 카드로 결제할게요. — I will pay by card.  

**18. 할인** · Discount · 안내 표지 · `shopping/sign/sign:discount`  
이미지: `assets/photos/sign-discount.jpg` — ✅ 판독 가능  
단어: 세일(Sale), 사이즈(Clothing size), 가격(Price)  
회화 «Asking about a sale» `dialogue:card-discount`
> Traveler: 이것도 할인해요? — Is this discounted too?  
> Staff: 네, 세일 중이라 30% 할인이에요. — Yes, it's on sale, so it's 30% off.  
> Traveler: 다른 사이즈도 있어요? — Do you have it in another size?  
> Staff: 네, 잠시만 기다려 주세요. — Yes, just a moment, please.  

**19. 면세** · Tax-free · 안내 표지 · `shopping/sign/sign:tax-free`  
이미지: `assets/photos/sign-tax-free.jpg` — ✅ 판독 가능  
단어: 여권(Passport), 환급(Tax refund)  
회화 «Shopping tax-free» `dialogue:card-tax-free`
> Traveler: 여기 면세 돼요? — Can I buy tax-free here?  
> Staff: 네, 여권 있으세요? — Yes. Do you have your passport?  
> Traveler: 네, 여기 있어요. — Yes, here it is.  
> Staff: 세금 환급은 공항에서 받으시면 돼요. — You can get the tax refund at the airport.  


### 숙소 (stay) — 3장

**20. 호텔** · Hotel · 간판 · `stay/sign/sign:hotel`  
이미지: `assets/photos/sign-hotel.jpg` — ✅ 판독 가능  
단어: 예약(Reservation), 체크인(Check-in), 체크아웃(Check-out), 조식(Breakfast)  
회화 «Checking in at a hotel» `dialogue:card-hotel`
> Traveler: 안녕하세요. 체크인하려고요. 예약했어요. — Hello. I'd like to check in. I have a reservation.  
> Staff: 여권 좀 보여 주시겠어요? — May I see your passport?  
> Traveler: 네, 여기요. 조식은 몇 시부터예요? — Sure, here. What time does breakfast start?  
> Staff: 아침 7시부터예요. 체크아웃은 11시예요. — From 7 a.m. Check-out is at 11.  

**21. 프런트** · Front desk · 안내 표지 · `stay/sign/sign:front-desk`  
이미지: `assets/photos/sign-front-desk.jpg` — ✅ 판독 가능  
단어: 수건(Towel), 와이파이(Wi-Fi), 비밀번호(Password)  
회화 «Asking for room essentials» `dialogue:stay-wifi-towels`
> Traveler: 수건 한 장 더 받을 수 있을까요? — Could I have one more towel?  
> Staff: 네, 가져다드릴게요. — Yes, I will bring one to you.  
> Traveler: 감사합니다. 와이파이 비밀번호도 알려 주세요. — Thank you. Please also tell me the Wi-Fi password.  

**22. 엘리베이터** · Elevator · 안내 표지 · `stay/sign/sign:elevator`  
이미지: `assets/photos/sign-elevator.jpg` — ✕ 교체 필요(지하철역 통로 안내판이라 호텔 엘리베이터가 아님. 연습용 그림 표시, 테스트는 사진 없이)  
단어: 층(Floor of a building), 올라가다(To go up), 내려가다(To go down)  
회화 «Taking the elevator» `dialogue:card-elevator`
> Traveler: 실례합니다. 엘리베이터가 어디에 있어요? — Excuse me. Where is the elevator?  
> Staff: 저쪽 복도 끝에 있어요. — It's at the end of that hallway.  
> Traveler: 제 방이 7층인데, 이걸 타고 올라가면 되죠? — My room is on the 7th floor. Do I take this up?  
> Staff: 네, 맞아요. 로비로 내려가실 때는 1층을 누르세요. — Yes, that's right. When you go down to the lobby, press 1.  


### 길 찾기 (directions) — 5장

**23. 입구** · Entrance · 안내 표지 · `directions/sign/sign:entrance`  
이미지: `assets/photos/sign-entrance.jpg` — ✅ 판독 가능  
단어: 똑바로(Straight ahead), 오른쪽(Right), 근처(Nearby)  
회화 «Finding an entrance» `dialogue:card-entrance`
> Traveler: 실례합니다. 박물관 입구가 어디예요? — Excuse me, where is the museum entrance?  
> Local: 이 길로 똑바로 가면 오른쪽에 있어요. — Go straight along this road and it's on your right.  
> Traveler: 근처예요? — Is it nearby?  
> Local: 네, 걸어서 5분이에요. — Yes, it's a five-minute walk.  

**24. 횡단보도** · Crosswalk · 안내 표지 · `directions/sign/sign:crosswalk`  
이미지: `assets/photos/sign-crosswalk.jpg` — ✅ 판독 가능  
단어: 사거리(Intersection), 왼쪽(Left), 신호등(Traffic light)  
회화 «Finding the crosswalk» `dialogue:directions-crosswalk`
> Traveler: 길을 건너고 싶은데, 횡단보도가 어디예요? — I would like to cross the road. Where is the crosswalk?  
> Local: 앞 사거리에서 왼쪽으로 가세요. — Turn left at the intersection ahead.  
> Traveler: 저쪽이요? 감사합니다. — Over there? Thank you.  

**25. 지하도** · Underpass · 안내 표지 · `directions/sign/sign:underpass`  
이미지: `assets/photos/sign-underpass.jpg` — ✅ 판독 가능  
단어: 건너편(Across the street (other side)), 계단(Stairs)  
회화 «Crossing by underpass» `dialogue:card-underpass`
> Traveler: 길 건너편으로 어떻게 가요? — How do I get to the other side of the street?  
> Local: 저기 지하도로 내려가세요. — Go down into that underpass over there.  
> Traveler: 계단만 있어요? — Are there only stairs?  
> Local: 아니요, 옆에 엘리베이터도 있어요. — No, there's an elevator next to it too.  

**26. 공사 중** · Under construction · 안내 표지 · `directions/sign/sign:construction`  
이미지: `assets/photos/sign-construction.jpg` — ✅ 판독 가능  
단어: 길(Road / way), 돌아가다(To go around (take a detour))  
회화 «Walking around construction» `dialogue:directions-construction`
> Traveler: 공사 중인데, 이 길로 가도 되나요? — There is construction. Can I use this path?  
> Local: 오른쪽 길로 돌아가세요. — Please go around using the path on the right.  
> Traveler: 그다음에는 똑바로 가면 되나요? — Should I go straight after that?  

**27. 안내** · Information · 안내 표지 · `directions/sign/sign:information`  
이미지: `assets/photos/sign-information.jpg` — ✅ 판독 가능  
단어: 지도(Map), 주소(Address), 영어(English)  
회화 «Asking the way to an address» `dialogue:card-information`
> Traveler: 실례합니다. 이 주소로 어떻게 가요? — Excuse me, how do I get to this address?  
> Staff: 여기서 걸어서 10분쯤 걸려요. 지도에 표시해 드릴게요. — It's about a 10-minute walk from here. I'll mark it on a map for you.  
> Traveler: 영어 지도도 있어요? — Do you have an English map too?  
> Staff: 네, 여기 있어요. — Yes, here you are.  


### 관광 (sightseeing) — 5장

**28. 매표소** · Ticket office · 간판 · `sightseeing/sign/sign:ticket-office`  
이미지: `assets/photos/sign-ticket-office.jpg` — ✕ 교체 필요(연습용 그림 표시, 테스트는 사진 없이)  
단어: 입장권(Admission ticket), 입장료(Admission fee), 성인(Adult)  
회화 «Buying admission tickets» `dialogue:card-ticket-office`
> Traveler: 입장권 두 장 주세요. — Two admission tickets, please.  
> Staff: 성인 두 분이세요? — Two adults?  
> Traveler: 네. 입장료가 얼마예요? — Yes. How much is admission?  
> Staff: 한 분에 3천 원이에요. — It's 3,000 won per person.  

**29. 관광 안내소** · Tourist information · 간판 · `sightseeing/sign/sign:tourist-information`  
이미지: `assets/photos/sign-tourist-information.jpg` — ✅ 판독 가능  
단어: 관광지(Tourist attraction), 추천(Recommendation)  
회화 «Asking for a recommendation» `dialogue:card-tourist-information`
> Traveler: 이 근처에 가 볼 만한 관광지를 추천해 주세요. — Could you recommend a sight worth visiting near here?  
> Staff: 경복궁이 가까워요. 걸어서 10분이에요. — Gyeongbokgung Palace is close. It's a 10-minute walk.  
> Traveler: 죄송하지만 천천히 말해 주세요. — Sorry, could you speak slowly, please?  
> Staff: 경복궁이요. 걸어서 10분이요. — Gyeongbokgung. Ten minutes on foot.  

**30. 박물관** · Museum · 간판 · `sightseeing/sign/sign:museum`  
이미지: `assets/photos/sign-museum.jpg` — ✅ 판독 가능  
단어: 운영 시간(Opening hours), 휴관일(Closed day), 전시(Exhibition)  
회화 «Museum hours» `dialogue:card-museum`
> Traveler: 박물관은 몇 시까지 해요? — Until what time is the museum open?  
> Staff: 저녁 6시까지예요. 월요일은 휴관이에요. — Until 6 p.m. It's closed on Mondays.  
> Traveler: 지금 특별 전시도 해요? — Is there a special exhibition now?  
> Staff: 네, 2층에서 하고 있어요. — Yes, it's on the 2nd floor.  

**31. 사진 촬영 가능** · Photography allowed · 안내 표지 · `sightseeing/sign/sign:photos-allowed`  
이미지: `assets/photos/sign-photos-allowed.jpg` — ✅ 판독 가능  
단어: 사진 촬영(Taking photos), 플래시(Flash)  
회화 «Asking about photography» `dialogue:sightseeing-photos`
> Traveler: 이 전시실에서 사진을 찍어도 되나요? — May I take photos in this exhibition room?  
> Staff: 네, 하지만 플래시는 사용하지 마세요. — Yes, but please do not use flash.  
> Traveler: 알겠습니다. 감사합니다. — Understood. Thank you.  

**32. 촬영 금지** · No photography · 안내 표지 · `sightseeing/sign/sign:no-photos`  
이미지: `assets/photos/sign-no-photos.jpg` — ✅ 판독 가능  
단어: 사진(Photo), 영상(Video)  
회화 «Where photos are not allowed» `dialogue:card-no-photos`
> Traveler: 여기서 사진 찍어도 돼요? — May I take photos here?  
> Staff: 죄송하지만 여기는 촬영 금지예요. — I'm sorry, but photography isn't allowed here.  
> Traveler: 영상도 안 돼요? — Not video either?  
> Staff: 네, 영상도 안 돼요. — That's right, no video either.  


### 일상 (everyday) — 6장

**33. 화장실** · Restroom · 안내 표지 · `everyday/sign/sign:restroom`  
이미지: `assets/photos/sign-restroom.jpg` — ✅ 판독 가능  
단어: 남자(Men / male), 여자(Women / female), 사용 중(In use / occupied)  
회화 «Finding an available restroom» `dialogue:everyday-restroom`
> Traveler: 실례합니다. 화장실을 이용해도 되나요? — Excuse me. May I use the restroom?  
> Staff: 지금은 사용 중이에요. 잠시 기다려 주세요. — It is occupied now. Please wait a moment.  
> Traveler: 네, 감사합니다. — All right. Thank you.  

**34. 분실물 센터** · Lost property office · 간판 · `everyday/sign/sign:lost-property`  
이미지: `assets/photos/sign-lost-property.jpg` — ✅ 판독 가능  
단어: 분실물(Lost item), 휴대전화(Mobile phone), 연락처(Contact number)  
회화 «Reporting a lost phone» `dialogue:card-lost-property`
> Traveler: 휴대전화를 잃어버렸어요. — I lost my mobile phone.  
> Staff: 어디에서 잃어버리셨어요? — Where did you lose it?  
> Traveler: 2호선 지하철에서요. — On a Line 2 subway train.  
> Staff: 여기에 연락처를 적어 주세요. — Please write your contact number here.  

**35. 경찰서** · Police station · 간판 · `everyday/sign/sign:police-station`  
이미지: `assets/photos/sign-police-station.jpg` — ✅ 판독 가능  
단어: 경찰(Police), 지갑(Wallet), 신고(Report (to the police))  
회화 «Lost wallet at the police station» `dialogue:card-police-station`
> Traveler: 도와주세요. 지갑을 잃어버렸어요. — Please help me. I lost my wallet.  
> Officer: 언제 어디에서 잃어버리셨어요? — When and where did you lose it?  
> Traveler: 한 시간 전에 버스에서요. — On a bus, about an hour ago.  
> Officer: 이 분실 신고서를 작성해 주세요. — Please fill out this lost-item report.  

**36. 병원** · Hospital · 간판 · `everyday/sign/sign:hospital`  
이미지: `assets/photos/sign-hospital.jpg` — ✅ 판독 가능  
단어: 접수(Registration (at reception)), 아프다(To hurt)  
회화 «Seeing a doctor» `dialogue:card-hospital`
> Traveler: 배가 너무 아파요. 진료 받을 수 있어요? — My stomach hurts a lot. Can I see a doctor?  
> Staff: 네, 먼저 접수해 주세요. 여권 있으세요? — Yes, please register first. Do you have your passport?  
> Traveler: 네, 여기 있어요. — Yes, here it is.  

**37. 비상구** · Emergency exit · 안내 표지 · `everyday/sign/sign:emergency-exit`  
이미지: `assets/photos/sign-emergency-exit.jpg` — ✅ 판독 가능  
단어: 복도(Hallway), 화재(Fire (emergency)), 계단(Stairs)  
회화 «Finding the emergency exit» `dialogue:card-emergency-exit`
> Traveler: 비상구가 어디예요? — Where is the emergency exit?  
> Staff: 복도 끝에 있어요. — It's at the end of the hallway.  
> Traveler: 불이 나면 엘리베이터를 타도 돼요? — If there's a fire, can I use the elevator?  
> Staff: 아니요, 꼭 계단을 이용하세요. — No, be sure to use the stairs.  

**38. 금연** · No smoking · 안내 표지 · `everyday/sign/sign:no-smoking`  
이미지: `assets/photos/sign-no-smoking.jpg` — ✅ 판독 가능  
단어: 담배(Cigarette), 흡연 구역(Smoking area)  
회화 «Finding a smoking area» `dialogue:card-no-smoking`
> Traveler: 여기서 담배 피워도 돼요? — Can I smoke here?  
> Local: 아니요, 여기는 금연이에요. — No, this is a no-smoking area.  
> Traveler: 흡연 구역은 어디예요? — Where is the smoking area?  
> Local: 건물 뒤에 있어요. — It's behind the building.  

## 통합·제외한 콘텐츠 (77개 이전 카드)

`retiredCards`에 이전 카드 → 내용을 이어받은 카드가 하나씩 기록되어 있다. 요점:

- **일반 단어 → 장소 카드의 단어 단계**: 커피·디카페인·포장·테이크아웃 → 카페 / 김밥·포장(매장 식사) → 분식 / 메뉴·주문·계산 → 식당 / 체크인·체크아웃·객실·조식 → 호텔 / 와이파이 → 프런트 / 입장권 → 매표소 / 카드 결제·계산 → 계산대 / 운영 시간·휴관·전시실 → 박물관
- **표현·회화 → 장소 카드의 회화 단계**: 공항에 가고 싶어요 → 버스 정류장 / 드시고 가세요? → 분식 / 안녕하세요 → 호텔 / 천천히 말해 주세요 → 관광 안내소 / 도와주세요 → 경찰서 / 물·반찬 → 셀프
- **중복 카드 정리**: 승강장 → 타는 곳, 남자·여자·사용 중 → 화장실, 금연 객실 → 금연, 비상계단 → 비상구, 여러 카테고리에 같은 간판이 있던 약국·편의점·출구·주차·안내·매표소·영업중·계산은 대표 카테고리 하나에만 둠
- **학습 대상에서 제외(''로 표시)**: 주차(여행자 활용도 낮음), 이쪽(대상 없는 표지·비현실 이미지), 공원(이름 없는 표지석·회화 부자연), 교환·환불·사이즈 교환 회화(장소 간판 없음 — 추후 "교환·환불" 안내문 사진이 생기면 복귀 후보), 뜨겁다(사전형), 땅콩 알레르기 회화(연결할 간판 없음)
- 데이터는 지우지 않았다. 제외된 간판·단어·회화는 카탈로그와 단어장, 기존 저장 기록에 그대로 남는다.

## 이미지

- 기존 이미지만 사용했다. 새로 만들지 않았다.
- `verified` 30장: 사진에서 간판 한국어가 읽힘. 출구는 감사에서 부적합이던 실사 대신 기존 번들 AI 이미지 `assets/signs/sign-4.jpg`("↑ 출구")를 연결했다.
- `improve` 2장(지하철·환승): 글자가 작음. 레슨에는 쓰고, 종합 테스트에는 사진 없이 낸다.
- `replace` 6장: 사진에 학습 표현이 없음(엘리베이터는 2026-11-11 실기기 QA 후 추가: 지하철역 사진이라 호텔 카드와 맞지 않음). 카드에는 표시하지 않고 기존 연습용 간판 그림(라벨 있음)을 보여준다. 종합 테스트는 사진 없이 한국어만 보여준다.
- 반찬·안녕하세요·영어·공항·드시고 가세요? 같은 가짜 팻말 이미지는 어떤 카드에도 쓰이지 않는다(파일은 보존).

### 교체가 필요한 이미지 목록

| 카드 | 현재 파일 | 필요한 사진 |
|---|---|---|
| 분식 `restaurant/sign/sign:snack-shop` | `assets/photos/sign-snack-shop.jpg` | "○○분식" 글자가 보이는 분식집 간판 |
| 셀프 `restaurant/sign/sign:self-service` | `assets/photos/sign-self-service.jpg` | "물은 셀프" 등 한글 "셀프" 안내문 |
| 카페 `cafe/sign/sign:cafe` | `assets/photos/sign-cafe.jpg` | 한글 "카페"가 보이는 카페 간판 |
| 버스 정류장 `transport/sign/sign:bus-stop` | `assets/photos/sign-bus-stop.jpg` | "버스 정류장"/버스 표지가 읽히는 정류장 |
| 매표소 `sightseeing/sign/sign:ticket-office` | `assets/photos/sign-ticket-office.jpg` | "매표소" 간판이 정면으로 보이는 사진 |
| 지하철 (개선) | `assets/photos/sign-subway.jpg` | "지하철" 입구 표지가 크게 보이는 사진 |
| 환승 (개선) | `assets/photos/sign-transfer.jpg` | "환승" 표지가 주 피사체인 사진(현재 "갈아타는 곳", 2009 타임스탬프) |
| 엘리베이터 `stay/sign/sign:elevator` | `assets/photos/sign-elevator.jpg` | 호텔 복도의 "엘리베이터" 안내 표지 |

교체할 때는 `PhotoReview`를 `verified`로 바꾸면 레슨·간판 탭·테스트에 사진이 바로 쓰인다.

## 종합 테스트 변경

- 문항: 카드마다 **간판 의미 1문항 + 회화 상황 1문항**, 카테고리마다 **단어 최대 3문항**(서로 다른 카드의 단어). 이전의 문구 문항과 상황 속 표현 문항은 레슨에 없는 문장을 낼 수 있어 내지 않는다.
- 선택지: 같은 카테고리에서 배운 다른 카드 내용을 먼저, 그다음 다른 카테고리 카드 내용. 간판 문항 선택지는 모두 커리큘럼 간판, 단어 문항 선택지는 모두 레슨 단어. 의미 라벨이 같은 선택지는 6개 언어 모두에서 중복 없이 걸러진다(테스트로 확인).
- 거의 같은 의미의 카드(포장/테이크아웃, 승강장/타는 곳, 계산/계산대, 화장실/남자)는 카드로 공존하지 않아 정답이 둘인 문제가 생기지 않는다. 사진 촬영 가능/촬영 금지는 반대 의미 구별로 함께 남겼다.
- 이미지: 간판 문항은 레슨에서 본 사진 중 `verified`인 것만 보여준다. SVG 그래픽은 테스트에 쓰지 않는다.
- 일반 단어는 간판 문항으로 나오지 않는다.

## 학습 기록 마이그레이션 정책

저장 형식(`ganpan.integrated.learning.v1`)은 바꾸지 않았다. 새 코드는 저장 데이터를 다시 쓰거나 지우지 않는다.

1. **남은 카드(38)**: 이전과 같은 ID라 완료·완료일·획득(컬렉션)이 그대로 유지된다.
2. **통합·제외된 카드(77)**: 저장된 완료·획득·완료일 기록은 그대로 보존한다(이후 저장 때도 그대로 다시 기록). 진행률·오늘 학습·컬렉션 계산은 현재 카드만 센다. 이어받은 카드에 완료를 자동으로 인정하지 않는다. 그 카드의 단계를 실제로 학습하지 않았기 때문이다. 원본이 남아 있으므로 정책을 바꾸면 언제든 다시 계산할 수 있다.
3. **단계 기록**: 미완료 카드의 'sign'·'words' 체크는 유지되고, 사라진 'expressions' 체크는 세지 않는다. 이미 완료한 카드는 회화 단계가 추가되어도 완료 상태를 유지한다.
4. **카테고리를 모두 획득했던 사용자**: 새 카드 ID가 모두 이전 ID의 부분집합이라 컬렉션 획득 상태가 그대로 유지된다.
5. **진행 중이던 종합 테스트**: 문항 구성 서명이 바뀌어 새 테스트로 다시 시작한다(기존 동작과 같음).
6. 앱 재시작·반복 로드에도 결과가 같다(멱등). 테스트: `sign_curriculum_test.dart` "stored progress survives".
7. 단어장(LearningStore), 저장 표현, 북마크, 이전 퀴즈·컬렉션(`ganpan.learning.cards.v1`), 설정, 번역 모델·AI Pack 설정은 건드리지 않는다.

## 번역 상태

- 새 단어 43개와 새 회화 28개(제목 포함), 수정한 약국·호텔·엘리베이터 회화는 영어·한국어·일본어·중국어 간체·대만 번체·홍콩 번체를 직접 작성했다.
- 생성기가 6개 언어 누락 0건을 확인했다.
- **원어민 검토는 아직 하지 않았다.** 기존 리소스와 같은 상태(`localization_generation_report.json`의 regionalReview 참고).
- 화자 라벨 `Driver`(기사님)·`Officer`(경찰관)를 `tool/submission_messages.tsv`에 추가했다.
