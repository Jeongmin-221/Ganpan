# Card mini lesson: content curation and images (2026-11-10)

Each integrated card is now a short mini lesson:

1. **Sign** – picture, Korean, reading, meaning, Listen / Listen slowly.
2. **Related words** – at most 3 closely related words.
3. **Useful sentences** – at most 2 sentences, or the card's **dialogue**.

Only steps with content exist, so a card has 1–3 steps. The plan is built by
`cardLesson()` in `lib/reading/integrated_cards.dart`. **No catalog data was
deleted or changed**: everything left out of a lesson stays in the
vocabulary tab, the category test pool, the card collection and sign details.

## Rules applied to every card

- A related word with the same Korean as the main expression is not
  repeated (for example word `포장` on the `포장` sign).
- A sentence that only repeats the main expression is not shown as a
  separate step (for example `안녕하세요.` on the `안녕하세요` card); the
  expression is taught in step 1.
- Duplicate sentences are shown once.
- Related words are capped at 3 (only `약국` had more: 감기, 두통, 약사 are
  left to the vocabulary tab; 약, 처방전, 감기 remain).
- Sentences are capped at 2 (only `영업중` had 3, and all its extra
  sentences were excluded anyway).
- A unit test checks that everything the category test asks about is
  taught in the same card (`learning_grid_test.dart`).

## Loosely related items left out of a sign's lesson

Defined in `lessonExcluded` (`lib/reading/integrated_cards.dart`). These are
excluded only from that sign's mini lesson, in every category it appears in.

| Sign | Left out | Why |
|---|---|---|
| 김밥 | 맵다 | Gimbap is not typically spicy |
| 메뉴 | 알레르기 | Ingredients question, not the menu sign itself |
| 영업중 | 계산, 가격 (and 계산해 주세요 / 얼마예요?) | Paying is unrelated to "open" |
| 주문 | 밥 | Not about ordering |
| 주문하는 곳 | 우유 | Not about the counter |
| 주차 | 목적지 | Destination is unrelated to parking |
| 승강장 | 요금 | Fare is unrelated to the platform |
| 면세 | 현금 | Tax-free is not about cash |
| 조식 | 프런트 | Not about breakfast |
| 엘리베이터 | 방 (and 빈방이 있어요?) | Room availability is unrelated |
| 비상계단 | 열쇠, 방 (and their sentences) | Unrelated to emergency stairs |
| 공사 중 | 횡단보도, 근처 | Kept 똑바로 only |
| 운영 시간 | 안내원 | Guide is unrelated to opening hours |
| 안내 | 주소 | Address is unrelated to the information sign |
| 남자 / 여자 | 안내 | Information desk is unrelated |
| 사용 중 | 물건 | Belongings are unrelated |
| 비상구 | 주소 | Address is unrelated |
| 금연 | 죄송합니다, 감사합니다, 한국어 (and sentences) | Unrelated to no smoking |

Result: some cards are shorter on purpose (for example 금연 and 안내 in
Everyday are one step; 영업중 and 매장 식사 are two steps).

## Grid card pictures

Audit of all 115 cards (8 categories):

| Kind | Cards | Picture |
|---|---|---|
| Sign cards | 80 | Own picture. 20 use the 6 AI sign example photos (`assets/signs/sign-*.jpg`, marked "AI example" in the grid and lesson); 60 use original practice illustrations (`assets/signs/expanded/*.svg`). |
| Expression cards | 11 | 3 linked to matching existing sign art: 지하철, 박물관, 화장실. |
| Dialogue cards | 24 | 21 linked to the sign of the place the dialogue happens (with a small dialogue badge). |

Duplicate photos: four AI photos contain two signs each (커피/포장,
김밥/메뉴, 약국/영업중, 편의점/계산). The grid now uses the existing focus
regions, so 포장, 메뉴, 영업중 and 계산 show their own crop instead of the
same full photo. Dialogue cards reuse their place's sign art on purpose.

Thumbnails use `BoxFit.contain` in a uniform 4:3 frame, so nothing is cut.

### Not yet secured (still the placeholder icon — not done)

No existing asset shows these exact expressions, and no external image was
added (licence and source would need to be confirmed first):

- Expression cards: 반찬 (side dish), 물 (water), 얼음 (ice), 뜨겁다 (hot),
  공항에 가고 싶어요 (airport), 안녕하세요, 천천히 말해 주세요, 영어 (English)
- Dialogue cards: Checking ingredients (Restaurant), Milk and sugar (Cafe),
  A simple greeting (Everyday)
