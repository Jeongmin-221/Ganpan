# Traversation

한국을 여행하는 외국인을 위한 Flutter 앱이다. 실제 여행 상황에서 만나는 간판·단어·회화를 학습하고, 기기 안에서 실행되는 번역으로 현장 대화를 돕는다. 저장소 내부 패키지명과 Android 표시 이름은 초기 명칭인 Ganpan/간판한글을 유지한다.

## 현재 기능

- **학습:** 8개 여행 카테고리에서 간판 → 단어 → 회화 순서로 학습 (고유 간판 68개, 단어 113개, 상황별 회화 24개)
- **단어장·간판:** 카테고리별 탐색, 검색, 번역 저장 표현 관리
- **통역:** Hy-MT2 1.8B Q4_K_M + 확인된 용어 지시(HY-C) 기반 영어↔한국어 온디바이스 번역, 음성 입력·읽기, 복사·저장
- **다국어 UI:** en, ko-KR, zh-CN, ja-JP, zh-TW, zh-HK
- **도구:** 긴급 연락처(SOS), 복습·퀴즈·학습 기록, 사용자 설정

간판 카메라 인식(OCR)은 구현되어 있지 않다. 앱은 ‘준비 중’ 안내와 대체 동선만 제공한다. 번역 모델은 APK에 포함되지 않으므로 새 기기에는 약 1.13GB의 GGUF 파일을 별도로 가져와야 한다. 절차는 [제출 준비 문서](flutter_app/docs/SUBMISSION_READINESS_2026-11-04.md)에 있다.

## 실행

```powershell
cd flutter_app
flutter pub get
dart analyze lib test tool
flutter test --no-pub --concurrency=2
flutter build apk --debug --target-platform android-arm64 --no-pub
```

## 폴더

| 경로 | 내용 |
| --- | --- |
| `flutter_app/` | 정식 앱 |
| `presentation/` | 최종 발표자료 |
| `docs/`, `flutter_app/docs/` | 개발·QA 기록 |
| `model_lab/` | 번역 모델 비교 실측 기록 (코드는 커밋 `9e98fe3`에 보관) |
| `design/`, `ganpan-design.html` | 초기 HTML 프로토타입 |
| `*.docx` | 기획 문서 (PRD·SRS) |

## 주요 기록

- [최종 기능 QA](docs/FINAL_FUNCTIONAL_QA_2026-11-04.md)
- [HY-C 통합](docs/HY_C_ON_DEVICE_INTEGRATION.md), [실기기 QA](docs/HY_C_DEVICE_QA_2026-11-04.md)
- [번역 모델 실측](docs/ON_DEVICE_MODEL_RESULTS_2026-11-02.md), [8조건 실험](docs/ON_DEVICE_TRANSLATION_OPTIMIZATION_8WAY.md)
- [기존 번역 오류 조사(D13)](docs/D13_TRANSLATION_STABILIZATION_2026-10-29.md)
- [Android 실기기 QA 결과 모음](<QA 결과/README.md>) (로컬 보관)

문서는 작성 시점의 상태를 기록한 것이며, 오래된 문서의 `NOT TESTED`나 ML Kit 설명은 당시 기준이다.
