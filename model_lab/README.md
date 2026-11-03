# Traversation Model Lab

Android 개발 전용 번역·TTS 비교 앱. 정식 Traversation과 다른 패키지
`com.traversation.traversation_model_lab`을 사용한다. 기존 앱의 코드, 의존성,
서버 설정, 사용자 데이터는 수정하지 않는다. 프로젝트 복제본이 아닌 작은 실험용 companion이다.

**현재 상태 (2026-11-02):** SM-S938N / Android16 / SM8750 / RAM11.65GB에서
ML Kit, Hy-MT2 Q4, Mozilla/Bergamot, TranslateGemma의 양방향·오프라인41문장과
Google TTS·Supertonic3의16문장 WAV 생성을 확인했다. 각5회 반복과 기능 probe를 포함해
실제299개 journal행·36개 SHA 검증 WAV를 보존했다. 수치·출력·한계는
[실기기 결과](../docs/ON_DEVICE_MODEL_RESULTS_2026-11-02.md)를 기준으로 한다.
Samsung TTS는 설치됐지만 private engine 바인딩 거부로 이 폰에서 검증하지 못했다.
Google 대체 연결을 Samsung 결과로 기록하지 않도록 차단한다. 사람의 청취·의미 평가는 별도다.

## 시작

Flutter 3.47.9 / Dart 3.13.7, JDK 17 이상, Android SDK 필요. Android ARM64,
API 26 이상만 대상으로 한다. 이 프로젝트의 release/profile 빌드는 차단된다.

```powershell
Set-Location model_lab
flutter pub get
dart analyze --fatal-infos --format machine lib test tool/device_driver.dart
flutter test --no-pub test/lab_safety_test.dart test/bundle_store_test.dart test/lab_ui_test.dart
flutter build apk --debug --target-platform android-arm64 --no-pub
```

Windows에서는 필요하면 해당 셸에서만 `JAVA_HOME`을 Android Studio의 `jbr`로 지정하고
`GRADLE_OPTS=-Dfile.encoding=UTF-8`을 설정한다. 검증 환경의 한글 경로에서
`flutter analyze`의 LSP 초기화가 실패하여 위 Dart 직접 분석 명령을 사용했다.

APK: `build/app/outputs/flutter-apk/app-debug.apk`. 이미 연결·승인된 기기를 지정한
`python tool/connect_device.py --serial APPROVED_USB_SERIAL --install`로 Lab만 설치한다.
package 검사 후 `install -r`하여 Lab 결과와 모델을 보존한다. 앱 시작 시 자동 다운로드·추론하지 않는다.

## 제공 범위

- 번역: KO↔EN, 41개 공통 입력, 직접 입력, 실제 결과 복사·JSONL 기록.
- ML Kit: 명시적인 Wi-Fi 언어팩 준비. 내부 로딩 시간·팩 크기는 미측정으로 유지.
- Hy-MT2: 공식 Q4_K_M 1,133,080,448 bytes 선택 다운로드, 여유 공간 검사,
  진행률·취소·크기/SHA-256 검증·삭제·명시적 로딩·해제. 가중치는 저장소와 APK에 없음.
- TranslateGemma: 제3자 Q4_K_M 2,489,909,760B pin. 원본 Gemma 조건 동의 후 개인 연구용 다운로드.
  전용 embedded template + source/target 언어 코드, history 없음, greedy 설정.
- Mozilla: 공식 Release Android 모델 + 공식 WASM/glue. 다운로드80,326,631B / 설치110,972,091B.
  로컬 전용 Android WebView CPU, 한 방향씩 로드·해제. MPL 고지·소스 경로 포함.
- TTS: 설치된 Google/Samsung의 오프라인 한국어 음성 조회, 화자·속도, 재생·중지·WAV 내보내기.
  Supertonic3는 sherpa_onnx2.0.1 / CPU2threads / steps8 / ko, 10화자, **44.1kHz**.
  INT8 7파일145,295,768B. 동기 FFI 합성 중에는 정리 완료까지 busy를 유지한다.
- 계측: 앱 PSS 표본, 배터리 온도·thermal status, cold/warm 구분, 실제 작업 시간.
  들리는 첫 소리, 정확한 peak RAM, 소비 전력과 종합 점수는 자동 추정하지 않는다.
- 모든 후보의 출처·라이선스·미구현 이유, 수동 품질 평가, 시스템 파일 선택기를 통한 내보내기.

## 파일

| 경로 | 역할 |
| --- | --- |
| `assets/catalog.json` | 11개 번역 / 12개 TTS, gate와 GGUF pins. BLOCKED/UNKNOWN 비활성, 명시적 연구 후보만 조건부 실행 |
| `assets/mozilla-bundle.json` · `assets/supertonic-bundle.json` | 파일별 compressed/expanded 크기·SHA·출처 |
| `assets/revalidation.json` | 공개 메타데이터 재확인 기록. 승인 manifest를 자동 변경하지 않음 |
| `assets/native-runtime-manifest.json` | 네이티브 런타임 release·commit·archive digest |
| `assets/corpus.json` | 기준 번역 초안과 입력. 모델 출력 아님 |
| `assets/licenses/` | 가중치·런타임·vendor 고지, 앱 라이선스 화면에도 표시 |
| `lib/lab_types.dart` | 기존 TranslationEngine과 같은 호출 형태의 독립 실험 port |
| `lib/translation_adapters.dart` | ML Kit / lazy llama.cpp CPU 어댑터 |
| `lib/bundle_store.dart` | 다중 파일 공간 검사·선택 다운로드·취소·무결성·관리 파일 삭제 |
| `lib/mozilla_adapter.dart` · `assets/bergamot/` | 공식 WASM을 호출하는 로컬 bridge와 전체 소스 |
| `lib/supertonic_adapter.dart` | persistent isolate가 공식 native 포인터를 소유하는 ONNX 호출 |
| `android/app/src/main/kotlin/.../MainActivity.kt` | 설치된 TTS·WAV·저장소·표본 계측·SAF export |
| `tool/capture_android.ps1` | 기본 PLAN ONLY. `-Start -Serial`이 있어야 ADB 계측 |
| `tool/summarize_results.py` | 내보낸 실제 JSONL의 같은 조건끼리 집계; 순위 생성 안 함 |
| `tool/inspect_apk.py` | 로컬 APK 크기·ABI·네이티브 라이브러리·가중치 미포함 검사 |
| `design/launcher/` | 1024원본·SVG·preview. adaptive/round/monochrome/mipmap을 전용 generator로 생성 |
| `tool/connect_device.py` · `tool/device_driver.dart` · `tool/run_device_corpus.py` | authenticated debug VM을 통한 제한된 실제 controller 호출 |

## 공통 입력 실행

앱에서 모델별 조건 확인·다운로드를 먼저 완료한다. corpus runner는 모델을 자동 다운로드하지 않는다.
정상 대표 입력을 확인한 모델만 full을 실행하며, 모든 모델은 한 번에 하나씩 로드한다.

```powershell
python tool/run_device_corpus.py --serial APPROVED_USB_SERIAL --engine mozilla --phase smoke --offline --dart C:\tools\flutter\bin\cache\dart-sdk\bin\dart.exe
# 대표 입력 성공 후: --phase full --repeats 5
```

`--offline`은 Wi-Fi·모바일 데이터의 원래 상태를 저장하고 끈 뒤 active default network가
없는지 확인하며 `finally`에서 복원한다. USB 연결은 유지한다. VM 인증 URL과 원시 결과는
ignored `results/`에만 저장한다. 임의 평가·임의 URL·exported receiver·일반 HTTP 서버는 없다.
Python에서는 현재 Flutter의 Dart SDK 절대 경로를 지정한다. 시스템 PATH의 오래된 Dart는 사용하지 않는다.

GGUF load 전 SHA 검사 시간과 실제 load 시간을 분리한다. Hy-MT2는 공식 샘플링
temp.7/topK20/topP.6/penalty1.05, TranslateGemma는 greedy. CPU4threads/context2048/max256/seed42.
Mozilla의 앱 PSS는 WebView renderer를, 시스템 TTS의 앱 PSS는 별도 엔진 process를 제외한다.
동일 입력·설정·버전의 warm 호출만 지연 집계한다. 정확한 peak RAM·SoC 온도·에너지·청취 점수는
측정하지 않았으면 null이다. CONDITIONAL 연구 실행을 제품용 승인으로 보지 않는다.

향후 정식 앱에 채택할 때는 이 port를 production TranslationEngine에 명시적으로
forward하는 wrapper가 필요하다. 타입 자체를 공유한다고 주장하지 않는다.

[호환성·라이선스 보고서](../docs/ON_DEVICE_MODEL_COMPATIBILITY.md) ·
[실기기 실행 안내](../docs/ON_DEVICE_BENCHMARK_GUIDE.md) ·
[기존 조사와 변경 이력](../docs/TRANSLATION_TTS_MODEL_RESEARCH.md)

## 8종 번역 최적화 실험 — 2026-11-03

0.3.0+3에 개발 전용 **8종 비교** 탭을 추가했다. TG/HY 각각A(기존),B(상황),
C(용어 지시 또는 앱 검증),D(검수 규칙의 입력 명확화+검증)를 비교한다.
새 모델·새 native runtime·TTS 변경 없이 기존 GGUF를 검사해 재사용한다.
TG-B는 공식 context API가 아닌 text wrapper 실험이며, TG-C는 자동 교정 없는 검증이다.

개발10입력과 독립28평가입력(양방향14개씩)을 `assets/optimization/`에 SHA로 고정했다.
실험 journal과 모델 load 기록은 별도 `optimization-8way-2026-11-03-v1/`에 저장한다.
기존41입력 결과를 새 A로 대신하지 않는다. 사람 평가 전 개선/악화 수는 null이다.
개발10문장×8조건과, 형식 검증을 통과한 **HY-A/B/C/D·TG-A/C/D의7조건×독립28문장**을
Galaxy에서 실행했다. TG-B의 문맥 적용4개는 설명/표지 유출로 실패해 평가에서 제외했다.
사용자 중지1건을 보존하고 재개 때 미완료53건만 처리했다. 총277모델 호출/로드5회이며
사람 평가 전 개선/악화 수와 품질 점수는 여전히 null이다. HY-C는 계산서·체크아웃 사례의
우선 검수 후보이고, 역 이름·포장 등의 새 오역도 남았다. 최종 엔진 채택은 미정이다.

[같은 입력8조건 실제 CSV](verification/optimization-8way-2026-11-03-v1/device-run-2026-11-03/exports/same-input-comparison.csv) ·
[원본 journal·성능·중단/재개 증거](verification/optimization-8way-2026-11-03-v1/device-run-2026-11-03/README.md)

[8종 정의·정확한 입력 처리·검증 범위·실행 명령](../docs/ON_DEVICE_TRANSLATION_OPTIMIZATION_8WAY.md)을 따른다.
`tool/run_optimization_8way.py`는 설치 APK/소스/fixture SHA를 검사하고, 개발 형식 검증을
통과한 조건만 holdout으로 확장한다. 한 조건3회 연속 실패 시 중단하며 자동 재시도하지 않는다.
명시적 `--resume`은 미시도만, `--resume --retry-cancelled`는 취소된 요청까지 처리하며
완료/실패 요청은 다시 실행하지 않는다. `--thermal-guard`는 요청 사이에만 발열을 확인한다.
`tool/summarize_optimization_8way.py`는 실제 별도 JSONL에서 같은 입력8조건 CSV와
split/모델/조건/설정별 집계를 생성한다. 별도 구조 감사는 원본 상태와 구분해 반영한다.
`tool/collect_optimization_results.py`는 승인 기기의 Lab 증거만 읽어 수집하고,
이전 결과·출력 폴더를 덮어쓰지 않는다. 실행 후 모델 해제·통신 설정 복구도 완료했다.
