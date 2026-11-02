# Traversation Model Lab

Android 개발 전용 번역·TTS 비교 앱. 정식 Traversation과 다른 패키지
`com.traversation.traversation_model_lab`을 사용한다. 기존 앱의 코드, 의존성,
서버 설정, 사용자 데이터는 수정하지 않는다. 프로젝트 복제본이 아닌 작은 실험용 companion이다.

**현재 상태:** ML Kit와 Google/Samsung 시스템 TTS 호출 코드를 연결하고 Android
ARM64 debug APK를 빌드했다. Hy-MT2 Q4는 공식 파일을 검증하여 로드하는 최소 어댑터를
준비했다. 이 작업에서 모델 가중치 다운로드·실기기 설치·추론·청취는 **NOT RUN**이다.
실제 출력이 생기기 전에는 통합 성공, 품질 우위, 성능 순위를 표시하지 않는다.

## 시작

Flutter 3.47.9 / Dart 3.13.7, JDK 17 이상, Android SDK 필요. Android ARM64,
API 26 이상만 대상으로 한다. 이 프로젝트의 release/profile 빌드는 차단된다.

```powershell
Set-Location model_lab
flutter pub get
dart analyze --fatal-infos --format machine lib test
flutter test --no-pub test/lab_safety_test.dart test/translation_adapter_test.dart test/lab_ui_test.dart
flutter build apk --debug --target-platform android-arm64 --no-pub
```

Windows에서는 필요하면 해당 셸에서만 `JAVA_HOME`을 Android Studio의 `jbr`로 지정하고
`GRADLE_OPTS=-Dfile.encoding=UTF-8`을 설정한다. 검증 환경의 한글 경로에서
`flutter analyze`의 LSP 초기화가 실패하여 위 Dart 직접 분석 명령을 사용했다.

APK: `build/app/outputs/flutter-apk/app-debug.apk`. 설치와 ADB 사용은 별도 실기기
검증 단계다. 앱 시작 시 언어팩·GGUF를 자동 다운로드하거나 추론하지 않는다.

## 제공 범위

- 번역: KO↔EN, 41개 공통 입력, 직접 입력, 실제 결과 복사·JSONL 기록.
- ML Kit: 명시적인 Wi-Fi 언어팩 준비. 내부 로딩 시간·팩 크기는 미측정으로 유지.
- Hy-MT2: 공식 Q4_K_M 1,133,080,448 bytes 선택 다운로드, 여유 공간 검사,
  진행률·취소·크기/SHA-256 검증·삭제·명시적 로딩·해제. 가중치는 저장소와 APK에 없음.
- TTS: 설치된 Google/Samsung의 오프라인 한국어 음성 조회, 화자·속도, 재생·중지,
  WAV 생성·내보내기. Supertonic 3 내장은 미구현이다.
- 계측: 앱 PSS 표본, 배터리 온도·thermal status, cold/warm 구분, 실제 작업 시간.
  들리는 첫 소리, 정확한 peak RAM, 소비 전력과 종합 점수는 자동 추정하지 않는다.
- 모든 후보의 출처·라이선스·미구현 이유, 수동 품질 평가, 시스템 파일 선택기를 통한 내보내기.

## 파일

| 경로 | 역할 |
| --- | --- |
| `assets/catalog.json` | 11개 번역 / 12개 TTS, 라이선스 gate와 승인된 단일 다운로드 pin |
| `assets/revalidation.json` | 공개 메타데이터 재확인 기록. 승인 manifest를 자동 변경하지 않음 |
| `assets/native-runtime-manifest.json` | 네이티브 런타임 release·commit·archive digest |
| `assets/corpus.json` | 기준 번역 초안과 입력. 모델 출력 아님 |
| `assets/licenses/` | 가중치·런타임·vendor 고지, 앱 라이선스 화면에도 표시 |
| `lib/lab_types.dart` | 기존 TranslationEngine과 같은 호출 형태의 독립 실험 port |
| `lib/translation_adapters.dart` | ML Kit / lazy llama.cpp CPU 어댑터 |
| `android/app/src/main/kotlin/.../MainActivity.kt` | 설치된 TTS·WAV·저장소·표본 계측·SAF export |
| `tool/capture_android.ps1` | 기본 PLAN ONLY. `-Start -Serial`이 있어야 ADB 계측 |
| `tool/summarize_results.py` | 내보낸 실제 JSONL의 같은 조건끼리 집계; 순위 생성 안 함 |
| `tool/inspect_apk.py` | 로컬 APK 크기·ABI·네이티브 라이브러리·가중치 미포함 검사 |

향후 정식 앱에 채택할 때는 이 port를 production TranslationEngine에 명시적으로
forward하는 wrapper가 필요하다. 타입 자체를 공유한다고 주장하지 않는다.

[호환성·라이선스 보고서](../docs/ON_DEVICE_MODEL_COMPATIBILITY.md) ·
[실기기 실행 안내](../docs/ON_DEVICE_BENCHMARK_GUIDE.md) ·
[기존 조사와 변경 이력](../docs/TRANSLATION_TTS_MODEL_RESEARCH.md)
