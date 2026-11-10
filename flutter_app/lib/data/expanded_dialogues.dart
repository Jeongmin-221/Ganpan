// Generated from tool/expanded_dialogues.json.
import 'travel_catalog.dart';

const expandedDialogues = <TravelDialogue>[
  TravelDialogue("dialogue:restaurant-dine-in", "restaurant", "A table for two", [
    DialogueLine("Traveler", "두 명인데, 자리가 있나요?", "Is there a table for two?", id: "dialogue:restaurant-dine-in:line-1"),
    DialogueLine("Staff", "네, 이 테이블에 앉으세요.", "Yes, please sit at this table.", id: "dialogue:restaurant-dine-in:line-2"),
    DialogueLine("Traveler", "밥 두 공기 주세요.", "Two bowls of rice, please.", id: "dialogue:restaurant-dine-in:line-3"),
  ]),
  TravelDialogue("dialogue:restaurant-allergy", "restaurant", "Checking ingredients", [
    DialogueLine("Traveler", "땅콩 알레르기가 있어요. 이 음식에 땅콩이 들어가나요?", "I have a peanut allergy. Does this dish contain peanuts?", id: "dialogue:restaurant-allergy:line-1"),
    DialogueLine("Staff", "주방에 확인해 볼게요.", "I will check with the kitchen.", id: "dialogue:restaurant-allergy:line-2"),
    DialogueLine("Traveler", "감사합니다. 맵지 않게 해 주실 수 있나요?", "Thank you. Could you make it not spicy?", id: "dialogue:restaurant-allergy:line-3"),
  ]),
  TravelDialogue("dialogue:cafe-iced-latte", "cafe", "Ordering an iced latte", [
    DialogueLine("Traveler", "아이스 라테 한 잔 주세요.", "One iced latte, please.", id: "dialogue:cafe-iced-latte:line-1"),
    DialogueLine("Staff", "어떤 크기로 드릴까요?", "What size would you like?", id: "dialogue:cafe-iced-latte:line-2"),
    DialogueLine("Traveler", "작은 걸로요. 얼음은 조금만 넣어 주세요.", "A small one. Just a little ice, please.", id: "dialogue:cafe-iced-latte:line-3"),
  ]),
  TravelDialogue("dialogue:cafe-milk", "cafe", "Milk and sugar", [
    DialogueLine("Traveler", "우유를 따로 주실 수 있나요?", "Could I have the milk separately?", id: "dialogue:cafe-milk:line-1"),
    DialogueLine("Staff", "네, 설탕도 필요하세요?", "Yes. Would you also like sugar?", id: "dialogue:cafe-milk:line-2"),
    DialogueLine("Traveler", "아니요, 괜찮아요. 포장해 주세요.", "No, thank you. To go, please.", id: "dialogue:cafe-milk:line-3"),
  ]),
  TravelDialogue("dialogue:transport-top-up", "transport", "Topping up a transport card", [
    DialogueLine("Traveler", "교통카드를 충전하고 싶어요.", "I would like to top up my transport card.", id: "dialogue:transport-top-up:line-1"),
    DialogueLine("Staff", "얼마를 충전하시겠어요?", "How much would you like to add?", id: "dialogue:transport-top-up:line-2"),
    DialogueLine("Traveler", "만 원 충전해 주세요.", "Please add ten thousand won.", id: "dialogue:transport-top-up:line-3"),
  ]),
  TravelDialogue("dialogue:transport-transfer", "transport", "Finding a transfer platform", [
    DialogueLine("Traveler", "2호선으로 환승하려면 어디로 가야 해요?", "Where should I go to transfer to Line 2?", id: "dialogue:transport-transfer:line-1"),
    DialogueLine("Staff", "환승 표지를 따라가세요.", "Please follow the transfer signs.", id: "dialogue:transport-transfer:line-2"),
    DialogueLine("Traveler", "감사합니다. 승강장은 아래층에 있나요?", "Thank you. Is the platform downstairs?", id: "dialogue:transport-transfer:line-3"),
  ]),
  TravelDialogue("dialogue:shopping-exchange", "shopping", "Exchanging a size", [
    DialogueLine("Traveler", "이 옷을 다른 사이즈로 교환할 수 있나요?", "Can I exchange this for another size?", id: "dialogue:shopping-exchange:line-1"),
    DialogueLine("Staff", "영수증을 보여 주시겠어요?", "Could you show me the receipt?", id: "dialogue:shopping-exchange:line-2"),
    DialogueLine("Traveler", "네, 여기 있어요.", "Yes, here it is.", id: "dialogue:shopping-exchange:line-3"),
  ]),
  TravelDialogue("dialogue:shopping-pharmacy", "shopping", "At a pharmacy", [
    DialogueLine("Traveler", "감기약이 있나요?", "Do you have medicine for a cold?", id: "dialogue:shopping-pharmacy:line-1"),
    DialogueLine("Pharmacist", "어떤 증상이 있으세요?", "What symptoms do you have?", id: "dialogue:shopping-pharmacy:line-2"),
    DialogueLine("Traveler", "기침이 나고 머리가 아파요.", "I have a cough and a headache.", id: "dialogue:shopping-pharmacy:line-3"),
    DialogueLine("Pharmacist", "이 약을 하루 세 번, 식후에 드세요.", "Take this medicine three times a day after meals.", id: "dialogue:shopping-pharmacy:line-4"),
  ]),
  TravelDialogue("dialogue:stay-check-in", "stay", "Checking in at the front desk", [
    DialogueLine("Traveler", "체크인하려고요. 예약했어요.", "I would like to check in. I have a reservation.", id: "dialogue:stay-check-in:line-1"),
    DialogueLine("Staff", "예약하신 성함을 알려 주세요.", "Please tell me the name on the reservation.", id: "dialogue:stay-check-in:line-2"),
    DialogueLine("Traveler", "김민수예요. 방은 몇 층인가요?", "It is Kim Minsu. What floor is the room on?", id: "dialogue:stay-check-in:line-3"),
  ]),
  TravelDialogue("dialogue:stay-wifi-towels", "stay", "Asking for room essentials", [
    DialogueLine("Traveler", "수건 한 장 더 받을 수 있을까요?", "Could I have one more towel?", id: "dialogue:stay-wifi-towels:line-1"),
    DialogueLine("Staff", "네, 가져다드릴게요.", "Yes, I will bring one to you.", id: "dialogue:stay-wifi-towels:line-2"),
    DialogueLine("Traveler", "감사합니다. 와이파이 비밀번호도 알려 주세요.", "Thank you. Please also tell me the Wi-Fi password.", id: "dialogue:stay-wifi-towels:line-3"),
  ]),
  TravelDialogue("dialogue:directions-crosswalk", "directions", "Finding the crosswalk", [
    DialogueLine("Traveler", "길을 건너고 싶은데, 횡단보도가 어디예요?", "I would like to cross the road. Where is the crosswalk?", id: "dialogue:directions-crosswalk:line-1"),
    DialogueLine("Local", "앞 사거리에서 왼쪽으로 가세요.", "Turn left at the intersection ahead.", id: "dialogue:directions-crosswalk:line-2"),
    DialogueLine("Traveler", "저쪽이요? 감사합니다.", "Over there? Thank you.", id: "dialogue:directions-crosswalk:line-3"),
  ]),
  TravelDialogue("dialogue:directions-construction", "directions", "Walking around construction", [
    DialogueLine("Traveler", "공사 중인데, 이 길로 가도 되나요?", "There is construction. Can I use this path?", id: "dialogue:directions-construction:line-1"),
    DialogueLine("Local", "오른쪽 길로 돌아가세요.", "Please go around using the path on the right.", id: "dialogue:directions-construction:line-2"),
    DialogueLine("Traveler", "그다음에는 똑바로 가면 되나요?", "Should I go straight after that?", id: "dialogue:directions-construction:line-3"),
  ]),
  TravelDialogue("dialogue:sightseeing-tickets", "sightseeing", "Buying museum tickets", [
    DialogueLine("Traveler", "입장권 두 장 주세요. 입장료가 얼마예요?", "Two tickets, please. How much is admission?", id: "dialogue:sightseeing-tickets:line-1"),
    DialogueLine("Staff", "성인 한 분에 만 원이에요.", "It is ten thousand won per adult.", id: "dialogue:sightseeing-tickets:line-2"),
    DialogueLine("Traveler", "운영 시간은 몇 시까지예요?", "Until what time are you open?", id: "dialogue:sightseeing-tickets:line-3"),
  ]),
  TravelDialogue("dialogue:sightseeing-photos", "sightseeing", "Asking about photography", [
    DialogueLine("Traveler", "이 전시실에서 사진을 찍어도 되나요?", "May I take photos in this exhibition room?", id: "dialogue:sightseeing-photos:line-1"),
    DialogueLine("Staff", "네, 하지만 플래시는 사용하지 마세요.", "Yes, but please do not use flash.", id: "dialogue:sightseeing-photos:line-2"),
    DialogueLine("Traveler", "알겠습니다. 감사합니다.", "Understood. Thank you.", id: "dialogue:sightseeing-photos:line-3"),
  ]),
  TravelDialogue("dialogue:everyday-lost-phone", "everyday", "A lost phone", [
    DialogueLine("Traveler", "휴대전화를 잃어버렸어요. 분실물 센터가 어디예요?", "I lost my phone. Where is the lost property office?", id: "dialogue:everyday-lost-phone:line-1"),
    DialogueLine("Staff", "안내 데스크에 물어보세요.", "Please ask at the information desk.", id: "dialogue:everyday-lost-phone:line-2"),
    DialogueLine("Traveler", "영어로 설명해 주실 수 있나요?", "Could you explain in English?", id: "dialogue:everyday-lost-phone:line-3"),
  ]),
  TravelDialogue("dialogue:everyday-restroom", "everyday", "Finding an available restroom", [
    DialogueLine("Traveler", "실례합니다. 화장실을 이용해도 되나요?", "Excuse me. May I use the restroom?", id: "dialogue:everyday-restroom:line-1"),
    DialogueLine("Staff", "지금은 사용 중이에요. 잠시 기다려 주세요.", "It is occupied now. Please wait a moment.", id: "dialogue:everyday-restroom:line-2"),
    DialogueLine("Traveler", "네, 감사합니다.", "All right. Thank you.", id: "dialogue:everyday-restroom:line-3"),
  ]),
  TravelDialogue("dialogue:card-restaurant", "restaurant", "Getting a table", [
    DialogueLine("Traveler", "두 명인데 자리 있어요?", "There are two of us. Do you have a table?", id: "dialogue:card-restaurant:line-1"),
    DialogueLine("Staff", "네, 이쪽으로 앉으세요.", "Yes, please sit over here.", id: "dialogue:card-restaurant:line-2"),
    DialogueLine("Traveler", "메뉴판 좀 주세요.", "Could I have the menu, please?", id: "dialogue:card-restaurant:line-3"),
  ]),
  TravelDialogue("dialogue:card-snack-shop", "restaurant", "Ordering at a snack bar", [
    DialogueLine("Traveler", "김밥 한 줄이랑 떡볶이 1인분 주세요.", "One roll of gimbap and one serving of tteokbokki, please.", id: "dialogue:card-snack-shop:line-1"),
    DialogueLine("Staff", "드시고 가세요?", "Will you eat here?", id: "dialogue:card-snack-shop:line-2"),
    DialogueLine("Traveler", "아니요, 포장해 주세요.", "No, to go, please.", id: "dialogue:card-snack-shop:line-3"),
  ]),
  TravelDialogue("dialogue:card-self-service", "restaurant", "Self-service water and side dishes", [
    DialogueLine("Traveler", "물은 어디 있어요?", "Where is the water?", id: "dialogue:card-self-service:line-1"),
    DialogueLine("Staff", "물은 셀프예요. 저쪽에 있어요.", "Water is self-service. It's over there.", id: "dialogue:card-self-service:line-2"),
    DialogueLine("Traveler", "반찬도 더 가져가도 돼요?", "Can I take more side dishes too?", id: "dialogue:card-self-service:line-3"),
    DialogueLine("Staff", "네, 드실 만큼 가져가세요.", "Yes, take as much as you'll eat.", id: "dialogue:card-self-service:line-4"),
  ]),
  TravelDialogue("dialogue:card-open", "restaurant", "Asking if it's open", [
    DialogueLine("Traveler", "지금 영업해요?", "Are you open now?", id: "dialogue:card-open:line-1"),
    DialogueLine("Staff", "네, 들어오세요.", "Yes, come on in.", id: "dialogue:card-open:line-2"),
    DialogueLine("Traveler", "영업시간이 어떻게 돼요?", "What are your business hours?", id: "dialogue:card-open:line-3"),
    DialogueLine("Staff", "밤 10시까지예요. 3시부터 5시까지는 브레이크 타임이에요.", "We're open until 10 p.m. Break time is from 3 to 5.", id: "dialogue:card-open:line-4"),
  ]),
  TravelDialogue("dialogue:card-cafe", "cafe", "Ordering a decaf to go", [
    DialogueLine("Traveler", "디카페인 아이스 아메리카노 한 잔 주세요.", "One iced decaf americano, please.", id: "dialogue:card-cafe:line-1"),
    DialogueLine("Staff", "매장에서 드시고 가세요?", "Will you have it here?", id: "dialogue:card-cafe:line-2"),
    DialogueLine("Traveler", "아니요, 포장이요. 영수증도 주세요.", "No, to go. And the receipt too, please.", id: "dialogue:card-cafe:line-3"),
  ]),
  TravelDialogue("dialogue:card-pickup", "cafe", "Picking up a drink", [
    DialogueLine("Staff", "주문하신 음료 나왔습니다.", "Your drink is ready.", id: "dialogue:card-pickup:line-1"),
    DialogueLine("Traveler", "감사합니다. 빨대는 어디 있어요?", "Thank you. Where are the straws?", id: "dialogue:card-pickup:line-2"),
    DialogueLine("Staff", "왼쪽 선반에 있어요.", "They're on the shelf to the left.", id: "dialogue:card-pickup:line-3"),
  ]),
  TravelDialogue("dialogue:card-exit", "transport", "Finding exit 2", [
    DialogueLine("Traveler", "시청역 2번 출구가 어디예요?", "Where is exit 2 of City Hall Station?", id: "dialogue:card-exit:line-1"),
    DialogueLine("Staff", "이쪽 방향으로 쭉 가세요.", "Go straight in this direction.", id: "dialogue:card-exit:line-2"),
    DialogueLine("Traveler", "감사합니다.", "Thank you.", id: "dialogue:card-exit:line-3"),
  ]),
  TravelDialogue("dialogue:card-subway", "transport", "Which subway line?", [
    DialogueLine("Traveler", "서울역에 가려면 몇 호선을 타야 해요?", "Which line do I take to get to Seoul Station?", id: "dialogue:card-subway:line-1"),
    DialogueLine("Staff", "4호선을 타세요.", "Take Line 4.", id: "dialogue:card-subway:line-2"),
    DialogueLine("Traveler", "노선도는 어디에 있어요?", "Where is the route map?", id: "dialogue:card-subway:line-3"),
    DialogueLine("Staff", "개찰구 옆에 있어요.", "It's next to the ticket gates.", id: "dialogue:card-subway:line-4"),
  ]),
  TravelDialogue("dialogue:card-boarding", "transport", "Finding the boarding area", [
    DialogueLine("Traveler", "강남 방면 타는 곳이 어디예요?", "Where do I board for Gangnam?", id: "dialogue:card-boarding:line-1"),
    DialogueLine("Staff", "계단 내려가서 오른쪽이에요.", "Go down the stairs; it's on the right.", id: "dialogue:card-boarding:line-2"),
    DialogueLine("Traveler", "막차는 몇 시예요?", "What time is the last train?", id: "dialogue:card-boarding:line-3"),
    DialogueLine("Staff", "밤 12시쯤이에요.", "Around midnight.", id: "dialogue:card-boarding:line-4"),
  ]),
  TravelDialogue("dialogue:card-bus-stop", "transport", "Taking the airport bus", [
    DialogueLine("Traveler", "공항에 가고 싶어요. 여기서 공항버스를 타요?", "I want to go to the airport. Do I take the airport bus here?", id: "dialogue:card-bus-stop:line-1"),
    DialogueLine("Local", "네, 6001번 버스를 타세요.", "Yes, take bus number 6001.", id: "dialogue:card-bus-stop:line-2"),
    DialogueLine("Traveler", "감사합니다.", "Thank you.", id: "dialogue:card-bus-stop:line-3"),
  ]),
  TravelDialogue("dialogue:card-taxi-stand", "transport", "Taking a taxi", [
    DialogueLine("Traveler", "명동까지 가 주세요.", "To Myeongdong, please.", id: "dialogue:card-taxi-stand:line-1"),
    DialogueLine("Driver", "네, 안전벨트 매 주세요.", "Sure. Please fasten your seat belt.", id: "dialogue:card-taxi-stand:line-2"),
    DialogueLine("Traveler", "요금은 카드로 내도 돼요?", "Can I pay the fare by card?", id: "dialogue:card-taxi-stand:line-3"),
    DialogueLine("Driver", "네, 됩니다.", "Yes, you can.", id: "dialogue:card-taxi-stand:line-4"),
  ]),
  TravelDialogue("dialogue:card-store", "shopping", "Paying at a convenience store", [
    DialogueLine("Staff", "봉투 필요하세요?", "Do you need a bag?", id: "dialogue:card-store:line-1"),
    DialogueLine("Traveler", "네, 하나 주세요.", "Yes, one please.", id: "dialogue:card-store:line-2"),
    DialogueLine("Staff", "영수증 드릴까요?", "Would you like the receipt?", id: "dialogue:card-store:line-3"),
    DialogueLine("Traveler", "아니요, 괜찮아요.", "No, that's fine.", id: "dialogue:card-store:line-4"),
  ]),
  TravelDialogue("dialogue:card-discount", "shopping", "Asking about a sale", [
    DialogueLine("Traveler", "이것도 할인해요?", "Is this discounted too?", id: "dialogue:card-discount:line-1"),
    DialogueLine("Staff", "네, 세일 중이라 30% 할인이에요.", "Yes, it's on sale, so it's 30% off.", id: "dialogue:card-discount:line-2"),
    DialogueLine("Traveler", "다른 사이즈도 있어요?", "Do you have it in another size?", id: "dialogue:card-discount:line-3"),
    DialogueLine("Staff", "네, 잠시만 기다려 주세요.", "Yes, just a moment, please.", id: "dialogue:card-discount:line-4"),
  ]),
  TravelDialogue("dialogue:card-tax-free", "shopping", "Shopping tax-free", [
    DialogueLine("Traveler", "여기 면세 돼요?", "Can I buy tax-free here?", id: "dialogue:card-tax-free:line-1"),
    DialogueLine("Staff", "네, 여권 있으세요?", "Yes. Do you have your passport?", id: "dialogue:card-tax-free:line-2"),
    DialogueLine("Traveler", "네, 여기 있어요.", "Yes, here it is.", id: "dialogue:card-tax-free:line-3"),
    DialogueLine("Staff", "세금 환급은 공항에서 받으시면 돼요.", "You can get the tax refund at the airport.", id: "dialogue:card-tax-free:line-4"),
  ]),
  TravelDialogue("dialogue:card-hotel", "stay", "Checking in at a hotel", [
    DialogueLine("Traveler", "안녕하세요. 체크인하려고요. 예약했어요.", "Hello. I'd like to check in. I have a reservation.", id: "dialogue:card-hotel:line-1"),
    DialogueLine("Staff", "여권 좀 보여 주시겠어요?", "May I see your passport?", id: "dialogue:card-hotel:line-2"),
    DialogueLine("Traveler", "네, 여기요. 체크아웃은 몇 시예요?", "Sure, here. What time is check-out?", id: "dialogue:card-hotel:line-3"),
    DialogueLine("Staff", "오전 11시예요.", "It's at 11 a.m.", id: "dialogue:card-hotel:line-4"),
  ]),
  TravelDialogue("dialogue:card-elevator", "stay", "Breakfast floor and hours", [
    DialogueLine("Traveler", "조식은 몇 층에서 먹어요?", "Which floor is breakfast on?", id: "dialogue:card-elevator:line-1"),
    DialogueLine("Staff", "2층 식당이에요. 엘리베이터를 타고 가세요.", "It's in the restaurant on the 2nd floor. Please take the elevator.", id: "dialogue:card-elevator:line-2"),
    DialogueLine("Traveler", "몇 시부터예요?", "From what time?", id: "dialogue:card-elevator:line-3"),
    DialogueLine("Staff", "아침 7시부터 10시까지예요.", "From 7 to 10 a.m.", id: "dialogue:card-elevator:line-4"),
  ]),
  TravelDialogue("dialogue:card-entrance", "directions", "Finding an entrance", [
    DialogueLine("Traveler", "실례합니다. 박물관 입구가 어디예요?", "Excuse me, where is the museum entrance?", id: "dialogue:card-entrance:line-1"),
    DialogueLine("Local", "이 길로 똑바로 가면 오른쪽에 있어요.", "Go straight along this road and it's on your right.", id: "dialogue:card-entrance:line-2"),
    DialogueLine("Traveler", "근처예요?", "Is it nearby?", id: "dialogue:card-entrance:line-3"),
    DialogueLine("Local", "네, 걸어서 5분이에요.", "Yes, it's a five-minute walk.", id: "dialogue:card-entrance:line-4"),
  ]),
  TravelDialogue("dialogue:card-underpass", "directions", "Crossing by underpass", [
    DialogueLine("Traveler", "길 건너편으로 어떻게 가요?", "How do I get to the other side of the street?", id: "dialogue:card-underpass:line-1"),
    DialogueLine("Local", "저기 지하도로 내려가세요.", "Go down into that underpass over there.", id: "dialogue:card-underpass:line-2"),
    DialogueLine("Traveler", "계단만 있어요?", "Are there only stairs?", id: "dialogue:card-underpass:line-3"),
    DialogueLine("Local", "아니요, 옆에 엘리베이터도 있어요.", "No, there's an elevator next to it too.", id: "dialogue:card-underpass:line-4"),
  ]),
  TravelDialogue("dialogue:card-information", "directions", "Asking the way to an address", [
    DialogueLine("Traveler", "실례합니다. 이 주소로 어떻게 가요?", "Excuse me, how do I get to this address?", id: "dialogue:card-information:line-1"),
    DialogueLine("Staff", "여기서 걸어서 10분쯤 걸려요. 지도에 표시해 드릴게요.", "It's about a 10-minute walk from here. I'll mark it on a map for you.", id: "dialogue:card-information:line-2"),
    DialogueLine("Traveler", "영어 지도도 있어요?", "Do you have an English map too?", id: "dialogue:card-information:line-3"),
    DialogueLine("Staff", "네, 여기 있어요.", "Yes, here you are.", id: "dialogue:card-information:line-4"),
  ]),
  TravelDialogue("dialogue:card-tourist-information", "sightseeing", "Asking for a recommendation", [
    DialogueLine("Traveler", "이 근처에 가 볼 만한 관광지를 추천해 주세요.", "Could you recommend a sight worth visiting near here?", id: "dialogue:card-tourist-information:line-1"),
    DialogueLine("Staff", "경복궁이 가까워요. 걸어서 10분이에요.", "Gyeongbokgung Palace is close. It's a 10-minute walk.", id: "dialogue:card-tourist-information:line-2"),
    DialogueLine("Traveler", "죄송하지만 천천히 말해 주세요.", "Sorry, could you speak slowly, please?", id: "dialogue:card-tourist-information:line-3"),
    DialogueLine("Staff", "경복궁이요. 걸어서 10분이요.", "Gyeongbokgung. Ten minutes on foot.", id: "dialogue:card-tourist-information:line-4"),
  ]),
  TravelDialogue("dialogue:card-ticket-office", "sightseeing", "Buying admission tickets", [
    DialogueLine("Traveler", "입장권 두 장 주세요.", "Two admission tickets, please.", id: "dialogue:card-ticket-office:line-1"),
    DialogueLine("Staff", "성인 두 분이세요?", "Two adults?", id: "dialogue:card-ticket-office:line-2"),
    DialogueLine("Traveler", "네. 입장료가 얼마예요?", "Yes. How much is admission?", id: "dialogue:card-ticket-office:line-3"),
    DialogueLine("Staff", "한 분에 3천 원이에요.", "It's 3,000 won per person.", id: "dialogue:card-ticket-office:line-4"),
  ]),
  TravelDialogue("dialogue:card-museum", "sightseeing", "Museum hours", [
    DialogueLine("Traveler", "박물관은 몇 시까지 해요?", "Until what time is the museum open?", id: "dialogue:card-museum:line-1"),
    DialogueLine("Staff", "저녁 6시까지예요. 월요일은 휴관이에요.", "Until 6 p.m. It's closed on Mondays.", id: "dialogue:card-museum:line-2"),
    DialogueLine("Traveler", "지금 특별 전시도 해요?", "Is there a special exhibition now?", id: "dialogue:card-museum:line-3"),
    DialogueLine("Staff", "네, 2층에서 하고 있어요.", "Yes, it's on the 2nd floor.", id: "dialogue:card-museum:line-4"),
  ]),
  TravelDialogue("dialogue:card-no-photos", "sightseeing", "Where photos are not allowed", [
    DialogueLine("Traveler", "여기서 사진 찍어도 돼요?", "May I take photos here?", id: "dialogue:card-no-photos:line-1"),
    DialogueLine("Staff", "죄송하지만 여기는 촬영 금지예요.", "I'm sorry, but photography isn't allowed here.", id: "dialogue:card-no-photos:line-2"),
    DialogueLine("Traveler", "영상도 안 돼요?", "Not video either?", id: "dialogue:card-no-photos:line-3"),
    DialogueLine("Staff", "네, 영상도 안 돼요.", "That's right, no video either.", id: "dialogue:card-no-photos:line-4"),
  ]),
  TravelDialogue("dialogue:card-lost-property", "everyday", "Reporting a lost phone", [
    DialogueLine("Traveler", "휴대전화를 잃어버렸어요.", "I lost my mobile phone.", id: "dialogue:card-lost-property:line-1"),
    DialogueLine("Staff", "어디에서 잃어버리셨어요?", "Where did you lose it?", id: "dialogue:card-lost-property:line-2"),
    DialogueLine("Traveler", "2호선 지하철에서요.", "On a Line 2 subway train.", id: "dialogue:card-lost-property:line-3"),
    DialogueLine("Staff", "여기에 연락처를 적어 주세요.", "Please write your contact number here.", id: "dialogue:card-lost-property:line-4"),
  ]),
  TravelDialogue("dialogue:card-police-station", "everyday", "Lost wallet at the police station", [
    DialogueLine("Traveler", "도와주세요. 지갑을 잃어버렸어요.", "Please help me. I lost my wallet.", id: "dialogue:card-police-station:line-1"),
    DialogueLine("Officer", "언제 어디에서 잃어버리셨어요?", "When and where did you lose it?", id: "dialogue:card-police-station:line-2"),
    DialogueLine("Traveler", "한 시간 전에 버스에서요.", "On a bus, about an hour ago.", id: "dialogue:card-police-station:line-3"),
    DialogueLine("Officer", "이 분실 신고서를 작성해 주세요.", "Please fill out this lost-item report.", id: "dialogue:card-police-station:line-4"),
  ]),
  TravelDialogue("dialogue:card-hospital", "everyday", "Seeing a doctor", [
    DialogueLine("Traveler", "배가 너무 아파요. 진료 받을 수 있어요?", "My stomach hurts a lot. Can I see a doctor?", id: "dialogue:card-hospital:line-1"),
    DialogueLine("Staff", "네, 먼저 접수해 주세요. 여권 있으세요?", "Yes, please register first. Do you have your passport?", id: "dialogue:card-hospital:line-2"),
    DialogueLine("Traveler", "네, 여기 있어요.", "Yes, here it is.", id: "dialogue:card-hospital:line-3"),
  ]),
  TravelDialogue("dialogue:card-emergency-exit", "everyday", "Finding the emergency exit", [
    DialogueLine("Traveler", "비상구가 어디예요?", "Where is the emergency exit?", id: "dialogue:card-emergency-exit:line-1"),
    DialogueLine("Staff", "복도 끝에 있어요.", "It's at the end of the hallway.", id: "dialogue:card-emergency-exit:line-2"),
    DialogueLine("Traveler", "불이 나면 엘리베이터를 타도 돼요?", "If there's a fire, can I use the elevator?", id: "dialogue:card-emergency-exit:line-3"),
    DialogueLine("Staff", "아니요, 꼭 계단을 이용하세요.", "No, be sure to use the stairs.", id: "dialogue:card-emergency-exit:line-4"),
  ]),
  TravelDialogue("dialogue:card-no-smoking", "everyday", "Finding a smoking area", [
    DialogueLine("Traveler", "여기서 담배 피워도 돼요?", "Can I smoke here?", id: "dialogue:card-no-smoking:line-1"),
    DialogueLine("Local", "아니요, 여기는 금연이에요.", "No, this is a no-smoking area.", id: "dialogue:card-no-smoking:line-2"),
    DialogueLine("Traveler", "흡연 구역은 어디예요?", "Where is the smoking area?", id: "dialogue:card-no-smoking:line-3"),
    DialogueLine("Local", "건물 뒤에 있어요.", "It's behind the building.", id: "dialogue:card-no-smoking:line-4"),
  ]),
];
const dialogueSignLinks = <String, List<String>>{"dialogue:restaurant-dine-in": ["sign:restaurant", "sign:dine-in"], "dialogue:restaurant-allergy": ["sign:menu", "sign:order"], "dialogue:cafe-iced-latte": ["sign:order-counter", "sign:pickup"], "dialogue:cafe-milk": ["sign:cafe", "sign:takeout"], "dialogue:transport-top-up": ["sign:card-top-up"], "dialogue:transport-transfer": ["sign:transfer", "sign:platform"], "dialogue:shopping-exchange": ["sign:exchange", "sign:cashier"], "dialogue:shopping-pharmacy": ["sign:pharmacy"], "dialogue:stay-check-in": ["sign:front-desk", "sign:check-in"], "dialogue:stay-wifi-towels": ["sign:guest-room", "sign:wifi"], "dialogue:directions-crosswalk": ["sign:crosswalk", "sign:this-way"], "dialogue:directions-construction": ["sign:construction", "sign:underpass"], "dialogue:sightseeing-tickets": ["sign:museum", "sign:ticket-office", "sign:admission-ticket"], "dialogue:sightseeing-photos": ["sign:photos-allowed", "sign:no-photos", "sign:exhibition"], "dialogue:everyday-lost-phone": ["sign:lost-property", "sign:police-station"], "dialogue:everyday-restroom": ["sign:restroom", "sign:occupied"], "dialogue:card-restaurant": ["sign:restaurant"], "dialogue:card-snack-shop": ["sign:snack-shop"], "dialogue:card-self-service": ["sign:self-service"], "dialogue:card-open": ["sign:open"], "dialogue:card-cafe": ["sign:cafe"], "dialogue:card-pickup": ["sign:pickup"], "dialogue:card-exit": ["sign:exit"], "dialogue:card-subway": ["sign:subway"], "dialogue:card-boarding": ["sign:boarding"], "dialogue:card-bus-stop": ["sign:bus-stop"], "dialogue:card-taxi-stand": ["sign:taxi-stand"], "dialogue:card-store": ["sign:store"], "dialogue:card-discount": ["sign:discount"], "dialogue:card-tax-free": ["sign:tax-free"], "dialogue:card-hotel": ["sign:hotel"], "dialogue:card-elevator": ["sign:elevator"], "dialogue:card-entrance": ["sign:entrance"], "dialogue:card-underpass": ["sign:underpass"], "dialogue:card-information": ["sign:information"], "dialogue:card-tourist-information": ["sign:tourist-information"], "dialogue:card-ticket-office": ["sign:ticket-office"], "dialogue:card-museum": ["sign:museum"], "dialogue:card-no-photos": ["sign:no-photos"], "dialogue:card-lost-property": ["sign:lost-property"], "dialogue:card-police-station": ["sign:police-station"], "dialogue:card-hospital": ["sign:hospital"], "dialogue:card-emergency-exit": ["sign:emergency-exit"], "dialogue:card-no-smoking": ["sign:no-smoking"]};
const dialogueWordLinks = <String, List<String>>{"dialogue:restaurant-dine-in": ["vocab:table", "vocab:serving", "vocab:rice"], "dialogue:restaurant-allergy": ["vocab:allergy", "vocab:spicy", "menu"], "dialogue:cafe-iced-latte": ["vocab:latte", "vocab:ice", "vocab:cup-size"], "dialogue:cafe-milk": ["vocab:milk", "vocab:sugar", "takeaway"], "dialogue:transport-top-up": ["vocab:transport-card", "vocab:top-up", "vocab:fare"], "dialogue:transport-transfer": ["vocab:transfer", "vocab:platform", "vocab:destination"], "dialogue:shopping-exchange": ["vocab:exchange", "vocab:clothing-size", "vocab:receipt"], "dialogue:shopping-pharmacy": ["vocab:medicine", "vocab:cold", "vocab:headache", "vocab:pharmacist", "vocab:prescription"], "dialogue:stay-check-in": ["reservation", "vocab:check-in", "vocab:front-desk", "vocab:floor"], "dialogue:stay-wifi-towels": ["vocab:towel", "vocab:wifi", "vocab:password"], "dialogue:directions-crosswalk": ["vocab:crosswalk", "vocab:left", "vocab:intersection"], "dialogue:directions-construction": ["vocab:straight", "vocab:right", "vocab:nearby"], "dialogue:sightseeing-tickets": ["museum", "vocab:admission", "vocab:opening-hours"], "dialogue:sightseeing-photos": ["photo", "vocab:flash", "vocab:exhibition"], "dialogue:everyday-lost-phone": ["vocab:lost-item", "vocab:phone", "vocab:belongings"], "dialogue:everyday-restroom": ["restroom", "vocab:help-desk", "sorry"], "dialogue:card-restaurant": ["vocab:seat", "menu", "vocab:order", "checkout"], "dialogue:card-snack-shop": ["gimbap", "vocab:tteokbokki", "vocab:serving", "takeaway"], "dialogue:card-self-service": ["water", "vocab:side-dish", "vocab:spoon", "vocab:chopsticks"], "dialogue:card-open": ["vocab:business-hours", "vocab:break-time"], "dialogue:card-cafe": ["vocab:iced", "vocab:decaf", "takeaway"], "dialogue:card-pickup": ["vocab:pager", "vocab:straw", "vocab:cup"], "dialogue:card-exit": ["vocab:station", "vocab:direction"], "dialogue:card-subway": ["vocab:line", "vocab:route"], "dialogue:card-boarding": ["vocab:bound-for", "vocab:first-train", "vocab:last-train"], "dialogue:card-bus-stop": ["vocab:bus", "vocab:airport"], "dialogue:card-taxi-stand": ["vocab:taxi", "vocab:destination", "vocab:fare"], "dialogue:card-store": ["vocab:shopping-bag", "vocab:receipt"], "dialogue:card-discount": ["vocab:sale", "vocab:clothing-size", "price"], "dialogue:card-tax-free": ["vocab:passport", "vocab:tax-refund"], "dialogue:card-hotel": ["reservation", "vocab:check-in", "vocab:check-out"], "dialogue:card-elevator": ["vocab:floor", "vocab:breakfast"], "dialogue:card-entrance": ["vocab:straight", "vocab:right", "vocab:nearby"], "dialogue:card-underpass": ["vocab:across", "vocab:stairs"], "dialogue:card-information": ["map", "vocab:address", "vocab:english"], "dialogue:card-tourist-information": ["vocab:tourist-spot", "vocab:recommend"], "dialogue:card-ticket-office": ["vocab:admission-ticket", "vocab:admission", "vocab:adult"], "dialogue:card-museum": ["vocab:opening-hours", "vocab:closed-day", "vocab:exhibition"], "dialogue:card-no-photos": ["photo", "vocab:video"], "dialogue:card-lost-property": ["vocab:lost-item", "vocab:mobile-phone", "vocab:contact"], "dialogue:card-police-station": ["vocab:police", "vocab:wallet", "vocab:report"], "dialogue:card-hospital": ["vocab:reception", "vocab:painful"], "dialogue:card-emergency-exit": ["vocab:hallway", "vocab:fire", "vocab:stairs"], "dialogue:card-no-smoking": ["vocab:cigarette", "vocab:smoking-area"]};
