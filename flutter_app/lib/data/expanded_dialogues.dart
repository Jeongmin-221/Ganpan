// Generated from tool/expanded_dialogues.json.
import 'travel_catalog.dart';

const expandedDialogues = <TravelDialogue>[
  TravelDialogue(
    "dialogue:restaurant-dine-in",
    "restaurant",
    "A table for two",
    [
      DialogueLine(
        "Traveler",
        "두 명인데, 자리가 있나요?",
        "Is there a table for two?",
        id: "dialogue:restaurant-dine-in:line-1",
      ),
      DialogueLine(
        "Staff",
        "네, 이 테이블에 앉으세요.",
        "Yes, please sit at this table.",
        id: "dialogue:restaurant-dine-in:line-2",
      ),
      DialogueLine(
        "Traveler",
        "밥 두 공기 주세요.",
        "Two bowls of rice, please.",
        id: "dialogue:restaurant-dine-in:line-3",
      ),
    ],
  ),
  TravelDialogue(
    "dialogue:restaurant-allergy",
    "restaurant",
    "Checking ingredients",
    [
      DialogueLine(
        "Traveler",
        "땅콩 알레르기가 있어요. 이 음식에 땅콩이 들어가나요?",
        "I have a peanut allergy. Does this dish contain peanuts?",
        id: "dialogue:restaurant-allergy:line-1",
      ),
      DialogueLine(
        "Staff",
        "주방에 확인해 볼게요.",
        "I will check with the kitchen.",
        id: "dialogue:restaurant-allergy:line-2",
      ),
      DialogueLine(
        "Traveler",
        "감사합니다. 맵지 않게 해 주실 수 있나요?",
        "Thank you. Could you make it not spicy?",
        id: "dialogue:restaurant-allergy:line-3",
      ),
    ],
  ),
  TravelDialogue("dialogue:cafe-iced-latte", "cafe", "Ordering an iced latte", [
    DialogueLine(
      "Traveler",
      "아이스 라테 한 잔 주세요.",
      "One iced latte, please.",
      id: "dialogue:cafe-iced-latte:line-1",
    ),
    DialogueLine(
      "Staff",
      "어떤 크기로 드릴까요?",
      "What size would you like?",
      id: "dialogue:cafe-iced-latte:line-2",
    ),
    DialogueLine(
      "Traveler",
      "작은 걸로요. 얼음은 조금만 넣어 주세요.",
      "A small one. Just a little ice, please.",
      id: "dialogue:cafe-iced-latte:line-3",
    ),
  ]),
  TravelDialogue("dialogue:cafe-milk", "cafe", "Milk and sugar", [
    DialogueLine(
      "Traveler",
      "우유를 따로 주실 수 있나요?",
      "Could I have the milk separately?",
      id: "dialogue:cafe-milk:line-1",
    ),
    DialogueLine(
      "Staff",
      "네, 설탕도 필요하세요?",
      "Yes. Would you also like sugar?",
      id: "dialogue:cafe-milk:line-2",
    ),
    DialogueLine(
      "Traveler",
      "아니요, 괜찮아요. 포장해 주세요.",
      "No, thank you. To go, please.",
      id: "dialogue:cafe-milk:line-3",
    ),
  ]),
  TravelDialogue(
    "dialogue:transport-top-up",
    "transport",
    "Topping up a transport card",
    [
      DialogueLine(
        "Traveler",
        "교통카드를 충전하고 싶어요.",
        "I would like to top up my transport card.",
        id: "dialogue:transport-top-up:line-1",
      ),
      DialogueLine(
        "Staff",
        "얼마를 충전하시겠어요?",
        "How much would you like to add?",
        id: "dialogue:transport-top-up:line-2",
      ),
      DialogueLine(
        "Traveler",
        "만 원 충전해 주세요.",
        "Please add ten thousand won.",
        id: "dialogue:transport-top-up:line-3",
      ),
    ],
  ),
  TravelDialogue(
    "dialogue:transport-transfer",
    "transport",
    "Finding a transfer platform",
    [
      DialogueLine(
        "Traveler",
        "2호선으로 환승하려면 어디로 가야 해요?",
        "Where should I go to transfer to Line 2?",
        id: "dialogue:transport-transfer:line-1",
      ),
      DialogueLine(
        "Staff",
        "환승 표지를 따라가세요.",
        "Please follow the transfer signs.",
        id: "dialogue:transport-transfer:line-2",
      ),
      DialogueLine(
        "Traveler",
        "감사합니다. 승강장은 아래층에 있나요?",
        "Thank you. Is the platform downstairs?",
        id: "dialogue:transport-transfer:line-3",
      ),
    ],
  ),
  TravelDialogue(
    "dialogue:shopping-exchange",
    "shopping",
    "Exchanging a size",
    [
      DialogueLine(
        "Traveler",
        "이 옷을 다른 사이즈로 교환할 수 있나요?",
        "Can I exchange this for another size?",
        id: "dialogue:shopping-exchange:line-1",
      ),
      DialogueLine(
        "Staff",
        "영수증을 보여 주시겠어요?",
        "Could you show me the receipt?",
        id: "dialogue:shopping-exchange:line-2",
      ),
      DialogueLine(
        "Traveler",
        "네, 여기 있어요.",
        "Yes, here it is.",
        id: "dialogue:shopping-exchange:line-3",
      ),
    ],
  ),
  TravelDialogue("dialogue:shopping-pharmacy", "shopping", "At a pharmacy", [
    DialogueLine(
      "Traveler",
      "감기약이 있나요?",
      "Do you have medicine for a cold?",
      id: "dialogue:shopping-pharmacy:line-1",
    ),
    DialogueLine(
      "Pharmacist",
      "어떤 증상이 있으세요?",
      "What symptoms do you have?",
      id: "dialogue:shopping-pharmacy:line-2",
    ),
    DialogueLine(
      "Traveler",
      "기침이 나고 머리가 아파요.",
      "I have a cough and a headache.",
      id: "dialogue:shopping-pharmacy:line-3",
    ),
  ]),
  TravelDialogue(
    "dialogue:stay-check-in",
    "stay",
    "Checking in at the front desk",
    [
      DialogueLine(
        "Traveler",
        "체크인하려고요. 예약했어요.",
        "I would like to check in. I have a reservation.",
        id: "dialogue:stay-check-in:line-1",
      ),
      DialogueLine(
        "Staff",
        "예약하신 성함을 알려 주세요.",
        "Please tell me the name on the reservation.",
        id: "dialogue:stay-check-in:line-2",
      ),
      DialogueLine(
        "Traveler",
        "김민수예요. 방은 몇 층인가요?",
        "It is Kim Minsu. What floor is the room on?",
        id: "dialogue:stay-check-in:line-3",
      ),
    ],
  ),
  TravelDialogue(
    "dialogue:stay-wifi-towels",
    "stay",
    "Asking for room essentials",
    [
      DialogueLine(
        "Traveler",
        "수건 한 장 더 받을 수 있을까요?",
        "Could I have one more towel?",
        id: "dialogue:stay-wifi-towels:line-1",
      ),
      DialogueLine(
        "Staff",
        "네, 가져다드릴게요.",
        "Yes, I will bring one to you.",
        id: "dialogue:stay-wifi-towels:line-2",
      ),
      DialogueLine(
        "Traveler",
        "감사합니다. 와이파이 비밀번호도 알려 주세요.",
        "Thank you. Please also tell me the Wi-Fi password.",
        id: "dialogue:stay-wifi-towels:line-3",
      ),
    ],
  ),
  TravelDialogue(
    "dialogue:directions-crosswalk",
    "directions",
    "Finding the crosswalk",
    [
      DialogueLine(
        "Traveler",
        "길을 건너고 싶은데, 횡단보도가 어디예요?",
        "I would like to cross the road. Where is the crosswalk?",
        id: "dialogue:directions-crosswalk:line-1",
      ),
      DialogueLine(
        "Local",
        "앞 사거리에서 왼쪽으로 가세요.",
        "Turn left at the intersection ahead.",
        id: "dialogue:directions-crosswalk:line-2",
      ),
      DialogueLine(
        "Traveler",
        "저쪽이요? 감사합니다.",
        "Over there? Thank you.",
        id: "dialogue:directions-crosswalk:line-3",
      ),
    ],
  ),
  TravelDialogue(
    "dialogue:directions-construction",
    "directions",
    "Walking around construction",
    [
      DialogueLine(
        "Traveler",
        "공사 중인데, 이 길로 가도 되나요?",
        "There is construction. Can I use this path?",
        id: "dialogue:directions-construction:line-1",
      ),
      DialogueLine(
        "Local",
        "오른쪽 길로 돌아가세요.",
        "Please go around using the path on the right.",
        id: "dialogue:directions-construction:line-2",
      ),
      DialogueLine(
        "Traveler",
        "그다음에는 똑바로 가면 되나요?",
        "Should I go straight after that?",
        id: "dialogue:directions-construction:line-3",
      ),
    ],
  ),
  TravelDialogue(
    "dialogue:sightseeing-tickets",
    "sightseeing",
    "Buying museum tickets",
    [
      DialogueLine(
        "Traveler",
        "입장권 두 장 주세요. 입장료가 얼마예요?",
        "Two tickets, please. How much is admission?",
        id: "dialogue:sightseeing-tickets:line-1",
      ),
      DialogueLine(
        "Staff",
        "성인 한 분에 만 원이에요.",
        "It is ten thousand won per adult.",
        id: "dialogue:sightseeing-tickets:line-2",
      ),
      DialogueLine(
        "Traveler",
        "운영 시간은 몇 시까지예요?",
        "Until what time are you open?",
        id: "dialogue:sightseeing-tickets:line-3",
      ),
    ],
  ),
  TravelDialogue(
    "dialogue:sightseeing-photos",
    "sightseeing",
    "Asking about photography",
    [
      DialogueLine(
        "Traveler",
        "이 전시실에서 사진을 찍어도 되나요?",
        "May I take photos in this exhibition room?",
        id: "dialogue:sightseeing-photos:line-1",
      ),
      DialogueLine(
        "Staff",
        "네, 하지만 플래시는 사용하지 마세요.",
        "Yes, but please do not use flash.",
        id: "dialogue:sightseeing-photos:line-2",
      ),
      DialogueLine(
        "Traveler",
        "알겠습니다. 감사합니다.",
        "Understood. Thank you.",
        id: "dialogue:sightseeing-photos:line-3",
      ),
    ],
  ),
  TravelDialogue("dialogue:everyday-lost-phone", "everyday", "A lost phone", [
    DialogueLine(
      "Traveler",
      "휴대전화를 잃어버렸어요. 분실물 센터가 어디예요?",
      "I lost my phone. Where is the lost property office?",
      id: "dialogue:everyday-lost-phone:line-1",
    ),
    DialogueLine(
      "Staff",
      "안내 데스크에 물어보세요.",
      "Please ask at the information desk.",
      id: "dialogue:everyday-lost-phone:line-2",
    ),
    DialogueLine(
      "Traveler",
      "영어로 설명해 주실 수 있나요?",
      "Could you explain in English?",
      id: "dialogue:everyday-lost-phone:line-3",
    ),
  ]),
  TravelDialogue(
    "dialogue:everyday-restroom",
    "everyday",
    "Finding an available restroom",
    [
      DialogueLine(
        "Traveler",
        "실례합니다. 화장실을 이용해도 되나요?",
        "Excuse me. May I use the restroom?",
        id: "dialogue:everyday-restroom:line-1",
      ),
      DialogueLine(
        "Staff",
        "지금은 사용 중이에요. 잠시 기다려 주세요.",
        "It is occupied now. Please wait a moment.",
        id: "dialogue:everyday-restroom:line-2",
      ),
      DialogueLine(
        "Traveler",
        "네, 감사합니다.",
        "All right. Thank you.",
        id: "dialogue:everyday-restroom:line-3",
      ),
    ],
  ),
];
const dialogueSignLinks = <String, List<String>>{
  "dialogue:restaurant-dine-in": ["sign:restaurant", "sign:dine-in"],
  "dialogue:restaurant-allergy": ["sign:menu", "sign:order"],
  "dialogue:cafe-iced-latte": ["sign:order-counter", "sign:pickup"],
  "dialogue:cafe-milk": ["sign:cafe", "sign:takeout"],
  "dialogue:transport-top-up": ["sign:card-top-up"],
  "dialogue:transport-transfer": ["sign:transfer", "sign:platform"],
  "dialogue:shopping-exchange": ["sign:exchange", "sign:cashier"],
  "dialogue:shopping-pharmacy": ["sign:pharmacy"],
  "dialogue:stay-check-in": ["sign:front-desk", "sign:check-in"],
  "dialogue:stay-wifi-towels": ["sign:guest-room", "sign:wifi"],
  "dialogue:directions-crosswalk": ["sign:crosswalk", "sign:this-way"],
  "dialogue:directions-construction": ["sign:construction", "sign:underpass"],
  "dialogue:sightseeing-tickets": [
    "sign:museum",
    "sign:ticket-office",
    "sign:admission-ticket",
  ],
  "dialogue:sightseeing-photos": [
    "sign:photos-allowed",
    "sign:no-photos",
    "sign:exhibition",
  ],
  "dialogue:everyday-lost-phone": ["sign:lost-property", "sign:police-station"],
  "dialogue:everyday-restroom": ["sign:restroom", "sign:occupied"],
};
const dialogueWordLinks = <String, List<String>>{
  "dialogue:restaurant-dine-in": ["vocab:table", "vocab:serving", "vocab:rice"],
  "dialogue:restaurant-allergy": ["vocab:allergy", "vocab:spicy", "menu"],
  "dialogue:cafe-iced-latte": ["vocab:latte", "vocab:ice", "vocab:cup-size"],
  "dialogue:cafe-milk": ["vocab:milk", "vocab:sugar", "takeaway"],
  "dialogue:transport-top-up": [
    "vocab:transport-card",
    "vocab:top-up",
    "vocab:fare",
  ],
  "dialogue:transport-transfer": [
    "vocab:transfer",
    "vocab:platform",
    "vocab:destination",
  ],
  "dialogue:shopping-exchange": [
    "vocab:exchange",
    "vocab:clothing-size",
    "vocab:receipt",
  ],
  "dialogue:shopping-pharmacy": [
    "vocab:medicine",
    "vocab:cold",
    "vocab:headache",
    "vocab:pharmacist",
    "vocab:prescription",
  ],
  "dialogue:stay-check-in": [
    "reservation",
    "vocab:check-in",
    "vocab:front-desk",
    "vocab:floor",
  ],
  "dialogue:stay-wifi-towels": ["vocab:towel", "vocab:wifi", "vocab:password"],
  "dialogue:directions-crosswalk": [
    "vocab:crosswalk",
    "vocab:left",
    "vocab:intersection",
  ],
  "dialogue:directions-construction": [
    "vocab:straight",
    "vocab:right",
    "vocab:nearby",
  ],
  "dialogue:sightseeing-tickets": [
    "museum",
    "vocab:admission",
    "vocab:opening-hours",
  ],
  "dialogue:sightseeing-photos": ["photo", "vocab:flash", "vocab:exhibition"],
  "dialogue:everyday-lost-phone": [
    "vocab:lost-item",
    "vocab:phone",
    "vocab:belongings",
  ],
  "dialogue:everyday-restroom": ["restroom", "vocab:help-desk", "sorry"],
};
