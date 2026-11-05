# Traversation Model Lab 실기기 실행 안내

> 보관 기록: 이 문서가 링크하는 `model_lab/`·`translation-lab/` 실험 코드는 2026-11-05 정리에서 제거했다. 실측 결과는 `model_lab/verification/`에 있고, 코드는 커밋 `9e98fe3`에서 볼 수 있다.

갱신일 **2026-11-02 KST**. 기존 승인 Galaxy에서 독립 Lab 설치·모델 준비·추론·오프라인 실측을 진행했다. 실제 결과는 [실기기 보고서](ON_DEVICE_MODEL_RESULTS_2026-11-02.md), 권리 범위는 [호환성](ON_DEVICE_MODEL_COMPATIBILITY.md)에 기록한다. 아래는 재현 절차이며 청취·제품 승인·장시간 시험 완료를 뜻하지 않는다.

## 0. 현재 자동화 경로

앱에서 후보별 조건을 확인하고 파일을 준비한다. Mozilla·TranslateGemma·Supertonic은 명시적 개인 연구 후보이며 제품 승인이 아니다. TranslateGemma는 원본 Gemma 조건 동의가 먼저 필요하다. 이미 준비한 모델만 다음 도구로 실행한다.

```powershell
Set-Location model_lab
python tool/connect_device.py --serial APPROVED_USB_SERIAL --install
python tool/run_device_corpus.py --serial APPROVED_USB_SERIAL --engine mozilla --phase smoke --offline --dart C:\tools\flutter\bin\cache\dart-sdk\bin\dart.exe
# 대표 입력 성공 모델만 --phase full --repeats 5
```

connect는 APK package 검사 후 Lab만 install-r하며 결과/모델을 보존한다. runner는 명시한 승인 USB serial만 사용하고 다운로드·다른 앱 설치·데이터 삭제는 하지 않는다. authenticated debug VM service의 제한된 명령으로 **UI와 같은 controller**를 호출한다. 일반 HTTP 서버나 임의 eval은 없다. VM 인증 URL은 ignored results/connection.json에만 둔다.

`--offline`은 Wi-Fi/mobile-data 원래 값을 저장·비활성화하고 `Active default network: none`을 확인한 뒤 실행한다. finally에서 모델 해제·라디오 원상 복구·UTF-8 JSONL을 보존한다. USB 디버깅 연결은 유지한다. 앱 기록의 `offlineVerified`는 null인 채 외부 세션 증거의 row ID와 연결하며 자동 점수를 만들지 않는다.

지원 engine: mlkit / mozilla / hy-mt2-q4 / translategemma / google-tts / samsung-tts / supertonic3.
대표 번역8개·TTS5개 → 전체 번역41개·TTS16개. Mozilla는 방향별로 재로드한다. 다른 엔진도 모델을 하나씩 올리고 끝나면 해제한다. 반복5회는 같은 첫 입력으로만 추가하며 mixed-length corpus 전체를 지연 순위로 평균내지 않는다. 샘플 수·APK 버전·설정·warm 상태를 함께 보관한다.

Google/Samsung은 package가 설치돼 있어도 실제 서비스가 대체 연결될 수 있다. 이 기기의 Samsung은 private engine 거부로 **검증 실패**, Google 오디오를 Samsung으로 저장하지 않는다. Google의 공개 default+offline voice IDs로 확인한 범위와 public API가 Binder identity를 제공하지 않는 한계도 기록한다.

Supertonic3는10화자·CPU2threads·steps8·rate1·lang ko가 기본이며 실제44.1kHz WAV를 저장한다. 공식 페이지의24kHz 설명보다 canonical 설정과 WAV 헤더를 우선한다. 앱에서 화자·느린 속도·재생·정지·내보내기를 확인하고 **생성 지연 / PCM 콜백 / 재생 총시간**을 구별한다. 동기 native 합성은 즉시 선점 중단할 수 없어 정리 완료까지 busy가 유지된다.

Mozilla는 공식 WASM을 로컬 WebView에서 사용한다. app PSS에 renderer가 포함되지 않는다. `dumpsys activity services`의 Lab client 연결로 해당 renderer를 특정할 수 있을 때만 별도 PSS를 더한다. 다른 앱의 모든 WebView를 합치지 않는다. 시스템 TTS 엔진 process도 별도이며 앱 PSS를 모델 전체 RAM으로 표시하지 않는다.

아래는 기본 수동 재현 절차다. 과거 ‘이번에 실행하지 않음’ 표시는 초기 f543b0f 준비 체크포인트 당시 상태이며 현재 수행 여부는 위 결과 보고서를 따른다.

## 1. 빌드와 설치

새 `model_lab/` companion 앱은 정식 앱과 package/data가 다르다. 기존 앱을 지우거나 대체하지 않는다. Android **ARM64 / API 26+**, Flutter 3.47.9 / Dart 3.13.7로 빌드했다. release/profile은 금지된 실험 앱이므로 debug 결과를 release 성능으로 보고하지 않는다.

```powershell
Set-Location model_lab
flutter pub get
dart analyze --fatal-infos --format machine lib test tool/device_driver.dart
flutter test --no-pub test/lab_safety_test.dart test/bundle_store_test.dart test/lab_ui_test.dart
flutter build apk --debug --target-platform android-arm64 --no-pub
```

APK는 `model_lab/build/app/outputs/flutter-apk/app-debug.apk`다. 이미 승인·연결된 기기만 사용한다. 다음 수동 명령에서도 예시 serial을 그대로 사용하지 않는다.

```powershell
# 후속 실기기 검증 단계에서만 실행
adb devices -l
adb -s ACTUAL_SERIAL install -r model_lab/build/app/outputs/flutter-apk/app-debug.apk
adb -s ACTUAL_SERIAL shell am start -n com.traversation.traversation_model_lab/.MainActivity
```

폰 앱 이름은 **Traversation Model Lab**. 시작하면 번역/음성/기록·출처 탭이 표시되며 자동 모델 다운로드·추론은 없다. 기기 정보에서 model, OS/SDK, ABI, SoC(지원 API), 총 RAM과 Lab version을 확인한다. 기존 기록의 SM-S938N을 현재 연결 기기로 간주하지 않는다.

## 2. 시험 전 조건 기록

- 기기/OS/SoC/RAM, APK SHA·buildMode, 엔진·음성 팩 version, 모델 revision/digest를 보관한다.
- 사용 가능 저장 공간·기기 배터리 잔량·충전 여부, 화면 밝기, 절전/성능 모드, 실내 온도와 시작 배터리 온도를 기록한다. 동일 기기의 조건을 유지한다.
- 초기 다운로드와 실제 오프라인 실행을 분리한다. 준비 후 비행기 모드와 Wi-Fi off에서 같은 입력이 되는지 사람이 확인하고 별도 메모한다. `offlineVerified`는 앱이 자동 true로 만들지 않는다.
- 번역/TTS는 하나씩 실행한다. 로드·첫 호출·반복 호출·해제 후 baseline을 구분한다. 도중 OS가 process를 종료했다면 이전 실행과 이어진 warm run으로 취급하지 않는다.
- 시험 입력에 실제 예약/건강/개인 정보를 넣지 않는다. 준비된 corpus를 사용하면 재현과 결과 공유가 쉽다.

## 3. ML Kit KO↔EN

1. 번역 탭에서 **Google ML Kit** 선택 → 출처·조건 확인 → **KO/EN 언어팩 준비**. KO/EN 팩을 SDK가 Wi-Fi 조건으로 준비한다. 현재 설치돼 있으면 중복 다운로드하지 않는다.
2. 완료 후 네트워크를 끄고 같은 입력을 번역한다. Google 자동 번역 출처 표시를 유지한다. 입력은 서버 번역으로 보내지 않지만 SDK의 성능/이용 지표 통신은 [Google 조건](https://developers.google.com/ml-kit/terms)에 따른다.
3. corpus와 방향을 선택하고 **번역 실행**. 결과 복사·실제 호출 시간·상태는 기록 탭에서 확인한다. 내부 모델 로딩 시간과 팩 bytes는 null이며 실패로 꾸미거나 0으로 계산하지 않는다.
4. 첫 retained translator 호출을 cold/client-first, 같은 방향의 후속 호출을 warm으로 구분한다. 이 명칭이 OS page cache나 SDK 내부 모델 cold를 보장하지 않는다.

기존 D13의 포장·예약자·계산서 오류를 반드시 재검토한다. 새 화면이 결과를 예쁘게 표시한다고 의미 오류가 해결된 것이 아니다. [번역 조건](https://developers.google.com/ml-kit/language/translation/translation-terms?hl=en) 및 [Google attribution](https://docs.cloud.google.com/translate/attribution)은 출시 때도 유지한다.

## 4. Hy-MT2 Q4 선택 준비

이 작업에서 실제 모델 파일은 받지 않았다. 앱이 허용하는 유일한 GGUF는 다음 파일이다.

| 항목 | 값 |
| --- | --- |
| 공식 저장소 | `tencent/Hy-MT2-1.8B-GGUF` |
| 파일 | `Hy-MT2-1.8B-Q4_K_M.gguf` |
| revision | `a0c709d9fac510f2c807aa3af52872340dc37a4a` |
| 크기 | **1,133,080,448 B** (약 1.133GB / 1.055GiB) |
| SHA-256 | `dc5f44fcf1fa496ee7ad725982c0c8c553a4de00259b53af84c4b89fb0c06699` |
| URL | [고정 공식 파일](https://huggingface.co/tencent/Hy-MT2-1.8B-GGUF/resolve/a0c709d9fac510f2c807aa3af52872340dc37a4a/Hy-MT2-1.8B-Q4_K_M.gguf) |
| 고지 | [Apache 2.0 원문](https://huggingface.co/tencent/Hy-MT2-1.8B-GGUF/blob/a0c709d9fac510f2c807aa3af52872340dc37a4a/LICENSE.txt), MIT runtime 및 CPU/vendor 고지를 앱 라이선스 화면에 포함 |

1. **Hy-MT2 1.8B Q4_K_M** 선택. 크기·조건을 확인하고 다운로드 동의 버튼을 누른다. 앱 저장 공간이 모델+256MiB(**1,401,515,904 B**)보다 작으면 네트워크 요청 전에 거부한다. 실제 안정적인 폰 사용을 위해 OS/다른 앱의 여유 공간도 남긴다.
2. 다운로드 진행률은 수신 bytes다. 100% 뒤 SHA 검증까지 기다린다. 중단/통신 실패 시 `.part`를 지우며 재개 기능은 없다. 재시도는 처음부터다. 동일한 모델을 여러 개 받지 않는다.
3. 다운로드는 로딩과 별개다. **검사 후 모델 로드**를 눌러 전체 bytes/SHA를 확인한 뒤 native model을 연다. verificationMs와 loadMs가 별도 저장된다. tokenizer/template는 GGUF 내장 것을 사용한다.
4. 네트워크를 끄고 공통 입력을 실행한다. 로딩만 성공하고 번역을 반환하지 않으면 ‘통합 완료’로 판정하지 않는다. 첫 실행→같은 문장 반복→반대 방향을 각각 기록한다.
5. 완료 후 **메모리 해제**. 파일 제거가 필요할 때 **다운로드 모델 삭제**. 삭제 확인은 Lab 관리 파일만 대상으로 하며 기존 앱의 모델/데이터를 지우지 않는다. 백그라운드 전환 때도 중단·해제 요청을 한다.

CPU 전용, context 2048/threads 4, maxTokens 256/seed 42/thinking false가 기본이다. 정확한 생성 조건은 기록의 parameters에 있다. 출력 한도 초과·architecture/template 불일치·해시 오류를 실패로 보존한다. 임의의 다른 GGUF·1.5 파일·STQ1.25bit 파일을 이름만 바꿔 넣지 않는다. 로드 실패는 오류 기록·APK/runtime revision·기기 ABI를 먼저 확인한다. crash/OOM 시 앱의 파일을 무작정 삭제하기 전에 로그/저장 기록을 보관한다.

## 5. Google/Samsung TTS 비교

1. 기기 TTS 설정에서 Google/Samsung 엔진과 **오프라인 한국어 음성**을 사용자가 준비한다. 서비스 설치·업데이트는 Lab이 자동 수행하지 않는다. Google `com.google.android.tts`, Samsung `com.samsung.SMT`를 조회한다. Galaxy라고 두 엔진이 모두 설치됐다고 가정하지 않는다.
2. 시스템의 기본 TTS 엔진도 시험할 엔진으로 맞춘 후 Lab 음성 탭에서 같은 엔진을 선택 → **한국어 음성 조회** → 표시된 offline 화자 선택. Android 생성자 내부 fallback을 public API로 완전히 검증할 수 없으므로 package는 요청값으로 기록된다. 실제 기본 엔진/화자·목소리가 원하는 엔진인지 확인한 후 비교에 사용한다.
3. TT01–TT16에서 동일 입력·화자·rate로 **재생**, 같은 버튼으로 반복한다. 상단 중단 버튼으로 정지한다. rate=1.0을 기본 대조로 쓰고 0.75 등 느린 값은 별도 cohort다. 서로 다른 엔진의 같은 rate 숫자가 같은 초당 음절 수를 뜻하지 않는다.
4. **WAV 생성**으로 합성 시간을 비교하고 **WAV 내보내기**로 같은 문장을 blind 청취할 수 있게 저장한다. 재생 시간은 총 작업 시간, WAV는 합성 작업 시간으로 구별한다. 전자는 실제 음성 길이를 포함하므로 순수 생성 속도 비교에 섞지 않는다.
5. 받침·연음·숫자/금액/날짜·외래어·장문·느린 음성·반복 일관성을 듣고 기록한다. 자연스러움과 발음 정확도를 따로 평가한다. 엔진이 callback을 제공하지 않으면 첫 PCM은 미측정으로 둔다.

**Supertonic 3는 미구현**이다. [sherpa의 KO 예시](https://k2-fsa.github.io/sherpa/onnx/tts/all/Korean/supertonic-3-ko.html)와 int8 배포본은 조사했으나 OpenRAIL-M·선택 native 전체 고지를 해결하지 않아 버튼을 열지 않았다. 외부 Supertonic TTS APK를 별도 설치해 system engine으로 호출하는 방법과 앱에 ONNX를 내장하는 방법은 다르다. 현재 Lab은 두 지정 시스템 package만 지원하며 외부 Supertonic APK도 이번에 설치/연결하지 않았다.

Google/Samsung의 engine/voice 데이터는 Lab이 재배포하지 않는다. 내보낸 WAV는 평가 용도이며 제품 음원으로 재배포할 권리가 확인됐다는 뜻은 아니다.

## 6. 공통 corpus와 품질 기록

`model_lab/assets/corpus.json`은 기존 보고서 MT01–MT16의 의미 쌍을 양방향으로 만든 **32개**, 저장소 D13 원본 fixture에서 확인되는 **5개 입력**, 금액/날짜 보충 쌍 **4개**, 합계 **41개 번역 입력**과 **16개 TTS 문장**이다. D13 설명에 11문장이라고 적혀 있어도 원본에서 확인 못한 6개를 새로 꾸미지 않았다. 기존 QA의 실제 출력은 새 Lab 결과로 이식하지 않았다.

기준 번역은 사람이 작성한 초안이며 유일한 정답이나 모델 결과가 아니다. 품질 검수자가 허용 표현을 결정한다. 포장, 예약자 이름, 계산서, 지하철/길, 수량·원화, 날짜/시간, 존댓말, 알레르기, 부정 표현, 구어체를 포함한다. 입력 수정 시 `custom` ID와 실제 원문이 기록된다. 모델별 원문·문맥·방향을 유지한다.

기록 탭 **사람 평가 입력**에서 의미/발음 정확도와 자연스러움(1–5), 심각한 오류, 메모를 남긴다. 번역은 부정 반전·알레르기 누락·금액/시간 변조를 먼저 표시한다. TTS는 잘못된 수사·음운을 자연스러운 억양으로 상쇄하지 않는다. 평가가 없는 칸은 미평가다. 평가를 수정하면 원래 출력 파일을 덮어쓰지 않고 assessment 행을 추가한다.

## 7. 지연·메모리·열·전력

처음에는 작은 표본으로 로딩·출력·저장을 확인한다. 그다음 사용자가 승인한 실측에서 같은 입력의 cold 1회, warm 10회 정도를 수동 반복하고 충분히 식힌 상태의 반복 세션을 비교한다. 10개 표본의 p95는 사실상 최대값이므로 표본 수를 함께 보고한다. 장시간 반복·중급기 추가 검증은 후속 범위다. 이번 작업에서 자동 실행하지 않았다.

| JSON/측정값 | 해석·한계 |
| --- | --- |
| `inferenceMs` | 번역 SDK/native 호출부터 전체 결과까지. 모델 다운로드/명시적 load를 제외. ML Kit 내부 첫 요청 load는 포함될 수 있음 |
| `loadMs`, `verificationMs` | Hy load와 SHA 읽기를 분리. ML Kit 내부 load는 불투명해서 null |
| `firstTextChunkMs` | Hy wrapper가 첫 텍스트 chunk를 받은 시간. 내부 첫 token 연산과 동일하다고 보장하지 않음 |
| `nativeOperationMs`, `mode` | WAV 합성 완료 또는 재생 완료까지의 작업. `speak`/`synthesize`를 섞지 않음 |
| `onStartMs`, `firstAudioCallbackMs` | 엔진 callback 기준. 실제 speaker에서 들리는 첫 소리와 다름. `audibleFirstSoundMs`는 null |
| `audioSeconds`, `rtf` | 유효 WAV의 PCM 길이와 합성 작업 초/음성 초. 재생에는 RTF를 만들지 않음 |
| `peakObservedAppPssKiB` | 시작/약250ms 간격/종료의 **Lab 프로세스 PSS 표본 최대값**. 순간 peak를 놓칠 수 있으며 system TTS 프로세스 제외 |
| `batteryTemperatureC`, `thermalStatus` | 배터리 온도와 Android thermal state. SoC 온도 아님. 미지원/실패는 null |
| `batteryEnergyMwh`, `socTemperatureC`, `weightedScore` | 현 단계 미측정/null. 배터리 잔량 변화만으로 mWh를 추정하지 않음 |

기록 UI의 평균/p95는 **동일 입력·방향·엔진/runtime·model revision·parameters의 성공한 warm 번역**끼리만 계산한다. PC 집계기는 device/buildMode·음성/engine version·rate·mode까지 나눈다. 실패/취소·cold와 warm·장단문·기기·WAV/재생을 섞어 순위를 만들지 않는다. 콜백/표본계측과 debug 빌드 자체도 오버헤드를 더한다.

ADB 보조 계측기는 기본 실행 시 **PLAN ONLY이며 ADB 명령을 호출하지 않는다**. 후속 실기기 검증에서 serial을 확인하고 명시적으로 `-Start`를 추가해야 한다. 설치·모델 실행·음성 재생은 이 스크립트가 수행하지 않는다.

```powershell
# 저장소 루트에서. 첫 명령은 계획 출력만 한다.
& ./model_lab/tool/capture_android.ps1

# 사용자 지시 후에만 실제 60초 계측. 별도 터미널에서 앱을 수동 조작한다.
& ./model_lab/tool/capture_android.ps1 -Start -Serial ACTUAL_SERIAL -Seconds 60

# TTS 별도 process도 수집. Samsung이면 com.samsung.SMT
& ./model_lab/tool/capture_android.ps1 -Start -Serial ACTUAL_SERIAL `
    -EnginePackage com.google.android.tts -Seconds 60
```

각 표본의 `dumpsys meminfo`에서 앱 PSS/native/graphics와 TTS engine 프로세스를 따로 비교한다. shared page 때문에 단순 합을 고유 RAM이라고 부르지 않는다. `thermalservice`와 `battery` 원문도 저장한다. 더 정확한 순간 peak·첫 audible sound·소비 에너지는 Android Studio/Perfetto, 외부 녹음·전력 장비 등 별도 계측이 필요하다. `capture_android.ps1`은 이 세션에서 실행하지 않았고 구문만 검사했다.

## 8. 저장·내보내기·집계

실제 앱 전용 경로는 앱 기기 정보가 반환하는 `filesDir/model-lab`이다. 일반적으로 다음 아래에 저장되며 정상 앱의 sandbox와 분리된다.

```text
/data/user/0/com.traversation.traversation_model_lab/files/model-lab/
  results.jsonl
  models/Hy-MT2-1.8B-Q4_K_M.gguf
  models/Hy-MT2-1.8B-Q4_K_M.gguf.receipt.json
  audio/lab-<utterance-id>.wav
```

기록·출처 → **JSONL 내보내기**, 음성 → **WAV 내보내기**에서 Android 파일 선택기로 사용자 위치를 고른다. 결과는 입력/출력/오류/시각·기기·실측값/설정·manual assessment를 보관한다. malformed JSONL은 덮어쓰지 않고 오류를 낸다. 최대 2,000개 결과·16MiB 열기 제한이 있으므로 먼저 export한다. 현재 UI에 기록 초기화 기능은 없으며 새 독립 세션/앱 데이터 초기화가 필요하면 먼저 모델·기록 보존 여부를 결정한다. 이 단계에서 자동 삭제하지 않는다.

```powershell
python model_lab/tool/summarize_results.py PATH_TO_EXPORTED_RESULTS.jsonl --csv comparison.csv
python model_lab/tool/inspect_apk.py model_lab/build/app/outputs/flutter-apk/app-debug.apk
```

`summarize_results.py`는 모델·네트워크·ADB를 실행하지 않는다. 측정 없는 칸은 빈/null이며 `weightedScore`도 null이다. 사람 평가는 원본 JSONL에서 result id의 assessment 행과 결합한다. fixture 검증 결과는 실제 성능 파일로 사용하지 않는다. `model_lab/results/`와 모델 가중치는 Git에서 제외했다.

## 9. 출시 후보 채택 전 확인

- [ ] 원하는 실제 기기의 ABI/OS/RAM/SoC·가용 저장 공간 기록
- [ ] APK SHA/runtime/model pin, 엔진·음성 팩 버전, 조건·고지 확인
- [ ] ML Kit 언어팩 준비 후 offline 동작과 D13 5개+공통 입력의 실제 의미 확인
- [ ] Hy 파일 bytes/SHA→실제 load→양방향 결과→중단/해제/재실행 확인
- [ ] 동일 입력의 cold/warm, 실패/취소를 구분하고 원본 JSONL export
- [ ] TTS 기본 엔진/fallback scope·offline 화자·속도 확인, 발음과 자연스러움 별도 평가
- [ ] WAV/첫 PCM callback/null 동작·중지·반복·내보내기 확인
- [ ] 앱/TTS 별도 PSS·baseline/표본 최대/해제 후·열 상태 수집
- [ ] 긴 반복 안정성과 실제 소비 전력, 중급기 한 대 이상은 후속 검증
- [ ] 조건부 후보의 추가 권리·native audit 완료 전 다운로드/실행 gate 유지
- [ ] 채택할 때만 정식 interface wrapper 및 release용 크기/성능 검증. 현재 Lab 결과로 정상 기능을 자동 교체하지 않음

권리 gate를 먼저 적용한 뒤, 번역 품질35/용량·RAM30/속도·열15/권리10/통합10, TTS 발음30/용량·RAM25/속도·열15/권리15/통합15를 사용한다. 같은 품질이면 더 작고 덜 뜨겁고 유지가 쉬운 후보를 택한다. 측정/평가가 빠진 상태에서 임의 점수나 최종 순위를 생성하지 않는다.
