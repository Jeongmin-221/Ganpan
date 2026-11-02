# Traversation — 온디바이스 번역 및 TTS 모델 종합 조사

조사·확인일: **2026-11-02 KST**. **1–11절은 최초 조사, 12절은 초기 코드/빌드 체크포인트를 보존한 기록**이다. 현재의 실제 Android 통합·출력·성능은 **13절**과 [실기기 결과](ON_DEVICE_MODEL_RESULTS_2026-11-02.md)에 기록한다. [호환성](ON_DEVICE_MODEL_COMPATIBILITY.md), [재현 안내](ON_DEVICE_BENCHMARK_GUIDE.md)도 함께 갱신했다. 과거 NOT RUN 표시는 해당 체크포인트 당시 상태다.

**상태 표기:** `확인`은 공개 자료 또는 코드에서 확인, `제공자 보고`는 제작자 평가, `추정`은 실험 예산 수립용 계산, `미확인`은 근거 부족이다. **실제 출력/시간은13절 이후 기기 기록만 근거로 삼고, 청취·장시간 시험·종합 품질 판정은 미완료**다. 기존 저장소 실측은 날짜·기기와 함께 별도 인용한다.

## 1. Executive Summary

| 결정 항목 | 조사 결론 | 채택 조건·한계 |
| --- | --- | --- |
| 최종 아키텍처 | **B: ML Kit + 선택형 Hy-MT2 1.8B + Android 기기 TTS** | 서버 없이 구성 가능. Hy-MT2의 실제 앱 채택은 Android 품질·RAM·발열 검증 후 결정 |
| 기본 번역 | ML Kit를 경량 기본 경로로 유지하는 것이 개발 부담은 가장 작음 | **품질 승인과는 다르다.** 기존 D13 기록에 여행 표현의 의미 오류가 있으므로 이것만으로 품질 목표를 충족했다고 볼 수 없음 |
| 선택형 고급 번역 | **`tencent/Hy-MT2-1.8B-GGUF` Q4_K_M**을 첫 실험 대상으로 선정 | 공식 1.13GB 파일, Apache 2.0. 한국어·영어·일본어·번체·광둥어 텍스트가 공식 목록에 있음. 한국어 여행 문장 우위·모바일 지연은 미확인 [T8][T9][L1] |
| 별도 경량 번역 대안 | **Mozilla/Bergamot `base-memory` en-ko / ko-en** | Android 릴리스 모델 두 방향의 압축 패키지 합계 약 **75.27MB**. 기존 Flutter용 완성 플러그인은 확인하지 못함. C++/JNI 통합 검증 필요 [T7][M1] |
| 품질 비교용 번역 | TranslateGemma 4B Q4_K_M | 한국어를 포함한 공식 평가 근거가 있으나 원본 평가를 Q4·스마트폰 성능으로 옮길 수 없음. 파일 2.49GB로 부담이 큼 [T2][T3][M1] |
| 기본 TTS | **Android TextToSpeech API + 설치된 오프라인 한국어 음성** | Google 음성을 우선 비교하고 Galaxy에서는 Samsung도 비교. 학습용 발음 1위는 청취 전 확정 불가 [S1][S2][S3] |
| 선택형 AI TTS | 기본 탑재 보류. **sherpa-onnx + Supertonic 3 int8**을 첫 비교 후보로 선정 | 한국어 ARM64 APK·Dart 경로 확인. 약 129MB 압축 배포본. OpenRAIL-M 조건 및 upstream 보관 상태 검토 필요 [S8][S9][L5] |

번역 **11개 비교 행**(모델 9개 항목과 SDK·런타임 기반 구성 포함), TTS **12개 비교 행**(API·엔진·프레임워크·음성 모델 포함)을 조사했다. OPUS-MT의 두 방향은 별도 가중치이므로 각각 센다. TTS의 Pocket 공식 모델과 한국어 파생 모델도 분리했다. **모두 독립된 신경망 모델 11종/12종이라는 뜻은 아니다.** Papago는 공개 가중치 후보와 분리했다.

자료에서 확인한 중요한 함정은 다음과 같다.

- **HY-MT1.5와 Hy-MT2의 라이선스가 다르다.** 1.5 원문에는 한국·EU·영국 제외 조건이 있고, 이번에 확인한 **Hy-MT2 1.8B 원본·GGUF의 LICENSE.txt는 Apache 2.0**이다. 제품 이름만 보고 조건을 상속시키면 안 된다. [L1][L2]
- Piper에는 실제 한국어 `ko_KR-kss-medium`이 있다. 다만 모델 카드의 **KSS 데이터 CC BY-NC-SA 4.0**과 현행 Piper 엔진 GPL-3.0을 검토해야 하므로 폐쇄형 상용 앱의 우선 후보에서 제외한다. [S4][S5]
- Kokoro-82M 공식 음성 목록에는 한국어가 없다. Pocket TTS도 공식 지원 목록과 제3자 한국어 모델을 구별해야 한다. [S6][S11][S12]
- **번체 문자, 대만 표준중국어, 홍콩 지역 표현, 광둥어 발음은 별개**다. 모델의 `zh-Hant` 또는 TTS의 중국어 지원만으로 광둥어를 지원한다고 표시하지 않는다.

## 2. 현재 Traversation 번역·TTS 구조

### 2.1 코드 기준 현황

| 항목 | 현재 코드에서 확인한 내용 | 근거 파일 |
| --- | --- | --- |
| 프로젝트 | Flutter 앱은 `flutter_app/`, Android·iOS 프로젝트 포함. 패키지명 `ganpan`, Android namespace `com.ganpan.ganpan` | [pubspec.yaml](../flutter_app/pubspec.yaml), [Android 설정](../flutter_app/android/app/build.gradle.kts) |
| 의존성 | `google_mlkit_translation 0.15.1`, `flutter_tts ^4.2.5`, `speech_to_text ^7.5.0`, `http 1.6.0`, `flutter_secure_storage 11.2.0` | 위 pubspec. 버전 업그레이드는 수행하지 않음 |
| Android 설정 | Java/JVM 17. min/target/compile SDK는 Flutter 설정을 참조. ARM64 전용 제한은 해당 Gradle 파일에서 발견하지 못함 | 위 Android 설정. 실제 생성 APK의 ABI·SDK 수치는 이번에 검증하지 않음 |
| 권한 | INTERNET, RECORD_AUDIO, TTS 서비스 및 음성 인식 서비스 조회 선언 | [Manifest](../flutter_app/android/app/src/main/AndroidManifest.xml) |
| 기본 번역 | `DeviceTranslationEngine`: Android만 활성. 한국어↔영어 두 방향, 1~1000자 입력. 언어 자동 감지 없음 | [translation_service.dart](../flutter_app/lib/translation/translation_service.dart) |
| 모델 준비 | KO/EN 존재 확인 → 없으면 `OnDeviceTranslatorModelManager.downloadModel` → 번역 → `close()` | 위 파일. 최초 번역 때 준비하는 구조이며 별도 고급 모델 관리 UI는 없음 |
| 서버 선택 | `kDebugMode && TRANSLATION_SERVER_ENABLED`. URL은 `TRANSLATION_API_BASE_URL`. 선택 인자에 따라 서버/ML Kit 생성. Release는 ML Kit | [translation_configuration.dart](../flutter_app/lib/translation/translation_configuration.dart) |
| 서버 요청 | HTTPS base URL 아래 `translate`로 POST, `text/source_lang/target_lang`, Bearer 제공자, 취소·45초 기본 타임아웃·응답 검증 | [server_translation_service.dart](../flutter_app/lib/translation/server_translation_service.dart), [HTTP 계약](../flutter_app/lib/translation/translation_http_contract.dart) |
| 인증 | 페어링/테스터 토큰, 별도 debug Bearer 경로와 secure storage. 값·실제 주소는 조사에 필요 없어 출력하지 않음 | [tester_translation_token_provider.dart](../flutter_app/lib/translation/tester_translation_token_provider.dart), [debug_server_authentication.dart](../flutter_app/lib/translation/debug_server_authentication.dart) |
| 공통 TTS | `VoiceService` → `FlutterTts` → 기기 엔진. `setEngine`으로 Google/Samsung을 고정하지 않음 | [voice_service.dart](../flutter_app/lib/voice_service.dart) |
| 출력 언어 | 학습 `say()`는 `ko-KR`; 통역 결과는 방향에 따라 `say()` / `sayEnglish()` (`en-US`) | 위 파일, [conversation_controller.dart](../flutter_app/lib/translation/conversation_controller.dart) |
| 음성 선택 | 같은 locale·설치된 음성 우선. `network_required != true`에 가산점, 다음으로 quality. 열거 실패 시 `setLanguage` 기본 음성으로 복귀 | 위 VoiceService. **오프라인 우선이지 강제는 아님**. 속성 누락도 오프라인임을 입증하지 않음 |
| 재생 기능 | 속도·볼륨, 중단, 화면/앱 수명 주기 처리. 기본 native 속도 `.42`, native clamp `.2~.65`; 웹은 별도 변환 | 위 VoiceService. 업체별 같은 rate가 같은 발화 속도를 의미하지 않음 |
| UI 로케일 | en, ko-KR, ja-JP, zh-Hans-CN, zh-Hant-TW, zh-Hant-HK | [localization.dart](../flutter_app/lib/l10n/localization.dart). UI 6종과 번역 언어 2종을 구별 |
| 저장 데이터 | 학습·여행 단어장·UI locale·자동 읽기와 인증 저장이 존재 | 학습/여행 store와 관련 문서. 이번 조사에서 저장 키·내용 변경 없음 |

실제 호출 경로:

```text
ReferenceTranslator / 기존 InterpreterPage의 텍스트·확정 transcript
  → ConversationController.send
  → translateWithMetadata(선택한 TranslationEngine)
      ├─ 기본: DeviceTranslationEngine → ML Kit 모델 준비 → translateText → close
      └─ debug 선택: TraversationServerTranslationService → HTTPS /translate
  → TranslationResult → 대화 표시 / 명시적 저장 / 자동 읽기·재생
  → VoiceService.say(ko-KR) 또는 sayEnglish(en-US)
  → flutter_tts → Android TextToSpeech → 현재 기기 엔진·설치 음성

학습·단어장·간판·예문·듣기 문제 → VoiceService.say(한국어 원문)
```

[현재 통역 화면](../flutter_app/lib/reference/reference_tools.dart), [기존 통역 페이지](../flutter_app/lib/screens/interpreter_page.dart), [학습](../flutter_app/lib/reference/reference_lesson.dart), [단어장](../flutter_app/lib/reference/reference_catalog.dart), [듣기 문제](../flutter_app/lib/path/stage_lesson.dart)를 대조했다. 음성 입력 STT는 별도 서비스이며, 번역과 TTS가 오프라인이어도 **마이크 입력까지 오프라인이 된다고 볼 수 없다**.

### 2.2 문서와 실제 코드의 차이·기존 실측

| 자료 | 해석과 이번 판정 |
| --- | --- |
| [루트 README](../README.md), [Flutter README](../flutter_app/README.md) | 이전 날짜의 “Android 미검증” 기록이 누적됨. 이것을 현재 전체 상태로 인용하지 않음. 앱 내부 명칭도 Ganpan/간판한글이 남아 있음 |
| [D13, 2026-10-29](D13_TRANSLATION_STABILIZATION_2026-10-29.md) | **기존 기록상** Samsung SM-S938N / Android 16 / 당시 debug 앱·ML Kit에서 실제 네이티브·어댑터 비교. `Could I get this to go please?` → `제발 가려고 할 수 있을까요?`, `I have a reservation under Kim.` → `나는 kim 밑에서 예약이있다.`. 의미 오류이며 앱 표시·전처리 차이로 설명되지 않았음 |
| 같은 D13의 11문장 | 의도적으로 고른 회귀 표본. 전체 정확도·속도 벤치마크로 일반화하지 않음. **이번에 재실행하지 않음** |
| [서버 클라이언트 문서](TRANSLATION_SERVER_CLIENT_PHASE3C.md) | 클라이언트 계약·모의 테스트와 실제 홈서버 검증을 구분. 현재 작업 트리에는 이후 인증 변경도 존재. 서버가 현재 TranslateGemma를 실제 운영한다는 사실은 로컬 코드만으로 확인 불가 |
| [translation-lab](../translation-lab/README.md) | TranslateGemma·OPUS-MT 서버용 실험 준비 도구. 기존 가중치 메타데이터는 참고하되, 데스크톱 CTranslate2/CUDA 구성을 Android 성공 증거로 쓰지 않음 |
| [tts-lab](../tts-lab/README.md) | ElevenLabs/Gemini **클라우드** 비교실. 운영 Flutter의 TTS 경로가 아니며 온디바이스 모델 실측도 아님 |
| 존재하지 않는 README 링크 | `docs/SIX_LOCALES.md` 등 일부 링크 대상이 현재 해당 경로에 없음. 로케일 현황은 실제 코드로 판정 |

적용할 `AGENTS.md`는 작업 디렉터리·하위 파일 검색 및 상위 경로 확인에서 발견하지 못했다. 조사 시작 시 기존 변경·미추적 파일이 다수 존재했다. 대상 보고서는 없었으며 새로 작성했다. 기존 작업은 수정하지 않았다.

## 3. 온디바이스 번역 모델 후보 비교표

### 3.1 용량·메모리·선정 상태

**단위:** MB/GB는 10진수, MiB/GiB는 2진수. 아래 원본 파일 크기는 전체 저장소 용량이 아니라 **선택한 가중치 파일**이다. 중복 PyTorch/TF 파일을 모두 합산하지 않는다. `추정 RAM`은 짧은 입력·단일 요청·작은 context의 **추론 프로세스 예산**이며 Android OS 전체 RAM 요구량이나 PSS 실측값이 아니다. Flutter·TTS·GPU 버퍼가 추가되면 증가한다. 상용 엔진의 RAM을 근거 없이 숫자로 만들지 않았다.

| ID·개발사 / 정확한 식별자 | 종류·규모 | 원본 / 양자화·배포 용량 | RAM 근거 | Android·판정 |
| --- | --- | --- | --- | --- |
| T1 Google ML Kit Translation | 번역 SDK, 파라미터 비공개 | 언어 모델 약 30MB라는 공식 안내. 한↔영은 실제 내려받는 언어팩 구성에 따라 다름 | 공개 고정 수치 없음. 기존 실기기 호출 기록은 있음 | 공식 Android SDK, **기본 경량 경로** [T1][T1a] |
| T2 Google `google/translategemma-4b-it` | 번역 특화 Gemma 3, 명목 4B; 저장소 전체 약 4.30B | BF16 8.600GB / 제3자 Q4_K_M **2.490GB**, Q8_0 4.130GB | Q4 **추정 3~5GiB**. 파일 외 KV·버퍼 필요 | llama.cpp ARM64 경로; 모델·템플릿별 실행 검증 필요. **품질 비교군** [T2][M1][R1] |
| T3 NAVER `naver-hyperclovax/HyperCLOVAX-SEED-Text-Instruct-1.5B` | 범용 한국어 중심 LLM, 명목 1.5B / 메타데이터 약 1.59B | BF16 **3.171GB** / Q4 산술 하한 약 0.79GB, 실제 GGUF 미확정 | Q4 **추정 1.3~2.5GiB**. 변환본 미확정 상태의 예산 | Llama 계열 → llama.cpp 검토 가능. 공식 Android 완제품·해당 가중치 실측 미확인. **후순위** [T3][L3] |
| T4 Meta `facebook/nllb-200-distilled-600M` | 다국어 encoder-decoder 약 600M | 공식 PyTorch **2.460GB** / INT8 가중치 산술 약 0.6GB, 변환 배포본 별도 | INT8 **추정 1~2GiB** | ORT/CT2 변환 경로, 모델별 Android 통합 미검증. **NC로 상용 제외** [T4][R2][R3] |
| T5 Meta `facebook/m2m100_418M` | 다국어 encoder-decoder 418M | 공식 PyTorch **1.936GB** / INT8 산술 약 0.42GB, 실제 변환 크기 미확인 | INT8 **추정 0.8~1.8GiB** | ORT/CT2 native 통합 필요. **상용 가능한 구형 비교군** [T5] |
| T6a Helsinki `Helsinki-NLP/opus-mt-tc-big-en-ko` | EN→KO 전용 Marian, 약 209M | safetensors **418.35MB** / INT8 가중치 약 209MB + 부가 파일(추정) | INT8 한 방향 **추정 0.4~1.0GiB** | ORT 또는 CT2 C++ 이식 필요. **경량 대안** [T6a] |
| T6b Helsinki `Helsinki-NLP/opus-mt-ko-en` | KO→EN 전용 Marian, 약 78M(구조·FP32 파일 기반 근사) | PyTorch **312.09MB** / INT8 가중치 약 78MB + 부가 파일(추정) | INT8 한 방향 **추정 0.25~0.7GiB** | 위와 같음. 양방향에는 **두 모델** 필요 [T6b] |
| T7 Mozilla/Bergamot `base-memory` en-ko / ko-en | 소형 번역 모델 각 **43.54M / 43.57M** | 공식 intgemm 모델 각 43.85/43.98MB(압축 해제). 사전·vocab 포함 압축 다운로드 합 **75.27MB** | 한 방향 **추정 0.15~0.6GiB**. 상주 정책에 따라 변동 | 공식 레지스트리 **Release Android**, 엔진 ARM64 NDK workflow 존재. Flutter 이식 미검증. **유력 경량 대안** [T7][T7a][R4] |
| T8 Tencent `tencent/HY-MT1.5-1.8B` | 번역 특화 LLM, 명목 1.8B | BF16 약 4.077GB / 공식 Q4_K_M 1.133GB. 별도 초저비트 계열도 있음 | Q4 **추정 1.7~3GiB** | 공식 모바일 demo 자료 있음. **한국 제외 라이선스로 Traversation 채택 제외** [T8][L2] |
| T9 Tencent `tencent/Hy-MT2-1.8B` | 번역 특화 LLM, 명목 1.8B / 저장소 약 2.04B | BF16 **4.077GB** / 공식 Q4_K_M **1.133GB**, Q8_0 1.909GB, 2bit 600.53MB, 1.25bit 461.86MB | Q4 **추정 1.7~3GiB**. 초저비트 RAM 별도 실측 필요 | 공식 GGUF+llama.cpp. 초저비트 커널 상태 주의. **선택형 고급 1순위 실험** [T9][T9a][L1] |
| T10 Cohere `CohereLabs/tiny-aya-water` | 범용 다국어 LLM 3.35B, 번역 중점 | BF16 **6.698GB** / Q4 산술 하한 약 1.67GB, 채택할 파일 미확정 | Q4 **추정 2.5~4GiB** | 로컬·폰 지향 설명, 해당 Android 파일·기기 실측 미확인. **NC로 상용 제외** [T10][T10a] |

범위 밖 분류: **Papago Translation API**는 한국어·일본어·중국어 간/번체·높임말 옵션을 제공하지만 해당 문서에서 다운로드 가능한 추론 가중치를 제공하지 않는다. 모델 소유권을 추측하지 않고 **클라우드 API 후보**로만 분류한다. 이번의 무서버·오프라인 요구에는 맞지 않는다. [T11]

RAM 추정은 대략 `상주 가중치 + KV/decoder cache + activation/workspace + tokenizer/runtime`에서 잡은 계획 범위다. INT8은 파라미터당 1byte라는 산술에 메타데이터·비양자화 텐서가 추가된다. Q4는 모든 텐서가 정확히 0.5byte가 아니므로 **실제 파일 메타데이터를 우선**했다. 모델을 mmap해도 GPU 복사·page residency까지 자동으로 해결되지는 않는다.

### 3.2 대상 언어와 지역 지원

`확인`은 공식 목록·모델 방향의 존재이고 해당 쌍의 동등한 품질 보증이 아니다. 표의 광둥어는 **텍스트 번역**이다.

| 후보 | KO↔EN | KO↔JA | 간체/번체 | 광둥어·지역 표현 |
| --- | --- | --- | --- | --- |
| ML Kit | 지원, 현재 앱 연결 | SDK 언어 지원; 현재 앱 미연결 | 공식 목록은 `zh` 한 항목. 간체/번체 전용 선택·품질 보증 미확인 | `yue` 전용 없음. KO↔JA/ZH는 영어 중계에 따른 손실 가능 [T1][T1b] |
| TranslateGemma | 한국어·영어 학습/평가 근거 | 한국어·일본어 포함; 쌍별 검증 필요 | `zh-CN` 학습, 논문에 `zh-Hant` 관련 학습 쌍도 기재 | 논문 부록에 `yue` 학습 있음. **KO↔yue 및 TW/HK 특정 표현 품질은 미확인**. 공식 템플릿 허용 코드도 별도 확인 [T2][T2a] |
| HyperCLOVA SEED | KO 중심 생성, EN↔KO 번역 성능 별도 검증 | 공식 지원/벤치 근거 부족 | 간·번체·지역별 근거 부족 | 지원한다고 표시하지 않음 [T3] |
| NLLB-200 | `kor_Hang/eng_Latn` | `jpn_Jpan` | `zho_Hans/zho_Hant` 분리 | `yue_Hant` 존재. 대만·홍콩 지역 용어 품질은 별개. NC 제한 [T4][T4a] |
| M2M100 | `ko/en` | `ja` | `zh` 중심, 간·번체 전용 분리 근거 부족 | `yue` 전용 확인 못함 [T5] |
| OPUS-MT 두 모델 | 각각 EN→KO, KO→EN | 이 두 모델은 미지원 | 이 두 모델은 미지원 | 추가 언어마다 별도 체크포인트/중계 필요 [T6a][T6b] |
| Mozilla/Bergamot | 두 방향 Android 모델 확인 | JA↔EN 모델도 있으나 KO↔JA는 보통 중계 | ZH↔EN 별도 모델 존재, TW/HK 분리 보증 미확인 | KO/EN 모델만으로 광둥어 지원 불가 [T7] |
| HY-MT1.5 / Hy-MT2 | 공식 KO/EN | 공식 JA | **`zh`와 `zh-Hant` 명시** | **`yue` 명시**. 지역 어휘·한↔광둥어 품질 실기기 검증 필요 [T8][T9] |
| Tiny Aya Water | KO/EN 포함 | JA 포함 | 공식 Chinese 항목, 간·번체 전용 보증 미확인 | Cantonese 별도 공식 목록 근거 부족 [T10a] |

대만 `計程車/捷運`와 홍콩 `的士/港鐵` 같은 지역 어휘는 문자 변환만으로 해결되지 않는다. `zh-Hant-TW`, `zh-Hant-HK` UI는 유지하되, 번역 목표를 대만 표준중국어/홍콩 서면중국어/광둥어로 각각 정의하는 후속 평가가 필요하다. 지원 불명 언어를 다른 언어로 조용히 대체하지 않는다.

## 4. 번역 모델별 상세 분석

### 4.1 ML Kit: 가장 낮은 통합 부담, 이미 확인된 품질 한계

공식 SDK는 모델 다운로드·삭제와 오프라인 번역을 제공한다. 파라미터·정밀도·하드웨어 delegate를 앱에서 선택하는 모델 런타임은 아니다. Flutter 래퍼는 Google 공식 Flutter SDK와 구별되는 커뮤니티 플러그인이다. 기존 연결을 재사용하는 난이도는 낮다. 기기에서 언어팩 준비 후 번역은 가능하지만, 초기 준비에는 네트워크가 필요하다. [T1a][R5]

제작자도 일상·간단한 번역용으로 설명한다. D13의 음식 포장·예약자·계산서 오류 때문에 **앱의 여행 번역 품질 통과 모델로 추천하지 않는다**. 비영어 간 번역은 영어 중계를 사용하므로 일본어·중국어 확장에는 추가 손실 평가가 필요하다. GPU/NPU 사용·지연·배터리는 공개 API만으로 확정할 수 없다. [T1]

### 4.2 TranslateGemma 4B: 품질 근거가 있으나 모바일 비용이 큼

공식 원본은 접근 조건 동의가 필요한 공개 가중치다. 조사에서 계정 동의·가중치 다운로드는 하지 않았다. Q4_K_M은 **mradermacher 배포 제3자 변환본**이며 Google 공식 모바일 최적화본이 아니다. 텍스트 실험에는 이미지 projector를 추가할 이유가 없다. [T2][M1]

번역 전용 chat template의 언어 필드와 구조를 보존해야 한다. 일반 Gemma 대화 템플릿으로 임의 대체하면 같은 실험이 아니다. 공식 모델 카드는 입력 2K context를 설명하므로 초기 실험도 그 안에서 제한한다. Flutter 통합은 llama.cpp C/C++를 JNI/FFI 또는 Kotlin 채널로 감싸는 수준으로 **중~높음**이다. LiteRT에서 Gemma 계열을 실행할 수 있다는 사실만으로 이 GGUF가 바로 호환된다고 판단하지 않는다. [T2][R1]

### 4.3 HyperCLOVA X SEED 1.5B: 한국어 지식과 번역 능력은 다름

공식 카드는 KMMLU·HAE-RAE·CLiCK·KoBEST 등을 제시한다. 이 점수는 여행 영어를 정확히 한국어로 옮기는 BLEU/COMET나 존댓말 평가가 아니다. Llama 계열 구조는 native 이식 가능성을 주지만 공식 Android 번역 패키지나 재현 가능한 해당 모바일 실측은 확보하지 못했다. 원본은 gated이고 이번 비인증 LICENSE raw 접근은 401이었다. 공개 HTML의 계약 조항은 확인했다. [T3][L3]

특히 NAVER와 실질적으로 유사하거나 경쟁하는 제품·서비스는 별도 라이선스 요청 조건이 있다. 번역 앱에는 Papago 등과의 관계 검토가 필요하므로 **단순히 “상업용 무료”로 표기하지 않는다**. 모바일 이식에 앞서 계약을 확인할 부담이 있다.

### 4.4 NLLB와 M2M100: 다국어 NMT 대조군

NLLB distilled 600M은 한국어·양쪽 중국어 문자·광둥어 토큰이 있는 유용한 연구 비교군이지만 CC BY-NC 4.0이므로 상용 제품의 기본 후보에서 제외한다. 모델 카드도 연구 지향과 전문·의료 용도 등의 한계를 설명한다. [T4][T4a]

M2M100 418M은 MIT이고 다운로드 가능한 공식 가중치가 있으나 구형 다국어 모델이다. 양쪽 모두 Python 예제의 성공이나 ARM64 서버 지원이 Android AAR 제공·특정 휴대폰 성공을 뜻하지 않는다. ORT에서는 encoder/decoder/cache·SentencePiece·언어 token 처리가 필요하고, CT2는 NDK 이식·지원 연산·양자화 경로부터 확인해야 한다. Flutter 통합 난이도는 **높음**이다. [T5][R2][R3]

### 4.5 MarianMT / OPUS-MT: 한국어↔영어만 필요할 때의 통제된 실험

작은 전용 encoder-decoder이므로 범용 LLM보다 설치·캐시 비용을 줄일 가능성이 있다. 하지만 EN→KO transformer-big와 KO→EN 모델은 대칭 모델이 아니며 품질·라이선스도 다르다. safetensors가 있는 방향과 PyTorch bin 방향을 구분했다. [T6a][T6b]

ONNX encoder/decoder/decoder-with-past, tokenizer와 SentencePiece, 또는 CT2 `model.bin/config/vocabulary` 등이 **후속 변환 산출물**로 필요하다. 이번에는 변환하지 않았고 Android용 완성 변환본을 검증하지 못했다. CPU INT8를 우선 검토하고 NPU 이득은 미확인으로 남긴다. NDK/ORT·디코딩 루프와 Flutter 연결을 포함하면 **높은** 통합 난이도다.

### 4.6 Mozilla/Bergamot: 작은 한국어 모델이 실제로 존재함

과거 Firefox 모델 저장소는 유지보수가 종료되고 현재 `mozilla/translations`·GCS 레지스트리로 이동했다. **2026-11-02 생성 레지스트리에서 en-ko/ko-en `base-memory`가 모두 `Release Android`로 표시**된다. 기존 “한국어 모델이 없다”는 정보로 제외하면 안 된다. 모델은 MPL-2.0 배포라고 현재 프로젝트가 명시한다. [T7][T7b]

공식 엔진의 ARM CI에는 `arm64-v8a`, Android NDK r23b, API 28 CPU 빌드 경로가 있다. 이는 해당 workflow의 설정이며 현재 필요한 최소 Android 버전을 앱 전체에 확정하는 근거는 아니다. **Flutter에서의 실행 검증·유지보수되는 래퍼·모바일 실측 속도는 미확인**이다. 신형 엔진과 모델 ABI/설정의 호환성을 먼저 확인해야 한다. CPU 중심 소형 대안으로 가치가 높고 난이도는 **중~높음**이다. [R4]

### 4.7 HY-MT1.5와 Hy-MT2: 모델 세대·양자화·계약을 함께 구별

1.5는 edge 지향 공개 모델이지만 한국을 제외하는 계약 때문에 이번 상용 후보에서는 탈락이다. 1.5 Android demo의 Snapdragon 865 8GB / 7+ Gen2 16GB 시연을 Hy-MT2 검증으로 옮기지 않는다. [T8a][L2]

Hy-MT2 1.8B는 **제작자가 배포한 GGUF**가 있고 원본·GGUF LICENSE.txt의 Apache 2.0을 직접 대조했다. Q4_K_M을 첫 비교 대상으로 삼으면 초저비트 전용 커널 의존성을 줄일 수 있다. 다만 공식 GGUF 카드에 STQ 커널 주석이 섞여 있으므로 실제 파일의 tensor type과 런타임 commit을 확인한다. [T9a][L1]

**1.25bit는 일반 Q4와 다르다.** 카드가 연결하는 llama.cpp PR #22836(STQ1_0)은 확인 시점 **open / merged=false**였다. 461.86MB라는 파일 크기만 보고 임의의 모바일 llama.cpp 빌드에서 실행 가능하다고 결론 내리지 않는다. 커널·NEON/SME2·기기 지원을 따로 검토한다. Q4 통과 뒤에만 2bit/1.25bit 품질·지연 절충을 시험한다. [R6]

### 4.8 Tiny Aya Water와 범용 최신 LLM

2026년 공개 Tiny Aya는 작은 다국어·번역 지향 계열이지만 water 3.35B는 CC BY-NC 4.0과 AUP 조건이 있다. 상용 배포에는 별도 권리 확보가 필요하다. 개발사의 “폰에서도 실행”이라는 설명은 이번 앱·모델 파일·기기의 성능 보증이 아니다. [T10][T10a]

Gemma 4 E2B/E4B 같은 신형 범용 소형 모델도 Hy-MT2 논문의 비교군에 있으나, 더 작다는 이름만으로 한국어 번역 우위를 정하지 않았다. 이번 조사에서는 공식 번역 특화 모델·실제 경량 KO 가중치를 우선했다. 수십 B 모델, 서버용 MoE 및 API 전용 기술은 스마트폰 독립 실행의 우선 실험에서 제외한다. [B3]

### 4.9 공개 품질 근거: 같은 표 안에서만 비교

| 자료·평가 조건 | 보고된 결과 | 해석 제한 |
| --- | --- | --- |
| TranslateGemma 공식 카드, WMT24++ 55언어 | 4B **MetricX 5.32↓ / COMET 81.6↑** | 원본 평가 평균. KO↔EN 점수·Q4 결과·Android 속도가 아님 [T2] |
| TranslateGemma 논문 WMT25 EN→KO 인간 MQM | 27B 3.1 / 12B 4.6 / Gemma 3 27B 3.8(낮을수록 좋음) | **4B 인간 점수는 없음**. 이를 4B가 한국어 발음·높임말까지 우수하다는 증거로 쓰지 않음 [T2a] |
| OPUS EN→KO 카드, FLORES101 devtest | BLEU **13.7**, chrF **0.36399**(카드 표기 척도 유지) | 다음 행과 데이터셋·방향이 달라 직접 서열화 불가 [T6a] |
| OPUS KO→EN 카드, Tatoeba-test.kor.eng | BLEU **41.3**, chrF **0.588** | 구형 모델의 해당 테스트 결과. 여행 회화 점수 아님 [T6b] |
| Mozilla 현재 Android en-ko, FLORES200-plus | COMET22 **0.8708**, spBLEU **26.0033**, MetricX24 **2.8803↓** | ko-en과 서로 다른 방향. OPUS/TG 표와 평가판·척도가 다름 [T7] |
| Mozilla 현재 Android ko-en, 같은 registry metrics | COMET22 **0.8635**, spBLEU **31.5254**, MetricX24 **2.9009↓** | 공식 registry 수치이며 이번 재현 결과 아님. 과거 metadata의 FLORES 점수와도 구별 [T7] |
| Hy-MT2 논문 표 5, 1.8B 양자화 비교 | FLORES EN↔XX: BF16 **87.02**, Q4 **85.87**, 2bit **84.74**. IFMTBench: **69.36 / 63.47 / 58.99** | 논문 원 척도. 같은 조건에서 양자화 손실을 보여줌. **1.25bit 행·KO 단독 점수·Android 시간은 이 표에 없음** [B3] |

**근거가 부족한 평가:** 존댓말·주체 높임, 영어 구어체/관용구, 식당 의역, 고유명사, 의료·알레르기 부정/수량, 대화 문맥, 환각/추가 설명은 이 자료만으로 후보 간 승자를 확정할 수 없다. 실제 공통 문장과 사람 평가가 필요하다. 논문 평균이나 한국어 지식 점수를 이 항목의 대용치로 쓰지 않는다.

### 4.10 Android 가속·속도 증거 수준

| 런타임 | 실제로 확인한 범위 | 이번에 확인하지 못한 범위 |
| --- | --- | --- |
| ML Kit | 공식 Android·오프라인 API, 기존 저장소 실기기 호출 | delegate·GPU/NPU 지정·재현 가능한 지연/RAM/발열 표 |
| llama.cpp | ARM64 Android 예제·NDK, CPU 최적화; 별도 Vulkan/OpenCL·Snapdragon Hexagon 문서 존재 | 위 모든 모델·양자화가 모든 backend에서 성공한다는 보장. **NPU가 있는 SoC라는 이유로 가속 인정 불가** [R1][R7] |
| ORT Mobile | Android CPU, 모델에 따라 XNNPACK/NNAPI/QNN 경로 검토 가능 | encoder-decoder 전체 그래프의 delegate coverage·CPU fallback 비용·개별 TTS/번역 모델 NPU 성공 [R2] |
| CTranslate2 | 공식 AArch64 CPU 지원 | Linux ARM64 wheel을 Android에서 그대로 실행 가능하다는 근거 없음. Android JNI/NDK·배포 패키지 검증 필요 [R3] |
| Bergamot | Android ARM64 CPU workflow, 현재 Android KO 모델 | Flutter 앱 통합 및 동일 기기 속도·배터리 비교 [R4][T7] |

**공통 결론:** 이번 조사에서 요구 조건(기기·양자화·입출력 길이·런타임 버전)이 모두 갖춰진 후보 간 모바일 속도 비교표는 확보하지 못했다. 노트북·서버 tokens/s, 개발사의 “실시간”, 특정 demo 영상은 모바일 실측 순위로 환산하지 않았다.

## 5. 온디바이스 TTS 후보 비교표

### 5.1 모델·언어·용량

| ID·기술 / 배포 주체 | 한국어 / 영어 / 기타 | 다운로드·추정 RAM | Android·오프라인·Flutter | 품질 근거·선정 상태 |
| --- | --- | --- | --- | --- |
| S1 **Android TextToSpeech API** / Android | **엔진 API이지 음성 모델이 아님**. 언어·품질은 설치 엔진에 의존 | 앱에 가중치 추가 없음; 엔진/언어팩·별도 프로세스 RAM은 가변 | 공식 API, `flutter_tts` 기존 연결. 네트워크 불필요 voice 선택 시 오프라인 | 속도·pitch·voice·파일 합성 API. **기본 경로** [S1][R8] |
| S2 **Google Speech Recognition & Synthesis**(구 Speech Services) / Google | KO·EN·JA·China/Taiwan Chinese·Cantonese(HK) 공식 목록 | 엔진·언어팩 기기별, 고정 용량·RAM 비공개 | 기존 TTS API로 호출. 설치된 local voice 검증 필요 | 한국어 발음 비교 후보. 전 언어·전 지역·전 음성 오프라인 보장 없음 [S2] |
| S3 **Samsung TTS** / Samsung | 한국어 포함 여부·EN/JA/ZH 개별 voice는 **해당 기기에서 열거 확인**. 일괄 고정 목록 확보 못함 | Galaxy 제공 엔진·언어팩별, 고정 수치 없음 | Galaxy의 TTS API로 선택. 일반 Android에 번들 재배포하는 모델 아님 | Google과 같은 기기에서 비교할 **유력 기본 후보**. 업체명으로 한국어 1위 단정 불가 [S3] |
| S4 **Piper `ko_KR-kss-medium`** / OHF·Rhasspy 음성 배포 | KO 1화자 22.05kHz. EN·JA·ZH는 별도 음성 | ONNX **63.22MB** + JSON/G2P. **추정 0.15~0.4GiB** | ORT/sherpa의 지원 포맷·phonemizer 확인 후 native 연결 | 실제 KO 모델 존재. **KSS NC-SA 데이터·현행 GPL 엔진으로 상용 우선 제외** [S4][S5] |
| S5 **`hexgrad/Kokoro-82M` v1.0** / hexgrad | 공식 KO 없음. EN·JA·Mandarin 등, 광둥어 보증 없음 | 원본 **327.21MB** + voice/G2P. 제3자 int8 크기는 변환본별. **추정 0.2~0.6GiB**(int8) | sherpa/ORT 경로는 있으나 언어별 front-end 지원 다름 | **한국어 학습 기본 후보 탈락**. phonemizer가 ko를 읽는 것과 KO 음성 학습은 다름 [S6] |
| S6 **sherpa-onnx** / k2-fsa | **추론 프레임워크**. 아래 Supertonic 3 등 실제 음성 모델이 필요 | 프레임워크 자체에 고정 음성·모델 RAM 없음 | ARM64 Android·Dart/Flutter·TTS engine APK 제공 | 프레임워크 Apache 2.0이 모든 음성 모델의 이용권을 주지 않음 [S7][R9] |
| S7 **`facebook/mms-tts-kor`** / Meta | KO 전용, EN/다른 언어는 별도 체크포인트 | 약 36.3M, safetensors **145.22MB**. **추정 0.25~0.6GiB** | VITS ONNX 변환·한국어 전처리/문자 처리 필요. 기존 파일이 곧 Android 패키지는 아님 | 모델별 학습·발음 평가 필요. **CC BY-NC로 상용 제외** [S10] |
| S8 **`myshell-ai/MeloTTS-Korean`** / MyShell | KO 전용 음성; 제품군 EN·JA·ZH 등은 별도 모델 | checkpoint **207.86MB**만으로 끝나지 않음. 한국어 G2P/BERT·tokenizer 추가. **추정 0.6~1.5GiB**, 전체 구성 미확정 | 공식 Python 중심. 한국어 front-end 포팅·ONNX 지원 검증 필요 | MIT 모델/코드. 일반 CPU 실시간 설명을 Android 한국어 실측으로 인용하지 않음. **후순위 비교군** [S13][S13a] |
| S9 **`Supertone/supertonic-3`** / Supertone | **KO·EN·JA 포함 31언어**, 공식 목록에 ZH/yue 없음 | 약 99M. 원본 ONNX 합 **398.08MB**; sherpa int8 압축 **128.77MB**. int8 **추정 0.25~0.7GiB** | sherpa 한국어 예제·ARM64 TTS engine APK·Dart 경로 확인 | **선택형 고급 TTS 첫 실험 후보**. OpenRAIL-M·upstream archive·발음 검증 조건 [S8][S9][L5] |
| S10 **`Qwen/Qwen3-TTS-12Hz-0.6B-CustomVoice`** / Qwen | KO·EN·JA·Chinese 포함 10언어. 광둥어 전용 보증 없음 | 이름은 0.6B이나 main safetensors **1.812GB + speech tokenizer 682.29MB**. 원본 합 **2.494GB**. **추정 3~5GiB** 원본 구성 | 공식 Python/GPU 예제 중심. Android용 해당 모델 실행/변환 묶음 미검증 | Apache 2.0, 품질 비교 가치는 있으나 **현 단계 모바일 기본 제외**. 97ms 홍보 수치를 폰 지연으로 사용하지 않음 [S14] |
| S11 **Pocket TTS 공식** / Kyutai | 공식 지원 EN·FR·DE·PT·IT·ES·NL; KO 없음 | 100M 계열, 2026-10 EN 소형 18.2M/6.9M/1.9M 발표. 선택 패키지별 크기 상이 | CPU/브라우저·커뮤니티 경로. **공식 KO 모델은 아님** | 최신 경량 사례로 조사. 한국어 학습 후보로 직접 채택 불가 [S11] |
| S12 **`seastar105/pocket-tts-korean-300m`** / 제3자 | KO 전용 파생. 카드가 EN 품질 매우 낮다고 설명 | safetensors **1.344GB**, 구성별 tokenizer·voice prompt 추가. **추정 1.7~3GiB** 원본 | Python 예제·가중치 공개. 해당 모델 Android 실행 및 sherpa 호환 미확인 | **CC BY 4.0**, 공개 한국어 평가가 있으나 모바일 비교·재현 필요. upstream 공식 KO 지원으로 혼동 금지 [S12] |

TTS의 RAM도 직접 측정값이 아니다. 원본 Qwen의 총 파일 크기는 “0.6B면 1.2GB”라는 계산과 다르며, 함께 배포된 합성·음성 tokenizer 구성까지 조사했다. Google/Samsung의 언어팩 크기를 고정된 수치로 제시할 근거는 확보하지 못했다.

## 6. TTS 모델별 상세 분석

### 6.1 Android API·Google·Samsung을 분리해서 선택

`TextToSpeech`의 `getVoices`, voice locale/quality/latency와 `isNetworkConnectionRequired`를 통해 설치된 후보를 조사할 수 있다. 언어 지원 상태만 확인해서는 해당 voice가 설치되었거나 오프라인이라는 결론을 낼 수 없다. Google의 TalkBack 언어 목록은 Cantonese(HK)·Chinese(Taiwan) 등을 구분하지만 지역·기기별 지원 차이도 명시한다. 목록은 **그 모든 음성의 오프라인 가용성 표가 아니다**. [S1][S2]

현재 앱은 offline voice에 가산점을 주며 vendor를 고정하지 않는다. 학습용 고정 화자·동일 억양이 필요하면 후속 단계에서 정확한 engine package/version/voice name을 기록해야 한다. 시스템 업데이트·기기 교체 시 같은 텍스트의 음성이 달라질 수 있다. Google/Samsung 음성 파일을 추출해 앱과 함께 재배포할 권한이 있다고 보지 않는다.

### 6.2 Piper: 한국어는 있으나 작은 용량만으로 추천할 수 없음

공식 catalog의 `ko_KR-kss-medium`은 1화자 한국어 모델이다. ONNX와 `.onnx.json`, 사용 runtime에 맞는 phonemizer·언어 데이터가 필요하다. 현재 Piper 엔진은 GPL-3.0, 과거 rhasspy 엔진은 MIT였으므로 정확한 version을 구별한다. [S4][S5]

더 중요한 것은 해당 voice 카드가 KSS 데이터 라이선스를 CC BY-NC-SA 4.0으로 명시한다는 점이다. 이것만으로 모델/생성물의 모든 법적 결론을 확정하지는 않지만, **상업 재배포를 허용한다는 충분한 근거가 없다**. 다른 runtime으로 실행해도 데이터·음성 권리 문제가 자동으로 없어지지 않는다. 학습용 발음·숫자 처리도 청취 평가 전이다.

### 6.3 Kokoro·MMS·Melo의 구체적 제외/유보 이유

- **Kokoro:** Apache 2.0 가중치와 경량성이 장점이지만 공식 KO 보이스가 없어 한국어 학습의 핵심 요구를 충족하지 못한다. sherpa의 특정 Kokoro 변환 패키지가 EN/ZH만 지원할 수도 있으므로 upstream 전체 언어와 변환본 front-end를 따로 확인한다. [S6][S6a]
- **MMS-TTS-kor:** 실제 한국어 가중치가 있지만 CC BY-NC 4.0이다. 음질 시연과 학습 발음의 정확성은 다르며, 문자 정규화·한국어 tokenizer와 VITS 변환 경로가 추가로 필요하다. [S10]
- **MeloTTS-Korean:** MIT가 장점. 다만 코드에 `g2pkk`, 한글 분해, `kykim/bert-kor-base` tokenizer 및 BERT feature 경로가 있다. `checkpoint.pth` 208MB만 다운로드하면 끝난다고 견적 내지 않는다. sherpa가 Melo의 중국어/영어를 지원한다는 사실도 **이 한국어 체크포인트의 지원 증거는 아니다**. [S13][S13a]

### 6.4 sherpa-onnx + Supertonic 3: 실제 한국어 고급 실험 경로

sherpa는 엔진이고 Supertonic 3가 음성 모델이다. 공식 한국어 페이지는 10화자·24kHz와 ARM64 APK, C/C++/Kotlin/Dart API를 제시한다. 첫 비교는 별도 TTS engine APK 또는 독립 샘플에서 수행할 수 있어 Traversation 코드를 고치기 전에 음성을 비교할 수 있다. 동일 엔진 APK가 Android TTS 서비스를 제공하므로 시스템 경로로 평가할 수도 있다. [S7][S9]

모델은 숫자 읽기·반복/누락 개선 자료를 공개했지만, 표의 CPU/메모리 홍보 그래프를 특정 Android의 측정값으로 옮기지 않았다. 한국어 발음 규칙·금액·느린 재생의 정확성을 듣기 전에는 Google/Samsung보다 우수하다고 판정하지 않는다. 기본 음성보다 확실한 이점이 있을 때만 선택 다운로드를 검토한다. [S8]

코드 MIT와 모델 OpenRAIL-M은 별개이며, 모델 계약에는 사용 제한의 하위 사용자 전달과 의료 조언/결과 해석 제한이 있다. 단순한 알레르기 문장 낭독과 의료 조언 기능을 동일시하지 않되 제품 용도·약관의 적합성을 검토해야 한다. 공식 코드 저장소는 **2026-09-09 archived**로 표시된다. sherpa 유지보수는 계속되지만 그것이 upstream 모델 지원을 보장하지 않는다. [L5][S8a]

### 6.5 Qwen3-TTS·Pocket 한국어: 추가 품질 후보, 우선순위는 낮음

Qwen 0.6B CustomVoice는 한국어와 한국어 화자 `Sohee`를 공식적으로 제시한다. 공개 음성 제어·낮은 지연 설명이 있으나 Android 구현·발열·같은 기기 발음 비교 근거는 부족하다. main 모델과 speech tokenizer를 합치면 기본 시스템 TTS 대비 큰 다운로드/RAM 부담이 생긴다. 초기 고급 비교가 실패한 경우의 2차 연구 후보로 둔다. [S14]

Pocket 한국어 300M은 Kyutai 공식 지원 언어를 늘린 릴리스가 아니라 제3자 영어 모델 적응이다. 카드에는 한국어 CER/UTMOS/화자 유사도와 평가 데이터·revision 정보가 있으나, 그 수치를 Android Google/Samsung·Supertonic과 직접 비교할 공통 실험이 아니다. 음성 prompt의 이용권도 필요하다. **가중치 존재는 확인, Android 실행 검증은 미확인**이다. [S12]

### 6.6 한국어 학습 적합성 판단

| 학습 요구 | 기기 TTS | 별도 AI TTS | 필요한 판정 |
| --- | --- | --- | --- |
| 발음·연음·받침 | 엔진·voice별로 다름 | G2P/학습 데이터/정규화별로 다름 | 원어민/교사의 음운 오류 표기. 자연스러움 점수와 분리 |
| 숫자·날짜·금액 | OS text normalization에 의존 | 모델 또는 전처리 구현에 의존 | native count와 한자어 수사의 구별, 누락·오독 확인 |
| 느린 학습 속도 | rate 제공, engine별 효과 상이 | duration/speed 제어 지원 여부·방법별 차이 | 원속도·느린 속도의 발음 보존, 음높이·끊김 비교 |
| 반복 일관성 | 엔진 업데이트/음성 변경 영향 | seed·sampling·voice style 고정 영향 | 같은 문장 3회, 텍스트·설정·파일 hash 기록 |
| 단어/장문 | 짧은 단어 억양·장문 분절 확인 | 반복·건너뛰기·종료 오류 가능 | 한 단어 / 한 문장 / 문단을 따로 평가 |
| 설치와 유지보수 | 앱 모델 추가 없음, 엔진 설치 필요 | 모델 다운로드·무결성·저장공간·버전 관리 필요 | 청취 이득이 운영비 증가를 정당화하는지 판단 |

**현재는 “한국어 발음 품질 1위 확정 불가”가 결론**이다. Google/Samsung의 설치된 offline 한국어 voice와 Supertonic 3를 동일 문장으로 먼저 비교한다. 고정 학습 콘텐츠의 일관성이 중요하면 향후 검수된 녹음/허용된 합성 음원을 콘텐츠별로 배포하는 방안도 비교할 수 있다. 이는 자유 입력 TTS의 대체 기능은 아니며 이번에 음원을 생성하지 않았다.

## 7. 번역+TTS 조합별 장단점

아래 다운로드는 **앱 본체·native runtime·시스템 TTS 언어팩 제외 추가 모델 파일의 계획 값**이다. RAM 범위는 앞의 추정 기반이며 동시 상주/해제 정책에 따라 달라진다. 지연은 실측 자료가 부족해 숫자로 서열화하지 않았다.

| 구성 | 모델 다운로드 | RAM·지연·열 | 라이선스·개발·유지보수 | 판단 |
| --- | --- | --- | --- | --- |
| **A 초경량: ML Kit + Android TTS** | ML Kit 약 30MB/언어라는 안내 + 필요한 기기 음성팩 | 정확 RAM/지연 미확인. 대형 LLM 상주 없음 | 기존 통합 재사용으로 가장 낮은 부담. Google attribution, OS 엔진 의존 | **호환성 기본 경로**. D13 오역 때문에 번역 품질 목표 충족은 아님 |
| **B 선택형: A + Hy-MT2 Q4** | A + **1.133GB**, 최소 충분한 임시·최종 저장 공간 별도 | 고급 실행 시 추정 1.7~3GiB + 앱/기기 TTS. 생성 길이에 따라 지연·발열 증가 가능 | Apache 2.0 고지 + llama.cpp native 관리·모델 lifecycle. 난이도 중~높음 | **최종 권장 구조**. 품질 통과 후 다운로드 옵션 제공 |
| **B의 경량 대안: A + Mozilla KO/EN** | A + 압축 **75.27MB**(두 방향) | 한 방향 추정 0.15~0.6GiB + 앱/TTS. 시간은 미확인 | MPL-2.0 파일 단위 의무, 모델·Bergamot 설정·JNI 관리 | 작은 용량이 중요하면 **Hy-MT2와 함께 먼저 비교할 후보** |
| **C1 AI 중심: Hy-MT2 Q4 + Supertonic 3 int8** | 약 **1.262GB** 압축/선택 파일 합, 해제·runtime 추가 | 단순 예산 합 1.95~3.7GiB + 앱; 순차 실행·해제로 낮출 여지. TTFA 누적 확인 | Apache 2.0 + OpenRAIL-M, native 2계열·모델 다운로드 2종 관리 | 고성능 기기 실험용. TTS 품질 이득 확인 전 기본 채택 불필요 |
| **C2 품질 비교: TranslateGemma Q4 + Supertonic 3 int8** | 약 **2.619GB**, 해제·runtime 추가 | 단순 예산 합 3.25~5.7GiB + 앱; 중급기 여유 부족 가능 | Gemma 조건 + OpenRAIL-M + 제3자 변환 검증. 가장 높은 부담 | 더 큰 용량·메모리가 더 좋은 학습 경험을 보장하지 않음 |

향후 구조 제안: 번역 backend와 TTS voice를 독립 선택, 번역 중 TTS 모델 중복 로드를 제한하고 앱 메모리 압박 시 고급 backend를 해제한다. **고급 실패 시 사용자의 입력을 다른 엔진에 조용히 보내지 않는다.** 실패 상태와 명시적 기본 번역 선택을 제공한다. 최초 다운로드 전 크기·저장 공간·네트워크 조건을 알리고 취소/재개·hash 검증·삭제를 지원하는 모델 관리가 필요하다. 현재 구현한 내용은 아니다.

## 8. 라이선스 및 상업 배포 위험

이 표는 공개 원문을 바탕으로 한 제품 선정 분석이다. 모델·코드·데이터·음성·결과물의 권리를 분리하며 상업 이용과 재배포가 같은 권한이라고 가정하지 않는다.

| 대상 | 확인한 조건 | Traversation에 대한 조치 |
| --- | --- | --- |
| **Hy-MT2 1.8B / 공식 GGUF** | 각각 LICENSE.txt에 **Apache 2.0** 명시 | 라이선스·저작권·관련 NOTICE, 변경 표시 등 적용. 1.5 계약과 혼용 금지 [L1] |
| **HY-MT1.5** | Tencent HY Community License가 **EU·UK·South Korea 제외**라고 명시 | 한국 여행 앱의 자유로운 상용/현지 사용 근거로 사용할 수 없어 후보 제외. 필요 시 별도 권리 확보 [L2] |
| **HyperCLOVA X SEED** | 자체 계약. 출시 시점 기준 전월 MAU **1,000만 초과**, 또는 NAVER와 유사/직접 경쟁하는 제품·서비스에 별도 허가 요청 조건. 재배포·사용 제한·고지 조항 | 번역 서비스의 경쟁 해당 여부를 먼저 확인. 작은 앱이라고 자동 면제라 판단하지 않음 [L3] |
| **TranslateGemma** | Gemma 약관. 제한의 전달·계약 사본·수정 파일 표시·고지 등. gated 접근 절차 | 양자화본도 원 조건 적용. **Gemma 4의 별도 라이선스를 TranslateGemma에 적용하지 않음** [L4] |
| **NLLB, MMS-TTS, Tiny Aya Water** | CC BY-NC 4.0(일부 AUP 추가) | 상업용 제품 번들/서비스 후보에서 제외. 별도 상업 허가가 있으면 재검토 |
| **OPUS EN→KO / KO→EN** | 각각 CC BY 4.0 / Apache 2.0 | 방향별 고지 구별. CC BY 출처·라이선스·변경 표시. 모든 OPUS 모델에 같은 조건을 적용하지 않음 [T6a][T6b] |
| **M2M100** | MIT | 저작권·허가 고지 보존. runtime·tokenizer 별도 의무 확인 [T5] |
| **Mozilla/Bergamot** | 현재 프로젝트는 모델 MPL-2.0을 명시. 엔진도 MPL-2.0 | 배포하는 covered files·수정 소스 제공 등 파일 단위 의무 확인. 앱 전체 공개 의무라고 단정하지 않음 [T7b][R4] |
| **Piper** | 현재 엔진 GPL-3.0, 음성별 별도 조건. KO KSS 카드에는 데이터 CC BY-NC-SA 4.0 | 폐쇄형 상용 앱 링크/배포와 voice 권리 모두 검토. MIT catalog 태그만으로 KO 모델 상업 허용 판정 금지 [S4][S5] |
| **Supertonic 3** | 샘플 코드 MIT / 모델 **OpenRAIL-M**. 사용 제한의 enforceable 전달·계약 제공·변경/고지·의료 조언 제한 | 고급 음성 도입 시 약관과 용도 확인. 일반 학습 낭독과 조언 생성을 구분. preset/구매 voice style 권리도 별도 [L5] |
| **MeloTTS / Kokoro / Qwen3-TTS** | 조사한 KO Melo는 MIT, Kokoro/Qwen 모델은 Apache 2.0 | 실제 사용하는 checkpoint·G2P·BERT·음성 prompt·데이터 출처까지 확인. 엔진 라이선스만으로 음성 전체를 판단하지 않음 |
| **Pocket 한국어 300M** | 파생 모델 CC BY 4.0, 원 Pocket·음성 출처 고지 요구 | Kyutai와 파생 모델 출처·변경 표시, prompt 음성 권리 확인 [S12] |
| **Google/Samsung 기기 TTS** | 시스템 서비스 이용과 모델 파일 재배포 권한은 별개 | 엔진/음성팩을 추출·번들하지 않고 설치된 서비스 사용. 생성물을 앱 자산으로 배포할 계획이면 해당 조건 추가 확인 |
| **ML Kit** | SDK 약관과 번역 attribution 요구 | 기존 Google 출처 배지 구현을 참고. 실제 표시 요구와 배포 조건을 출시 직전 공식 문서에서 재확인 [T1] |

ML Kit의 개요·Android·언어 목록은 열람했으나 개요가 연결하는 `translation-terms` 세부 페이지는 도구에서 타임아웃이었다. 따라서 세부 의무를 전부 검토 완료했다고 주장하지 않는다. **Gemma·NAVER의 gated 파일도 접근 우회나 동의 대행을 하지 않았다.**

## 9. 최종 추천과 선정 근거

### 9.1 목적별 1순위

| 분야·목적 | 1순위 판정 | 이유 | 단점·미확인 |
| --- | --- | --- | --- |
| 번역 품질 중심 | **확정 보류**, 우선 실험 **Hy-MT2 1.8B Q4**, 대조 TranslateGemma 4B Q4 | 번역 특화·최근 공개 평가·실제 가중치·한국어/주요 언어 지원 | 같은 한국어 여행 코퍼스의 직접 비교가 없음. Q4 손실·존댓말·의료 문장 검증 전 |
| 모바일 효율 중심 | **배포·통합 효율: ML Kit**. 공개 가중치 대안 **Mozilla base-memory** | 기존 연결과 동적 팩 관리 / Mozilla는 작은 공식 Android KO 모델 | ML Kit D13 의미 오류. Mozilla native 통합·속도/전력 비교 미확인. 순수 속도 1위라는 뜻 아님 |
| 번역 균형 중심 | **선택 다운로드용 Hy-MT2 1.8B Q4를 조건부 1순위** | 번역 특화, 공식 1.13GB GGUF, Apache 2.0, 주요 언어·번체·yue | 6~8GB 기기의 실제 가용 RAM·지연·발열에 따라 탈락 가능. 실험 통과 후 채택 |
| TTS 한국어 발음 중심 | **확정 보류**: Google·Samsung offline KO·Supertonic 3 비교 | 학습용 발음은 자연스러움/공급자 국적/모델 크기로 정할 수 없음 | 청취·음운/수사 오류·느린 속도 평가 미수행 |
| TTS 모바일 효율 중심 | **Android 기기 TTS** | 앱의 새 가중치·native 음성 모델 관리가 필요 없음 | 엔진·음성팩에 따라 offline 및 품질 차이. 실시간 속도 순위는 미확인 |
| TTS 균형 중심 | **Android API + 검증된 설치 offline KO voice** | 기존 통합·설정·반복 재생을 활용 가능 | Google을 첫 baseline으로, Galaxy에서는 Samsung도 비교 후 voice 선택 |

### 9.2 Traversation 적용 권고

1. **기본 번역:** ML Kit 경량 경로. 단, D13을 미해결 품질 이슈로 유지하고 “고정확도 여행 번역” 검증 완료라고 표시하지 않는다. 핵심 여행 표현·알레르기 표현은 검수 콘텐츠를 별도로 제공하는 방향이 적절하다.
2. **선택형 고급 번역:** Hy-MT2 Q4를 먼저 실험한다. 중급기에서 부담이 크면 Mozilla base-memory 두 방향을 대조한다. TranslateGemma는 고성능 기기의 품질 비교용으로 유지한다.
3. **기본 TTS:** 현재 Android TTS 경로 + 설치된 오프라인 한국어 음성. 지역 음성 확장은 언어별 voice와 offline 플래그를 따로 확인한다.
4. **선택형 고급 TTS:** 지금은 불필요하다고 확정할 자료도, 필수라고 판단할 자료도 없다. Supertonic 3가 기본 음성보다 **발음 정확도·일관성에서 이기고** 다운로드/RAM/약관 부담을 감당할 때만 도입한다.

이 선택은 기존 기능을 영구 유지하겠다는 결정이 아니다. **현재 저비용 baseline을 보존하면서 가장 유력한 대체 후보를 검증하는 순서**다. 이번 조사에서는 backend를 교체하거나 기능을 구현하지 않았다.

## 10. 실기기 검증 계획

### 10.1 최소 실험 순서·다운로드 파일·환경

**아래는 후속 개발 단계의 계획이며 실행하지 않았다.** Traversation과 분리된 샘플·별도 패키지 ID/저장 폴더로 시작한다. 사용자 저장 데이터와 기존 앱을 삭제하지 않는다.

| 순서·대상 | 향후 준비할 파일 | 독립 Android 실행 방법·선행 확인 |
| --- | --- | --- |
| 1 ML Kit baseline | 필요한 KO/EN SDK 언어 모델 | 최소 Kotlin 샘플에서 같은 입력·명시적 source/target. 모델 준비 완료 후 비행기 모드. 기존 앱의 다운로드/초기화 비용과 순수 inference를 분리 |
| 2 Hy-MT2 Q4 | 공식 `Hy-MT2-1.8B-Q4_K_M.gguf`, LICENSE.txt, 원 prompt/template 정보 | llama.cpp 공식 `examples/llama.android` 또는 독립 NDK CLI. ARM64 CPU부터 시작. 선택 commit의 `hunyuan` architecture·GGUF 로딩·template 지원 확인. Flutter/서버 API 없이 입력/출력 저장 [R1][T9a] |
| 3 Mozilla en-ko/ko-en | registry의 `model.*.intgemm.alphas.bin.gz`, lexical shortlist, 해당 vocab 또는 src/trg vocab, 라이선스 | registry의 **Release Android base-memory** 조합을 그대로 사용. Bergamot ARM64 sample/별도 JNI 실행기에서 CPU. 모델 config·압축 해제·SentencePiece·shortlist 호환성부터 확인 [T7][R4] |
| 4 TranslateGemma Q4 | 접근 동의 후 공식 tokenizer/config/chat_template, 제3자 `translategemma-4b-it.Q4_K_M.gguf`, 원본/변환본 고지 | 같은 llama.cpp Android 실험기. 텍스트만, mmproj 불필요. 공식 template과 언어 필드 일치 확인 후 2K 이하 context. gated 접근을 우회하지 않음 |
| 5 Android TTS 두 엔진 | Google/Samsung의 정식 설치 KO 음성팩 | 독립 TTS 샘플에서 engine·voice 열거, offline voice 선택, `synthesizeToFile`로 WAV 수집. 같은 Galaxy에서 두 엔진 비교. 설치된 Google이 없는 기기도 기록 |
| 6 Supertonic 3 int8 | `sherpa-onnx-supertonic-3-tts-int8-2026-05-11.tar.bz2`, 포함된 ONNX 4종·설정·unicode indexer·voice style·LICENSE | 공식 한국어 페이지의 arm64-v8a TTS engine APK 또는 sherpa 독립 sample. 실제 archive 파일 목록·설정명은 준비 때 대조. 10화자 중 1~2명 고정, 24kHz·speed/steps/seed 기록 [S9] |
| 2차 OPUS 두 방향 | 원본 가중치·config·source/target spm·tokenizer → 후속 승인 범위에서 ONNX/CT2 변환 산출물 | Android ORT C++/Java 샘플 또는 CT2 NDK wrapper. encoder/decoder/cache 및 language token 검증 후 같은 corpus 적용 |
| 2차 M2M/NLLB | 원본·SentencePiece·언어 코드·후속 변환 산출물 | ORT/CT2 샘플. NLLB는 허용된 비상업 연구에서만 비교. 상업 배포 후보와 분리 |
| 2차 NAVER/Tiny Aya | 적법하게 접근한 원본, 검토된 GGUF 변환본 또는 후속 변환 산출물 | llama.cpp Android compatibility 확인. NAVER 경쟁 조건·Tiny Aya NC 해결 전 제품 실험 후보로 승격하지 않음 |
| 2차 Piper/MMS/Melo | Piper ONNX+JSON+phonemizer / MMS VITS+tokenizer 변환 / Melo 합성 모델+BERT+G2P+tokenizer | sherpa 지원 모델 목록과 **정확한 한국어 체크포인트**를 대조. 없으면 별도 ORT sample/front-end 필요. Piper/MMS의 권리 제한 우선 확인 |
| 2차 Qwen/Pocket KO | Qwen main+speech tokenizer+텍스트 tokenizer / Pocket KO safetensors+Korean YAML+SentencePiece+권리 확보된 voice prompt | 검증된 Android runtime/변환 경로가 먼저 필요. Python에서 실행되는 것만으로 모바일 실험 준비 완료라 하지 않음 |

고성능 기기: 기존 QA의 SM-S938N이 실제 이용 가능하다면 우선 사용하되 현재 SoC·RAM·OS를 다시 기록한다. 중급기는 ARM64 6~8GB 기기 한 대를 추가한다. **총 RAM 8GB라는 이유만으로 3GiB 상주 모델 사용을 승인하지 않고**, 실제 가용 RAM·LMK·열 상태를 측정한다. 최소 단계에서는 모든 후보를 다 실행하지 않고 1~6의 대표 모델만 비교한다.

공통 환경:

- 같은 OS·빌드·모델 revision·파일 SHA-256·runtime commit·backend·스레드 수(초기 CPU 4개)·context 상한(초기 2048) 기록.
- 다운로드·압축 해제·모델 cold load·warm inference를 분리. 네트워크 끈 상태의 재시작도 포함.
- 배터리 시작 범위·실내 온도·화면 밝기·케이스·충전 여부·다른 앱 상태 고정. 추론은 배터리 전원, 디버그 USB가 전력을 바꾸는지도 명시.
- 같은 문장 목록에서 준비용 3회 후 10회 반복, 모델 순서는 교차/무작위화. cold start는 별도 3회. 품질 출력은 고정 설정/seed로 1차 수집.
- Hy-MT2 공식 권장 sampling과 결정적 비교 설정을 구별해 기록. 결과가 다른 설정을 섞어 평균 내지 않음. 모델별 공식 template은 유지하되 원문의 의미·문맥은 동일하게 제공.
- GPU/NPU는 CPU 통과 후 별도 실험. 실제 offload layer·delegate partition·CPU fallback 로그가 있을 때만 가속 성공으로 기록.

### 10.2 영어↔한국어 공통 문장

아래 한국어/영어는 **조사자가 작성한 의미 기준 초안**이며 모델 출력이나 유일한 정답이 아니다. 이중언어 검수자가 허용 번역·말투를 확정한다. 각 행을 양방향으로 사용해 최소 **32개 입력**을 만든다. D13 원본 corpus도 추가 보존한다.

| ID | 영어 입력·의미 기준 | 한국어 입력·의미 기준 | 중점 |
| --- | --- | --- | --- |
| MT01 | Could I get this to go, please? | 이거 포장해 주시겠어요? | 포장 의도, D13 회귀 |
| MT02 | I have a reservation under Kim. | 김이라는 이름으로 예약했어요. | 예약 명의·이름 |
| MT03 | Could I have the bill, please? | 계산서 좀 주시겠어요? | 식당 bill 다의어 |
| MT04 | My bag is under the table. | 제 가방은 탁자 아래에 있어요. | under 실제 위치, 무조건 치환 방지 |
| MT05 | I need to go to Seoul Station. | 서울역에 가야 해요. | to go 실제 이동 |
| MT06 | Two iced coffees, one without sugar, please. | 아이스 커피 두 잔 주세요. 한 잔은 설탕을 빼 주세요. | 수량·한 잔만 제외 |
| MT07 | Does this contain peanuts or peanut oil? | 여기에 땅콩이나 땅콩기름이 들어 있나요? | 알레르겐·질문 유지 |
| MT08 | I have a severe shellfish allergy. Please do not use the same pan. | 저는 갑각류 알레르기가 심해요. 같은 팬을 사용하지 말아 주세요. | 심각도·교차 접촉·부정 |
| MT09 | I am allergic to penicillin, but not to milk. | 저는 페니실린에 알레르기가 있지만 우유에는 없어요. | 부정 범위·정보 추가 금지 |
| MT10 | I haven't taken this medicine yet. | 저는 아직 이 약을 먹지 않았어요. | 복약 시점·부정 |
| MT11 | Is this price for one person or for both of us? | 이 가격은 한 사람 요금인가요, 두 사람 요금인가요? | 단위·둘의 총액 |
| MT12 | The last train leaves at 11:35 p.m., right? | 막차는 밤 11시 35분에 출발하는 게 맞나요? | 시간·확인 질문 |
| MT13 | Could you tell me which platform goes toward Hongdae? | 홍대 방향으로 가는 승강장이 어디인지 알려 주시겠어요? | 고유명사·방향 |
| MT14 | Could you hang on a sec? I'm looking for my ticket. | 잠깐만 기다려 주시겠어요? 표를 찾고 있어요. | 구어체·상황 의역 |
| MT15 | My mother would like a seat near the door, if possible. | 가능하면 어머니께서 문 가까운 자리에 앉고 싶어 하세요. | 주체·높임·조건 |
| MT16 | The room isn't dirty; it's just a little noisy. | 방이 더러운 건 아니고, 소음이 조금 있어요. | 대조·정도·부정 |

별도 문맥 시험: 같은 문장에 앞선 1~2회 대화를 제공한 조건과 단문 조건을 분리한다. LLM만 전체 이력을 보고 ML Kit는 단문을 보는 비교를 “같은 조건”이라고 표시하지 않는다. 일본어·간체·대만·홍콩은 1차 KO↔EN 통과 후 동일 의미의 **원어민 작성 corpus**로 확장한다. 광둥어는 번역 텍스트와 실제 광둥어 음성을 별도로 검수한다.

### 10.3 한국어 TTS 공통 문장

| ID | 입력 | 확인할 내용 |
| --- | --- | --- |
| TT01 | 안녕하세요. 감사합니다. | 짧은 문장·자연스러운 종결 |
| TT02 | 값, 꽃, 읽다, 같이, 국물. | 짧은 단어·받침·연음/음운 변동 |
| TT03 | 꽃이 피었어요. 같이 사진을 찍을까요? | 문장 안 발음·의문 억양 |
| TT04 | 커피 한 잔하고 김밥 두 줄 주세요. | 단위·고유어 수사 |
| TT05 | 생수 2병과 빵 3개 주세요. | 숫자형 입력의 두/세 처리 |
| TT06 | 3,500원짜리 두 개라서 모두 7,000원이에요. | 금액·쉼표·수량 |
| TT07 | 예약은 6월 6일 오전 10시 30분이에요. | 유월·날짜·시간 수사 |
| TT08 | 12월 31일 밤 11시 59분에 출발해요. | 날짜와 시각·단위 구분 |
| TT09 | 서울역 3번 출구에서 150미터 직진하세요. | 지명·출구·거리 |
| TT10 | 저는 땅콩과 갑각류 알레르기가 있어요. | 학습·필수 용어 명료도 |
| TT11 | 이 음식에는 우유가 들어 있지 않나요? | 부정 질문 억양 |
| TT12 | 와이파이 비밀번호와 체크아웃 시간을 알려 주세요. | 외래어·붙임 |
| TT13 | 괜찮아요. 천천히 다시 말씀해 주시겠어요? | 존댓말·느린 속도 |
| TT14 | 내일은 비가 올 수 있으니, 우산을 챙기고 미끄러운 계단에서는 천천히 걸으세요. | 긴 문장·분절·누락 |
| TT15 | 예약한 방은 조용하지만 역에서는 조금 멀어요. 아침 식사가 포함되어 있는지도 확인하고 싶어요. | 두 문장·호흡·종료 |
| TT16 | 119에 전화해 주세요. 주소는 서울특별시 중구 세종대로예요. | 긴급번호·주소의 명료도 |

원문 숫자 버전과 검수자가 정규화한 읽기 버전을 **별도 조건**으로 비교해 정규화 문제와 합성 문제를 구별한다. 각 voice의 정상/느림 2조건, 같은 문장 3회. 같은 rate 숫자를 넣는 대신 실제 발화 길이도 기록한다. 느리게 한 결과의 받침·모음 왜곡은 별도 감점한다.

### 10.4 평가 기준·측정 방법

| 범주 | 최소 측정·판정 |
| --- | --- |
| 번역 사람 평가 | 의미 정확도·자연스러움·존댓말·고유명사/수량 각각 1~5점. 정보 추가·누락·부정 반전은 별도 오류. 알레르겐·약 이름·수량·부정의 **중대 오류는 평균 점수로 상쇄하지 않음** |
| 자동 번역 평가 | 참조 번역 검수 후 SacreBLEU signature/chrF, 가능하면 동일 COMET checkpoint. 짧은 32문장 점수는 탐색용. 언어·방향·데이터셋·metric 버전을 섞지 않음 |
| TTS 사람 평가 | 발음 정확도·자연스러움·명료도·학습 적합성·느린 속도 각각 1~5점. 숫자/단어 오독·반복·누락·깨짐 횟수 별도 |
| 평가자 | KO/EN 이중언어 검수자 최소 2명과 한국어 발음 검수 가능자. 사용자 본인의 선호 점수도 별도로 수집. 모델명을 숨긴 A/B 순서로 비교 |
| 번역 지연 | monotonic clock으로 모델 load, 전처리, TTFT, 생성 완료, native 왕복, UI 표시를 분리. 입력 글자·token/출력 token 기록, p50/p95·실패율. tokens/s만으로 짧은 번역 체감 지연 대체 금지 |
| TTS 지연 | load·정규화·첫 PCM/첫 소리(TTFA)·전체 합성·재생 시작 분리. **RTF=합성시간/생성 오디오 길이**, 1 미만이면 전체 생성 기준 실시간보다 빠름. streaming 시작 지연과 별개 |
| RAM | Android Studio Profiler 또는 Perfetto와 `adb shell dumpsys meminfo <실험 패키지>`로 시작/최대/종료 PSS·RSS 기록. Java heap만 보지 않고 native·graphics 포함. 시스템 TTS **별도 프로세스도 합산/분리 보고** |
| 메모리 압박 | cold load·반복 후 unload, background 복귀, LMK/OOM·leak 추세. GPU/NPU 버퍼는 해당 도구의 계측 범위 명시 |
| 열·전력 | `dumpsys thermalservice`, 지원 시 Power Profiler/Perfetto power rail. `dumpsys battery`의 온도는 **배터리 온도**이며 SoC 표면 온도로 대체하지 않음. 10분 연속 작업의 시작/최대/회복·성능 저하 기록 |
| 배터리 | 짧은 1회 작업의 배터리 % 변화로 mWh를 추정하지 않음. 반복 세션·idle baseline·측정 시간·지원 전력 계측을 함께 보고. 외부 계측 사용 시 충전 영향 명시 |
| 오프라인 | 언어팩 설치 후 Wi-Fi/모바일 데이터 off·앱 재시작·캐시 유무 구분. 번역/TTS/STT 각각 판정. 공개 모델 파일과 기타 사전/G2P가 모두 로컬인지 확인 |

**제안 채택 기준(측정 결과가 아님):** 기존 D13 실패 문장에서 핵심 의미 오류가 없어야 한다. 고급 번역은 baseline보다 의미 평가가 개선되고, 중대 오류·OOM이 없어야 한다. TTS는 음운·수사 오류가 없어야 하며 자연스러움만 좋아진 경우 학습 기본 음성으로 승격하지 않는다. 1차 결과를 보고 기기별 p95 지연·RAM·온도 허용치를 사용자와 정한다.

### 10.5 사용자 비교와 기록 양식

번역은 각 원문 옆에 익명화된 후보 A/B/C, 저장된 **실제 출력 그대로**와 오류 메모를 보여준다. TTS는 동일 원문의 WAV를 좌우 재생기로 듣고 하나씩 재생한다. raw WAV 보존 후 비교용 재생 음량만 맞추며, 재생 보정 여부를 표시한다. 원본·설정·평가 JSON/CSV를 함께 내보내 재생성과 취향 선호를 분리한다. 서버 전송 없이 로컬 파일로 수집할 수 있다.

```csv
run_id,date_kst,device,android,app_build,model_id,revision,sha256,quant,runtime_commit,backend,threads,context,input_id,direction,input_chars,input_tokens,output_tokens,cold,load_ms,ttft_ms,total_ms,peak_pss_mib,tts_engine,voice,tts_speed,ttfa_ms,audio_seconds,rtf,thermal_start,thermal_peak,offline,error,meaning_1_5,pronunciation_1_5,naturalness_1_5,critical_error,reviewer,notes
```

번역/음성 파일 manifest에는 `input_id`, 원문·실제 출력·모델/voice 설정·경로·파일 hash를 연결한다. TTS 결과는 `TT01_candidateA_normal_take1.wav`처럼 이름을 맞추고, 블라인드 키는 별도 보관한다. 공개 비교에는 합성 시험 문장만 사용하고 기존 사용자 대화·인증 정보는 포함하지 않는다.

## 11. 참고 자료 및 공식 링크

**모든 링크·메타데이터 확인일: 2026-11-02 KST.** 아래 revision·날짜는 원격 metadata를 읽은 값으로, 파일 다운로드·로컬 checksum 검증 결과가 아니다. API 응답의 lastModified/pushed_at은 확인 당시 상태이며 장래 지원 약속이 아니다.

### 11.1 주요 배포 파일·revision 확인 기록

| 배포 저장소·revision | 확인한 파일·크기(bytes) | 원격 갱신일 |
| --- | --- | --- |
| google/translategemma-4b-it `10042cb0e6e7fdce748996a71dc3dc432a4e0c89` | safetensors 2개 합 **8,600,277,880** | 2026-01-28 |
| mradermacher/translategemma-4b-it-GGUF `d37868f759d2f817a43d28dd80cf9f982ffa62fd` | Q4_K_M **2,489,909,760**, Q8_0 **4,130,417,920** | 2026-10-06 |
| NAVER SEED 1.5B `0728a47d632019a8da5f53b663db1c175dc04115` | model.safetensors **3,171,119,736** | 2025-10-02 |
| facebook/nllb-200-distilled-600M `f8d333a098d19b4fd9a8b18f94170487ad3f821d` | pytorch_model.bin **2,460,457,927** | 2024-02-14 |
| facebook/m2m100_418M `55c2e61bbf05dfb8d7abccdc3fae6fc8512fd636` | pytorch_model.bin **1,935,796,948** | 2024-02-29 |
| opus-mt-tc-big-en-ko `ae8606b7b29a495f31ce679cee2007f536a3a5ce` | model.safetensors **418,346,322** | 2023-10-10 |
| opus-mt-ko-en `e42d1f41b66194e6d10512f8a27bebc1f4f5097e` | pytorch_model.bin **312,087,009** | 2023-08-16 |
| Hy-MT2-1.8B `9a341cd1b679d3efd23b46e847b01745a71ed792` | model.safetensors **4,077,072,784** | 2026-05-26 |
| Hy-MT2-1.8B-GGUF `a0c709d9fac510f2c807aa3af52872340dc37a4a` | Q4_K_M **1,133,080,448**, Q8_0 **1,908,528,192** | 2026-09-08 |
| Hy-MT2-1.8B-1.25bit-GGUF `9df5c824a00a744fb0512a29c640466f4d97dfb0` | Hy-MT2-1.8B-1.25Bit.gguf **461,860,800** | 2026-06-11 |
| Hy-MT2-1.8B-2bit-GGUF `b630487d19ab7f336664a15b07c638d0d1071471` | Hy-MT2-1.8B-2Bit.gguf **600,534,880** | 2026-05-26 |
| HY-MT1.5-1.8B-GGUF `265b2e615a7dc9b06c435dc878829ad99a512ba2` | Q4_K_M **1,133,080,512** | 2026-01-06 |
| CohereLabs/tiny-aya-water `41a99216d12b3ef4881df762934186e5e4d2bbc1` | safetensors 2개 합 **6,698,488,528** | 2026-09-30 |
| Supertone/supertonic-3 `3cadd1ee6394adea1bd021217a0e650ede09a323` | duration/text/vector/vocoder ONNX 합 **398,075,273**, 설정·style 별도 | 2026-05-18 |
| sherpa `tts-models` release asset | supertonic-3 int8 tar.bz2 **128,774,318** | 개별 asset 메타데이터에서 크기 확인 |
| facebook/mms-tts-kor `1b6491366d2ed6ea8e4e735607155d9f0110df29` | model.safetensors **145,217,528** | 2023-09-01 |
| myshell-ai/MeloTTS-Korean `0207e5adfc90129a51b6b03d89be6d84360ed323` | checkpoint.pth **207,860,748**, config/G2P/BERT 별도 | 2024-02-29 |
| hexgrad/Kokoro-82M `f3ff3571791e39611d31c381e3a41a3af07b4987` | kokoro-v1_0.pth **327,212,226**, voices 별도 | 2025-04-10 |
| Qwen 0.6B CustomVoice `85e237c12c027371202489a0ec509ded67b5e4b5` | main **1,811,626,576** + speech tokenizer **682,293,092** | 2026-01-29 |
| seastar105/pocket-tts-korean-300m | model.safetensors **1,344,315,200**, korean.yaml·tokenizer 별도 | 고정 revision은 후속 실험 manifest에서 봉인 |
| Piper catalog `ko_KR-kss-medium` | ONNX **63,221,984**, JSON **5,232** | catalog·해당 MODEL_CARD 함께 확인 |

위 HF 파일 크기는 [공개 API 예시][M1]와 각 모델의 `Files` 목록을 사용했다. Mozilla는 모델 body가 아닌 registry JSON과 **HTTP HEAD**로 압축 크기만 확인했다:

| Mozilla Android 모델 | model.gz | shortlist.gz | vocab.gz | 다운로드 합 |
| --- | --- | --- | --- | --- |
| en-ko `cjk_retrain_base-memory_GP50C3MpQ9apCWZOW-f3PA` | 33,738,001 | 3,471,311 | src 402,480 + trg 412,614 | **38,024,406 bytes** |
| ko-en `cjk_retrain_base-memory_QgYNtG3BTzKBFSV1wl06Pg` | 32,152,814 | 4,381,854 | 706,864 | **37,241,532 bytes** |
| 합 | | | | **75,265,938 bytes** |

공식 [registry JSON][T7]의 `baseUrl + files.<항목>.path`가 실제 다운로드 URL이다. 압축 해제 모델 본체는 각각 43,849,787 / 43,977,787 bytes이며 추가 파일·runtime·임시 공간이 더 필요하다. 배포 시 uncompressedHash까지 대조한다.

### 11.2 유지보수 확인

| 프로젝트 | 확인한 상태 | 선정에 미치는 영향 |
| --- | --- | --- |
| Tencent-Hunyuan/Hy-MT2 | API pushed_at 2026-08-26, 모델/GGUF 2026 공개 | 비교적 최근 공개. 모바일 버전 호환성은 따로 고정 |
| Mozilla translations | pushed_at 2026-10-29, registry 2026-11-02 생성 | 현재 저장소/레지스트리 사용. 구 firefox-translations-models README는 이전 안내임 |
| browsermt/bergamot-translator | archived 아님, pushed_at 2024-05-12 | ARM workflow 존재와 최신 Android 유지보수 보장은 구별 |
| sherpa-onnx | pushed_at 2026-10-29, Flutter 패키지 2.0.1 확인 | 모바일·Dart 경로의 유지보수 장점 |
| OHF-Voice/piper1-gpl | pushed_at 2026-10-30, GPL-3.0 | 구 MIT 저장소만 보는 판단 방지 |
| MyShell MeloTTS | pushed_at 2024-12-24 | 한국어 mobile front-end 유지보수 부담 |
| Supertonic 코드 | **2026-09-09 archive**, 모델 3 가중치 공개 유지 | 모델 이용 가능성과 upstream 개발 지속을 분리 |

### 11.3 공식 자료 색인

번역:

- [T1 — Google ML Kit Translation][T1], [Android와 동적 모델 관리][T1a], [지원 언어][T1b].
- [T2 — TranslateGemma 공식 카드·사용법·평가][T2], [기술 보고서·언어 부록][T2a], [제3자 GGUF][M1q].
- [T3 — NAVER SEED 1.5B 공식 카드][T3], [자체 라이선스][L3].
- [T4 — NLLB 600M 공식 카드][T4], [FLORES 언어 코드][T4a].
- [T5 — M2M100 418M 공식 카드][T5].
- [T6a — OPUS EN→KO][T6a], [T6b — OPUS KO→EN][T6b].
- [T7 — Mozilla 현재 모델 레지스트리][T7], [현재 모델·코드 안내][T7b], [과거 모델 저장소와 이전 안내][T7a].
- [T8 — HY-MT1.5 공식 카드][T8], [모바일 demo 자료(1.5 초저비트)][T8a], [1.5 계약][L2].
- [T9 — Hy-MT2 공식 카드][T9], [공식 GGUF][T9a], [양자화·평가 보고서][B3], [1.8B 원본 계약][L1], [GGUF 계약][L1q].
- [T10 — Tiny Aya Water][T10], [공식 언어·변형 안내][T10a].
- [T11 — Papago 클라우드 API][T11].

TTS·모바일:

- [S1 — Android Voice API][S1], [TextToSpeech API][S1a], [Google 언어 목록][S2], [Samsung 음성 설치 안내][S3].
- [S4 — Piper 엔진][S4], [한국어 KSS MODEL_CARD][S5], [Piper 음성 catalog][S5a].
- [S5 — Kokoro 모델][S6], [공식 VOICES][S6v], [sherpa Kokoro 변환본][S6a].
- [S6 — sherpa-onnx][S7], [Flutter 패키지][R9].
- [S7 — MMS-TTS-kor][S10].
- [S8 — MeloTTS-Korean][S13], [공식 한국어 front-end 코드][S13a].
- [S9 — Supertonic 3 공식 모델][S8], [한국어·Android·Dart 예제][S9], [모델 계약][L5], [보관된 코드 저장소][S8a].
- [S10 — Qwen3-TTS 0.6B CustomVoice][S14].
- [S11 — Pocket TTS 공식 저장소][S11], [S12 — 제3자 Pocket 한국어 300M][S12].
- [R1 — llama.cpp Android][R1], [R4 — Bergamot ARM64 NDK workflow][R4], [R2 — ORT Mobile][R2], [R3 — CTranslate2 hardware support][R3], [R6 — STQ1_0 PR 상태][R6], [R7 — Snapdragon backend][R7].

### 11.4 조사 이행 기록

변경은 **이 보고서 1개**에 한정했다. 원격 모델 저장소는 API JSON·카드·라이선스·HTTP HEAD만 읽었고 가중치/음성/APK를 다운로드하지 않았다. 모델 실행·변환·양자화·컴파일, Android 빌드·실기기 접속·테스트, Playwright, 서버 접속·설정·배포, 별도 복제/worktree, Git reset/clean/stash/rebase/push는 수행하지 않았다. 후속 실험 표·측정 명령은 **계획**이며 실행 결과가 아니다.

[T1]: https://developers.google.com/ml-kit/language/translation
[T1a]: https://developers.google.com/ml-kit/language/translation/android
[T1b]: https://developers.google.com/ml-kit/language/translation/translation-language-support
[T2]: https://huggingface.co/google/translategemma-4b-it
[T2a]: https://arxiv.org/pdf/2601.09012
[T3]: https://huggingface.co/naver-hyperclovax/HyperCLOVAX-SEED-Text-Instruct-1.5B
[T4]: https://huggingface.co/facebook/nllb-200-distilled-600M
[T4a]: https://github.com/facebookresearch/flores/blob/main/flores200/README.md
[T5]: https://huggingface.co/facebook/m2m100_418M
[T6a]: https://huggingface.co/Helsinki-NLP/opus-mt-tc-big-en-ko
[T6b]: https://huggingface.co/Helsinki-NLP/opus-mt-ko-en
[T7]: https://storage.googleapis.com/moz-fx-translations-data--303e-prod-translations-data/db/models.json
[T7a]: https://github.com/mozilla/firefox-translations-models
[T7b]: https://github.com/mozilla/translations
[T8]: https://huggingface.co/tencent/HY-MT1.5-1.8B
[T8a]: https://huggingface.co/tencent/Hy-MT1.5-1.8B-2bit
[T9]: https://huggingface.co/tencent/Hy-MT2-1.8B
[T9a]: https://huggingface.co/tencent/Hy-MT2-1.8B-GGUF
[T10]: https://huggingface.co/CohereLabs/tiny-aya-water
[T10a]: https://docs.cohere.com/v2/docs/tiny-aya
[T11]: https://api.ncloud-docs.com/docs/ai-naver-papagonmt-translation
[B3]: https://arxiv.org/html/2605.22064v1
[L1]: https://huggingface.co/tencent/Hy-MT2-1.8B/blob/main/LICENSE.txt
[L1q]: https://huggingface.co/tencent/Hy-MT2-1.8B-GGUF/blob/main/LICENSE.txt
[L2]: https://huggingface.co/tencent/HY-MT1.5-1.8B/blob/main/License.txt
[L3]: https://huggingface.co/naver-hyperclovax/HyperCLOVAX-SEED-Text-Instruct-1.5B/blob/main/LICENSE
[L4]: https://ai.google.dev/gemma/terms
[L5]: https://huggingface.co/Supertone/supertonic-3/blob/main/LICENSE
[M1]: https://huggingface.co/api/models/tencent/Hy-MT2-1.8B-GGUF?blobs=true
[M1q]: https://huggingface.co/mradermacher/translategemma-4b-it-GGUF
[S1]: https://developer.android.com/reference/android/speech/tts/Voice
[S1a]: https://developer.android.com/reference/android/speech/tts/TextToSpeech
[S2]: https://support.google.com/accessibility/android/answer/11101402?hl=en
[S3]: https://www.samsung.com/us/support/answer/ANS10003701/
[S4]: https://github.com/OHF-Voice/piper1-gpl
[S5]: https://huggingface.co/rhasspy/piper-voices/blob/main/ko/ko_KR/kss/medium/MODEL_CARD
[S5a]: https://huggingface.co/rhasspy/piper-voices/blob/main/voices.json
[S6]: https://huggingface.co/hexgrad/Kokoro-82M
[S6v]: https://huggingface.co/hexgrad/Kokoro-82M/blob/main/VOICES.md
[S6a]: https://github.com/k2-fsa/sherpa/blob/master/docs/source/onnx/tts/pretrained_models/kokoro.rst
[S7]: https://github.com/k2-fsa/sherpa-onnx
[S8]: https://huggingface.co/Supertone/supertonic-3
[S8a]: https://github.com/supertone-oss-archive/supertonic
[S9]: https://k2-fsa.github.io/sherpa/onnx/tts/all/Korean/supertonic-3-ko.html
[S10]: https://huggingface.co/facebook/mms-tts-kor
[S11]: https://github.com/kyutai-labs/pocket-tts
[S12]: https://huggingface.co/seastar105/pocket-tts-korean-300m
[S13]: https://huggingface.co/myshell-ai/MeloTTS-Korean
[S13a]: https://github.com/myshell-ai/MeloTTS/blob/main/melo/text/korean.py
[S14]: https://huggingface.co/Qwen/Qwen3-TTS-12Hz-0.6B-CustomVoice
[R1]: https://github.com/ggml-org/llama.cpp/blob/master/docs/android.md
[R2]: https://onnxruntime.ai/docs/tutorials/mobile/
[R3]: https://opennmt.net/CTranslate2/hardware_support.html
[R4]: https://github.com/browsermt/bergamot-translator/blob/main/.github/workflows/arm.yml
[R5]: https://pub.dev/packages/google_mlkit_translation
[R6]: https://github.com/ggml-org/llama.cpp/pull/22836
[R7]: https://github.com/ggml-org/llama.cpp/blob/master/docs/backend/snapdragon/README.md
[R8]: https://pub.dev/packages/flutter_tts
[R9]: https://pub.dev/packages/sherpa_onnx

## 12. 후속 재검증과 Model Lab 구현 — 2026-11-02

### 12.1 최초 보고서와 달라진 점

번역 11개/TTS 12개 항목의 공식 배포 메타데이터와 주요 계약을 다시 확인했다. 가중치는 다운로드하지 않았다. `model_lab/assets/revalidation.json`에 revision·파일 bytes·공개 SHA와 Mozilla Android registry를 기록했다. 검증 시점의 정보는 고정된 증거이며 이후 업데이트를 자동 승인하지 않는다.

| 항목 | 재확인·후속 결정 |
| --- | --- |
| HY-MT1.5 / Hy-MT2 | **1.5의 한국 제외 계약을 2에 적용하지 않는다.** 2 원본·공식 GGUF의 실제 Apache 2.0 원문을 확인. 공식 Q4_K_M 하나만 다운로드 manifest에 승인 |
| Hy-MT2 파일 | `a0c709d9fac510f2c807aa3af52872340dc37a4a`의 `Hy-MT2-1.8B-Q4_K_M.gguf`, **1,133,080,448 B**, SHA `dc5f44fcf1fa496ee7ad725982c0c8c553a4de00259b53af84c4b89fb0c06699` |
| llama.cpp Android | `llamadart 0.17.4` / native `v0.8.0-1` / llama.cpp `8642541b255bfb5dc39cd351a178be09013a55d6`. ARM64 CPU compact만 선택. model architecture/template는 실제 load 때 다시 확인. pre-release runtime을 정식 채택 완료로 보지 않음 |
| Mozilla | base-memory KO↔EN `Release Android` 모델 존재와 두 방향 gzip 합 **75,265,938 B** 재확인. 현 유지 소스는 `mozilla/translations`. 전체 native/Flutter binary·MPL source/notice chain 미선정으로 **미구현** 유지 |
| ML Kit | [최신 번역 조건](https://developers.google.com/ml-kit/language/translation/translation-terms?hl=en)·[SDK 약관](https://developers.google.com/ml-kit/terms) 재확인. 출처 표시 적용. 입력/출력의 기기 처리와 SDK의 업데이트/성능·이용 지표 통신을 구별. 출시 개인정보 고지 필요 |
| TranslateGemma | Gemma 계약, gated 원본 template 접근과 제3자 Q4 출처 확인이 필요. 지금은 **CONDITIONAL·미구현** |
| NAVER | MAU 조건 외 **NAVER 경쟁 서비스 조건**을 제품 용도와 함께 검토해야 함. 승인 Q4 없음. **CONDITIONAL·미구현** |
| Piper KO | KSS card의 NC-SA와 현 GPL 엔진을 다시 확인. 작은 63MB 파일이라는 이유로 상업 허용하지 않음. **BLOCKED** |
| Supertonic 3 | sample code MIT ≠ weights OpenRAIL-M. 사용 제한 전달·선택 native bundle 고지가 미완료라 **CONDITIONAL·내장 미구현**. 외부 system TTS APK도 이번에 설치/연결하지 않음 |
| Pocket official | 현 code MIT / HF weights CC BY 4.0을 구별하고 공식 KO 미지원 유지. 제3자 Korean 300M을 공식 한국어 지원으로 취급하지 않음 |

그 외 NLLB·MMS·Tiny Aya는 NC로 상업 후보에서 제외했다. M2M100·OPUS·Melo·Qwen·Pocket Korean은 가중치 자체의 허용과 선택할 Android runtime/tokenizer/G2P/화자 권리의 검증을 구별해 CONDITIONAL로 두었다. Kokoro는 가중치 라이선스와 별개로 KO 미지원이라 실행 대상이 아니다. **23개 전체의 개별 판정·용량·RAM 추정·근거는 호환성 보고서 2–3절**에 있다.

### 12.2 실제 만든 범위

정식 앱 변경 없이 `model_lab/`에 별도 package **`com.traversation.traversation_model_lab`**인 Android debug companion을 구현했다. 프로젝트를 복제하지 않았고 서버 코드/설정 및 기존 미커밋 사용자 변경을 보존했다. 정식 릴리스의 번역/TTS 기본값을 교체하지 않았다. Gradle release/profile, Dart non-debug, native non-debug 실행을 차단한다.

| 구분 | 구현 상태 |
| --- | --- |
| ML Kit | SDK 실호출 연결·언어팩 준비·retained translator 해제·Android 컴파일. 이번 기기 실행은 NOT RUN |
| Google/Samsung TTS | 설치 package/KO offline voice 조회, 화자·속도, 재생/정지·WAV 생성/검증/SAF export의 네이티브 연결·컴파일. 실기기 음성·fallback identity 검증은 NOT RUN |
| Hy-MT2 Q4 | pinned 단일 파일의 선택 다운로드/공간 확인/진행률/취소/bytes·SHA/삭제·lazy load/unload, 공식 instruction·embedded template·CPU 추론 어댑터 **코드 준비**. 파일 다운로드·실제 load·출력은 NOT RUN |
| 나머지 후보 | 종류·출처·권리 판정·미구현 이유를 UI에 제공. 실행 버튼 비활성. 더미/서버 응답 없음 |
| 기록·품질 | 실제 출력/오류·cold/warm/기기/조건·표본 PSS/배터리 온도·수동 평가를 JSONL에 보존, 복사/SAF export |

기존 TranslationEngine과 동일한 호출 형태의 **독립 LabTranslationEngine port**를 사용한다. 동일 타입을 공유하거나 정식 서비스 통합까지 끝났다는 뜻이 아니다. 채택 시 명시적 wrapper가 필요하다. TTS는 첫 PCM callback/파일 계측을 위해 별도 MethodChannel을 쓴다.

기존 MT16쌍의 양방향32개 + 확인 가능한 D13 원본5개 + 금액/날짜 보충4개 = **41개 번역 입력**, 기존 **16개 TTS 입력**을 준비했다. D13 문서의 11문장 요약을 근거로 원본이 없는 입력을 꾸미지 않았다. reference 초안과 역사적 QA 출력을 새 모델 결과로 사용하지 않는다.

### 12.3 용량과 이번 검증의 한계

최종 ARM64 debug APK **116,612,647 B (약 116.61MB)**, SHA-256 **`e40c9b7c670ec977d9e87dad2f058540bd1c65ced4f04e422f4adef567c4a24c`**. [로컬 APK 검사](../model_lab/verification/apk-inspection.json)에 개별 native 크기와 ABI를 남겼다. llama/ggml/mtmd 7개 `.so`는 strip 후 **12,863,440 B**이며, GGUF/ONNX/safetensors 가중치는 APK에 없다. Flutter debug의 Vulkan validation layer는 포함되지만 LLM의 Vulkan backend를 포함/사용한다는 뜻은 아니다. 이 debug 전체 크기를 정식 앱 release의 증가분으로 옮기지 않는다. 정식 앱은 이번 변경으로 추가된 모델/runtime 0 B다.

- Dart 직접 정적 분석 통과. `flutter analyze`는 이 환경 한글 경로의 LSP 초기화 오류가 있어 성공으로 보고하지 않는다.
- 변경 범위 **11개 테스트 통과**. 작은 integrity fixture·SDK mock·widget 검사이며 실제 품질/속도 결과가 아니다.
- Android Kotlin/ARM64 debug APK 빌드 성공, 로컬 ZIP/ELF 의존성 확인. 실기기 install/ADB/load/benchmark는 하지 않았다.
- 다운로드 구현은 있으나 1.133GB 실제 수신 성공은 미검증. ML Kit 팩·시스템 음성 팩의 실제 전체 용량도 미측정이다.
- 실제 순간 peak RAM/들리는 첫 소리/SoC 온도/mWh는 null. 표본 PSS 최대와 배터리 온도를 각각 정확한 이름으로 기록한다. 시스템 TTS 메모리는 별도 process이므로 앱 PSS만으로 비교하지 않는다.

평가 비중은 번역35/30/15/10/10, TTS30/25/15/15/15로 반영했지만 실측 전 임의 점수·종합 순위를 만들지 않았다. 최종 권고는 **ML Kit+설치된 시스템 TTS를 가벼운 baseline, Hy-MT2 Q4를 선택형 고급 첫 실험**으로 유지한다. 이는 채택/품질 합격 판정이 아니다. 다음 단계는 [실기기 안내](ON_DEVICE_BENCHMARK_GUIDE.md)에 따라 사용자가 모델 준비·폰 시험을 시작하는 것이다.


## 13. Model Lab 아이콘·실제 Android 이식 및 실험 — 2026-11-02

사용자가 허용한 기존 승인 Galaxy 한 대에서 독립 Model Lab만 설치했다. 기기는 **SM-S938N / Android16 / SDK36 / SM8750 / arm64-v8a / RAM11,654,467,584B**다. 정상 앱·서버·3D Tower Defense 및 기존 미커밋 변경은 보존했다.

먼저 청록 배경·단일 말풍선·교환 화살표의 원본 아이콘을 직접 제작하고 1024PNG/SVG, adaptive/round/monochrome/mipmap에 적용했다. 작은 크기와 round/themed mask를 검토하고 APK 참조를 확인한 **아이콘 전용 로컬 커밋0d9bab3**을 남긴 후 모델 작업으로 진행했다. 원본은 `model_lab/design/launcher/`에 있다.

| 모델 | 이번에 확보한 실제 증거 |
| --- | --- |
| ML Kit | 언어팩 준비, KO↔EN 실제 번역·오프라인 성공. D13 포장·예약자·계산서 오역 재현 |
| Hy-MT2 Q4 | 공식 pin1.133GB 다운로드·SHA, hunyuan-dense/template 확인, CPU 실제 추론·오프라인 reload·메모리 해제 |
| Mozilla/Bergamot | 공식 Android 모델과 공식 WASM3.0/v0.6.0을 로컬 WebView로 연결. 두 방향 실제 출력·오프라인·해제 성공. 전체 다운로드80.33MB / 설치110.97MB |
| TranslateGemma Q4 | 사용자가 Gemma 동의 완료·실험 승인을 확인한 뒤 제3자 pin2.490GB 다운로드·SHA, gemma3/template 확인, 언어 코드 기반 KO↔EN 대표8문장과 공통41문장 오프라인 성공 |
| Google TTS | 설치된 KO offline voice, 실제 WAV·지연·RTF 기록. public default/Google voice IDs 근거와 Binder 확인 한계 구분 |
| Samsung TTS | 패키지는 설치됐지만 private engine 접근 거부 후 Google fallback을 발견. 차단하고 Samsung 음성 성공으로 집계하지 않음 |
| Supertonic3 INT8 | 공식 sherpa 압축본과 mirror7파일 byte-identical 확인. sherpa_onnx2.0.1 CPU 내장·실제10화자 조회·WAV 생성. 실제 샘플레이트44100Hz |

Mozilla native NDK 시도는 이 환경의 CMake fail-fast(-1073740791)로 중단하고, 기존 공식 WASM으로 실행 경로를 바꿨다. 추론 엔진을 새로 만들거나 모델을 대체하지 않았다. Mozilla source/glue pin·MPL 원문·우리 bridge 전체 소스 경로를 고지했다. WebView renderer는 앱 PSS와 별도다.

Supertonic의 안내 페이지24kHz와 실제 canonical tts.json/native/WAV44100Hz 차이를 확인했다. 모델 교체 없이44100Hz 검증으로 정정했다. 원본 가중치 OpenRAIL-M과 sample code MIT/runtime Apache를 구별한다. runtime27.18MB는 모델145.30MB에 별도이며 전체 모델 가중치는 APK/Git에 없다.

4개 번역 모델의 공통41입력·Google/Supertonic의16TTS와 각5회 반복을 완료했다. 실제299개 journal행·36개 SHA 검증 WAV를 보존했다. 수치·출력·세션별 네트워크 증거와 미해결 항목은 **[실기기 결과 보고서](ON_DEVICE_MODEL_RESULTS_2026-11-02.md)**를 따른다. 앱 JSONL의 평가/점수는 null을 유지하며 사람이 기록 탭에서 의미·발음·자연스러움·중대 오류를 입력할 수 있다. 1–12절의 초기 추천을 이번 실험의 종합 우승 판정으로 읽지 않는다. 특히 경량 모델의 여행 표현 오역, LLM의 수초 지연·RAM 부담, 시스템 TTS 접근 차이를 실제 출력과 함께 검토해야 한다.
