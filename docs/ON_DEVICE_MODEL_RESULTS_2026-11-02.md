# Traversation Model Lab 실제 Android 결과 — 2026-11-02

> 보관 기록: 이 문서가 링크하는 `model_lab/`·`translation-lab/` 실험 코드는 2026-11-05 정리에서 제거했다. 실측 결과는 `model_lab/verification/`에 있고, 코드는 커밋 `9e98fe3`에서 볼 수 있다.

이 문서는 공개 자료의 성능 추정과 구별되는 **이번 Galaxy 실행 기록**이다. 정식 Traversation은 변경하지 않았다. 품질 점수와 가중 종합 순위는 사람 검토 전까지 비워 둔다.

**ML Kit·Mozilla·Hy-MT2·TranslateGemma 모두 공통41입력 전체와 동일 입력5회 반복을 성공했다. Google·Supertonic3도 공통16입력 전체+5회 반복 WAV 생성에 성공했다.** Samsung은 private engine 접근 거부로 실패했고 Google 대체 음성을 Samsung으로 기록하지 않았다. 실제299개 journal 행(초기 실패·취소 포함),36개 SHA 검증 WAV와 검토용 CSV를 보존했다.

## 기기와 재현 조건

- SM-S938N / Samsung / Android16 / SDK36 / SM8750 / arm64-v8a. 총 RAM **11,654,467,584B (10.85GiB)**. 처음 확인한 /data 여유 약315.54GB.
- Model Lab **0.2.0+2 debug**, Flutter3.47.9 / Dart3.13.7. 공통 실험 APK **167,282,088B**, SHA-256 `1e313ad9deff6a6f5da17f3b9aa59fc9d4919a10a0e4103ce31a6b3cd1691e3b`. [공통 실험 APK 설치 증거](../model_lab/verification/benchmark-installed-apk-proof.json).
- 실험 후 기록 화면 집계가 기기·앱 버전·buildMode·warmScope까지 구분하도록 보완한 최종 APK는 **167,282,033B**, SHA `47c9421273ed7e6c4d0155b58e6e06e4caddbbc37c8a750933204e8202465275`다. 최종 APK도 Lab에 설치·실행하고 [해시 일치](../model_lab/verification/installed-apk-proof.json)를 확인했다. 추론 코드·모델·native library 해시는 공통 실험 APK와 동일하며 위41/16 전체 성능 표본은 명시한 실험 APK의 결과다.
- 기존 승인 USB 기기에서 Lab만 install-r했다. 앱 데이터·다른 앱을 삭제하지 않았다. 모델은 한 번에 하나씩 로드하고 해제했다. 화면은 Lab 창에만 keep-screen-on을 적용했다. 전역 화면 시간 설정은 바꾸지 않았다.
- 초기 대표 번역5–10개(TranslateGemma8개), 음성5개를 확인한 뒤 전체 입력을 실행했다. 전체 번역은 동일한41입력, TTS는 동일한16입력이다. 같은 첫 입력을5회 추가 반복했다.
- 전체 공통 입력은 Wi-Fi/mobile-data를 끈 뒤 **Active default network: none**을 확인하여 실행했고 세션 finally에서 원래 값1/1로 복원했다. 앱의 `offlineVerified:null`은 보존하고 [외부 세션 증거](../model_lab/verification/device-sessions-2026-11-02.json)의 row ID와 연결한다. 최신 native snapshot의 activeNetworkPresent도 별도로 기록된다.
- USB 전원 연결·배터리100% 상태에서 앞선 다운로드·시험 이후 같은 프로세스로 순차 실행했다. 실내 온도·화면 밝기·정확한 배터리 전력은 통제하지 않았다. 모델 선택 시 해제하지만 OS 파일 캐시·SDK/시스템 엔진 캐시는 초기화하지 않는다. SHA 검사도 파일 캐시를 데우므로 **OS disk-cold benchmark가 아니다**.
- 오류/초기0.1.0 기록도 journal에 보존한다. 아래 전체 비교는 같은0.2.0 APK의 완료된 full 세션만 사용한다. `warm`은 같은 client/model에서 앞선 요청이 있었다는 뜻이며 동일 입력의 캐시 hit를 보장하지 않는다.

## 아이콘과 실제 통합

청록색 배경·단일 말풍선·교환 화살표를 직접 벡터로 제작했다. [1024원본/SVG/preview](../model_lab/design/launcher/README.md), adaptive/round/monochrome와48/72/96/144/192 mipmap을 적용했다. 작은 크기·round/themed mask를 확인하고 manifest와 APK 리소스 참조를 검사했다. 아이콘 전용 커밋은 **0d9bab3**다.

Hy-MT2와 TranslateGemma는 **llamadart0.17.4 / native v0.8.0-1 / llama.cpp8642541b255bfb5dc39cd351a178be09013a55d6**의 ARM64 CPU를 사용한다. GPU/NPU 사용을 주장하지 않는다. context2048 / threads4 / mmap / max256 / seed42. Hy는 공식 instruction과 sampler(temp.7/topK20/topP.6/penalty1.05), TranslateGemma는 전용 embedded template와 source_lang_code/target_lang_code·raw text·greedy를 사용한다. system/history를 추가하지 않는다. architecture와 template SHA를 실제 load에서 기록했다.

Mozilla는 공식 **Release Android base-memory en-ko/ko-en** 파일과 공식 **WASM3.0/v0.6.0**을 기존 Android WebView에서 실행한다. WebView156.0.8078.47. 외부 네트워크를 막은 appassets origin에서 로컬 파일만 제공하며 inference/tokenizer를 새로 구현하지 않았다. 한 방향씩 로드한다. [manifest](../model_lab/assets/mozilla-bundle.json)에 source/glue revision·compressed/expanded 크기·SHA·immutable GCS generation을 기록했다.

선행 NDK 시도는 Windows의 CMake3.22/3.31.10이 compiler 식별 후 fail-fast(-1073740791)하여 중단했다. [JNI prototype](../model_lab/native/bergamot/README.md)은 Gradle/APK에 연결되지 않았으며 현재 추론 경로가 아니다. 성공 증거는 WASM의 실제 Android 출력이다.

Supertonic3는 **sherpa_onnx2.0.1**, 실제 native git `af2d8d81dbfa61c4cea4c568da78f3982edca005`, CPU2threads/steps8/lang ko,10화자를 사용한다. 별도 persistent isolate가 공식 FFI 포인터를 소유한다. 모델 생성·WAV·MediaPlayer 재생·중지·화자·속도 경로를 제공한다. reference voice 업로드나 cloning은 없다.

## 저장 공간과 추가 runtime

MB/GB는10진, MiB/GiB는2진. 모델 파일과 프로세스 RAM, APK 크기를 서로 대신 쓰지 않는다.

| 대상 | 다운로드 | 모델 설치 | 별도 runtime/주의 |
| --- | ---: | ---: | --- |
| ML Kit | KO/EN 팩 실제 합 미측정 | SDK 관리·공유 여부 불투명 | APK libtranslate_jni 포함, 팩은 별도 |
| Mozilla | **80,326,631B** | **110,972,091B** | 이 중 압축 model/lex/vocab75,265,938B. 공식 WASM4,960,506B + glue 포함. 시스템 WebView 설치량은 별도 |
| Hy-MT2 Q4_K_M | **1,133,080,448B** | 같은 파일+작은 receipt | 아래 llama12.86MB를 TranslateGemma와 공유 |
| TranslateGemma Q4_K_M | **2,489,909,760B** | 같은 파일+작은 receipt | GGUF에 tokenizer/template 포함, 별도 vision 사용 안 함 |
| Google/Samsung | Lab이 엔진·voice를 재배포하지 않음 | 기존 설치 팩 크기 미측정 | Google TTS 별도 service process, Samsung 접근 차단 |
| Supertonic3 INT8 | **145,295,768B** | **145,295,768B** + receipt | sherpa/ORT native27,176,792B 별도 |

APK 내 llama/ggml/mtmd7개 .so 합 **12,863,440B**, sherpa/ORT3개 .so 합 **27,176,792B**다. 이 값은 uncompressed APK entry 크기이며 최종 APK 전체167.28MB와 중복해서 더하지 않는다. Flutter debug kernel·validation layer도 포함하므로 정식 앱 release 증가분으로 옮길 수 없다. 현재 정식 앱에 추가된 모델/runtime은0B다. [APK 상세](../model_lab/verification/apk-inspection.json), [ELF 의존성](../model_lab/verification/native-dependencies.txt).

Supertonic의 공식 sherpa 압축본은128,774,318B/SHA `82fa96f91c4ef8abaae3a14a3f4153facf88bed821d1f7331cec2700f432c427`. 이를 실제 받아7개 mirror 파일이 모두 byte-identical임을 확인했다. [대조 증거](../model_lab/verification/supertonic-canonical-comparison.json). 압축본과 직접7파일 전송 크기를 구별한다. [안내 페이지](https://k2-fsa.github.io/sherpa/onnx/tts/all/Korean/supertonic-3-ko.html)는24kHz라고 설명하지만 **canonical tts.json의 ae.sample_rate, native API, 실제 WAV 헤더는44100Hz**였다. 초기24kHz 기대 검증 실패도 실패 journal로 보존하고 실제 설정으로 정정했다.

## 번역 시간과 메모리

| 모델 | 첫 번역 ms | 같은 입력 warm5회 평균 / p95 ms | 관측 최대 앱 PSS MiB | 해제 후 앱 PSS MiB | 실제 load / SHA 검사 ms |
| --- | ---: | ---: | ---: | ---: | --- |
| mlkit | 172.2 | 54.9 / 65.8 | 537.6 | 463.7 | 미측정 / 미측정 |
| mozilla | 232.7 | 21.1 / 26.1 | 517.0 | 498.3 | 415.4/280.1 / 1110.6/1022.9 |
| hy-mt2-q4 | 1685.8 | 1580.0 / 1592.2 | 2246.2 | 559.2 | 2196.8 / 11714.3 |
| translategemma | 7628.6 | 7350.0 / 8172.9 | 4266.8 | 447.6 | 9502.0 / 52905.2 |

Mozilla load/SHA 각각의 두 수치는 en-ko와ko-en 순서다. 상세한 정밀값과 표본 수는 [전체 실측 집계](../model_lab/verification/full-run-metrics-2026-11-02.json)에 있다.

| 모델 | 앱이 읽은 배터리 broadcast 온도 °C | thermal status |
| --- | ---: | --- |
| mlkit | 37.4–37.4 | 1 |
| mozilla | 37.4–37.4 | 1 |
| hy-mt2-q4 | 37.4–37.4 | 1 |
| translategemma | 37.4–38.9 | 1,2 |
| google-tts | 40.1–40.1 | 2 |
| supertonic3 | 40.1–40.1 | 2 |

Android thermal status1은LIGHT,2는MODERATE 단계다([공식 API](https://developer.android.com/reference/android/os/PowerManager#THERMAL_STATUS_MODERATE)). TranslateGemma 구간에1→2가 관측됐고 후속 TTS는2인 상태에서 실행됐다. 배터리 broadcast는 갱신이 지연될 수 있다. 별도 BatteryService current 읽기는 전체 비교 후39.9°C/USB전원/100%/max charging current0을 반환했다([시점 증거](../model_lab/verification/battery-service-point.json)). 이 값은 SoC 온도나 모델별 발열 증가량이 아니다. 세션 간 충분한 냉각·통제 시험 없이 발열 순위를 만들지 않는다.

첫/반복 지연은 모두 같은 `MT01-en-ko` 입력이다. 반복 평균/p95는 warm5회만 사용하며 p95는 nearest-rank의 최대 표본이다. n=5로 안정적인 꼬리 지연을 추정할 수는 없다. 길이가 다른41문장의 전체 평균으로 순위를 만들지 않았다. load와 SHA 검사도 별도이며 ML Kit 내부 load는 공개 API로 측정하지 못했다.

PSS는250ms 앱 표본의 관측 최대이며 순간 peak/RSS가 아니다. 해제 후에도 Flutter·라이브러리·OS 캐시가 남는다. Mozilla와 시스템 TTS는 별도 process를 제외한 앱 PSS만으로 총 RAM을 주장하지 않는다.

Mozilla EN→KO 실행 중 ServiceRecord의 Lab package와 client AppBindRecord로 renderer를 특정했다. 한 시점의 앱515,674KiB + 해당 renderer366,853KiB = **882,527KiB (861.84MiB)**였다. 이는 다른 앱의 WebView를 합친 값이 아니며 전체 실행의 peak도 아니다. WASM linear heap345,112,576B는 별도의 할당 지표로 PSS/RSS에 더하지 않는다.

## 실제 번역문과 검토 초점

| 입력 | 원문 | ML Kit | Mozilla | Hy-MT2 | TranslateGemma |
| --- | --- | --- | --- | --- | --- |
| D13-TR01 | Could I get this to go please? | 제발 가려고 할 수 있을까요? | 내가 갈 수 있을까? | 이걸 받아갈 수 있을까요? | 포장해서 가져가도 될까요? |
| D13-TR02 | I have a reservation under Kim. | 나는 kim 밑에서 예약이있다. | 김씨 밑에 예약이 있습니다. | 나는 킴의 예약을 가지고 있어요. | 저는 김이라는 이름으로 예약이 되어 있습니다. |
| MT03-en-ko | Could I have the bill, please? | 법안을 가질 수 있을까요? | 내가 청구서를 가질 수 있을까, 제발? | 영수증을 주실 수 있나요? | 영수증을 받을 수 있을까요? |
| MT08-en-ko | I have a severe shellfish allergy. Please do not use the same pan. | 나는 심한 조개 알레르기가 있습니다. 같은 팬을 사용하지 마십시오. | 나는 심한 조개 알레르기가 있습니다. 같은 팬을 사용하지 마십시오. | 저는 조개류 알레르기가 심합니다. 같은 팬을 사용하지 마세요. | 저는 조개류 알레르기가 심합니다. 동일한 팬을 사용하지 마주세요. |
| SUP01-en-ko | The total is 18,500 won for two people, not 18,500 won each. | 총 총 18,500 원은 각각 18,500 원이 아니라 18,500 원입니다. | 총 18,500 원은 각각 18,500 승이 아니라 2 명입니다. | 총액은 18,500원으로, 두 사람에게 주는 금액입니다. 각자 18,500원이 아닙니다. | 총 금액은 2인 기준 18,500원이며, 1인당 18,500원이 아닙니다. |
| SUP02-ko-en | 예약은 11월 2일이 아니라 11월 3일 오후 6시 30분이에요. | The reservation is not November 2, but November 3 at 6:30 pm. | Reservations are made on November 3rd, not November 2nd, at 6:30pm. | The reservation is not on November 2nd, but at 6:30 p.m. on November 3rd. | The reservation is for November 3rd at 6:30 PM, not November 2nd. |

원문·기준 초안·4모델 실제 출력·row ID·지연을 모두 [41입력 비교 CSV](../model_lab/verification/translation-comparison-2026-11-02.csv)에 제공한다. 기준 초안은 연구자가 준비한 문장으로 새 모델 출력이 아니다. CSV의 reviewer/meaningScore/criticalError/notes는 비워 두었다.

ML Kit의 포장 요청을 ‘가려고’, 예약 명의를 ‘밑에서’, 식당 bill을 ‘법안’으로 옮긴 문제는 이번에도 재현됐다. Mozilla도 to-go/under-Kim과 금액 문장에서 의미 검토가 필요하다. 특히 **SUP01의 ‘두 사람 합계18,500원, 각자18,500원이 아님’**은 금액/수량을 확인해야 한다. 빠르고 작은 모델도 이 오류가 허용되는지 먼저 판단해야 한다. Hy/TranslateGemma도 이름·청구서/영수증 차이·알레르기·부정·날짜·숫자를 전수 검토해야 하며 실행 성공을 품질 합격으로 세지 않는다.

## TTS 실제 결과와 청취 자료

| 엔진 / 기본 화자 | 첫 TT01 WAV 작업 ms | 같은 입력 warm5회 평균 / p95 ms | 첫 PCM 콜백 ms | 첫 WAV 길이초 / RTF | 관측 최대 앱 PSS MiB / 해제 후 |
| --- | ---: | ---: | ---: | ---: | ---: |
| google-tts / ko-KR-language | 345.7 | 15.1 / 17.3 | 252.4 | 2.271 / 0.152 | 452.7 / 412.0 |
| supertonic3 / speaker-0 | 1512.1 | 1301.8 / 1428.9 | 1509.0 | 2.899 / 0.522 | 710.0 / 471.7 |

Google의 동일 문장 재요청에는 엔진 내부 오디오/모델 캐시 효과가 포함될 수 있다. 위15ms를 새 텍스트의 순수 신경망 합성 지연으로 해석하지 않는다. 준비 시간은 Google1,386.5ms, Supertonic actual load788.7ms + SHA검사3,143.0ms였다. 첫 PCM은 실제 청취 지연이 아니다.

Google 전체 비교 종료 직전 앱460,409KiB + Google TTS service154,314KiB = 600.3MiB인 관측 시점이 있었다. service는 다른 앱도 공유할 수 있고 이 합은 peak/독점 모델 증가분이 아니다. 해제 후 service88,766KiB로 관측됐으며 OS 캐시 process를 강제 종료하지 않았다.

추가 기능 probe에서 Google 기본 화자의rate0.75·대체 offline 화자·실제 재생, Supertonic speaker-0의rate0.75·speaker-1·실제 재생을 확인했다. 장문 Supertonic 재생 중 Android AudioPlaybackConfiguration에 Lab MediaPlayer started/44100Hz가 나타난 뒤 Stop으로 `cancelled / Audio playback stopped`가 기록됐다. 합성 실패가 아니라 의도한 정지다. 공통 비교 조건과 다른 화자/속도/재생은 위 지연 평균에서 제외했다.

[Google TT01 기본](../model_lab/results/2026-11-02-device/audio/google-tts-TT01-ko-KR-language-1.0.wav) · [Supertonic TT01 기본](../model_lab/results/2026-11-02-device/audio/supertonic3-TT01-speaker-0-1.0.wav) · [Google 느린 속도](../model_lab/results/2026-11-02-device/audio/google-tts-TT01-ko-KR-language-0.75.wav) · [Supertonic 느린 속도](../model_lab/results/2026-11-02-device/audio/supertonic3-TT01-speaker-0-0.75.wav)

Google은5개 설치된 KO offline voice를 조회했고 공통 비교 기본값은 `ko-KR-language`다. 엔진 버전은 `googletts.google-speech-apk_20260928.02_p1.1007389991`. public default와 Google offline voice IDs로 확인한 범위를 기록한다. 현재 Android의 system-session 경로는 Context.bindService hook을 우회하므로 **공개 API로 Binder identity를 직접 얻었다고 주장하지 않는다**.

Samsung `com.samsung.SMT`는 설치돼 있지만 장치 로그에 Lab은 private engine에 bind할 수 없다는 거부와 Google로의 대체 연결이 나타났다. 실제 Google voice IDs까지 반환됐으므로 이를 차단했다. **Samsung WAV·발음·속도 점수는 없다.** 설치 여부, 이용 권리, 이번 기기의 호출 성공을 구별하며 private API/reflection으로 우회하지 않았다.

첫 PCM callback 지연은 사람이 들은 첫 소리가 아니다. Supertonic callback은 모델 특성상 생성 끝에 가깝고 streaming 첫 소리로 해석하지 않는다. `nativeOperationMs`는 WAV 생성 작업이며 재생 총시간과 분리한다. RTF는 실제 생성 작업초/실제 WAV초로 계산한다. 성별·자연스러움·학습 적합성은 청취 없이 판정하지 않는다.

실제 WAV의 sample rate/channels/frames/길이/bytes/SHA를 [음성 인덱스](../model_lab/verification/audio-index-2026-11-02.json)에 보존했다. Google은24kHz, Supertonic은44.1kHz이며 모두 mono/16bit PCM으로 파일 헤더를 확인했다. 파일은 Git 가중치/대형 바이너리를 늘리지 않도록 로컬 `model_lab/results/2026-11-02-device/audio/`에 두었다. 동일 TT01/TT05/TT08부터 비교하고 느린 속도·화자 변형도 별도 조건으로 평가한다. 앱 기록 탭에서도 발음·자연스러움·중대 오류를 수동 입력할 수 있다.

## 라이선스와 제품 도입 범위

- Hy-MT2 공식 pin의 [Apache2.0 원문](https://huggingface.co/tencent/Hy-MT2-1.8B-GGUF/blob/a0c709d9fac510f2c807aa3af52872340dc37a4a/LICENSE.txt), llama/MIT·vendor 고지를 확인했다. HY-MT1.5의 한국 제외 계약을2에 적용하지 않는다. ML Kit/Google 시스템 TTS와 함께 현재 PASS 범위의 후보지만 품질 승인과는 별개다.
- Mozilla는 MPL2.0 원문·공식 source/glue revision·우리 bridge 전체 소스 경로를 앱에 제공한다. covered source와 선택 binary의 전체 third-party 고지 검토가 남아 **개인 연구 CONDITIONAL**이다. 앱 전체가 자동 MPL로 바뀐다는 뜻이 아니다.
- TranslateGemma는 사용자가 Gemma 접근 조건 동의 완료와 실험 승인을 확인했다. 공개 제3자 Q4에도 [원본 Gemma 약관](https://ai.google.dev/gemma/terms)·[금지 용도 정책](https://ai.google.dev/gemma/prohibited_use_policy)이 적용된다. 원문·필수 Notice를 앱에 포함했고 **개인 연구 CONDITIONAL**로 두었다. gated 원본 파일을 우회하지 않았다.
- Supertonic 가중치는 [OpenRAIL-M](https://huggingface.co/Supertone/supertonic-3/blob/3cadd1ee6394adea1bd021217a0e650ede09a323/LICENSE)이다. mirror MIT 파일은 이를 덮어쓰지 않는다. AI 합성음을 표시하며 사용 제한을 준수해야 한다. [sherpa native 소스 Apache2.0](https://github.com/k2-fsa/sherpa-onnx/blob/af2d8d81dbfa61c4cea4c568da78f3982edca005/LICENSE)와 [ORT1.28.2 MIT](https://github.com/microsoft/onnxruntime/blob/v1.28.2/LICENSE)를 구별한다. ELF에서 확인한 직접 의존성만으로 전체 static vendor SBOM이 완료된 것은 아니므로 **개인 연구 CONDITIONAL**이다.
- BLOCKED/UNKNOWN과 다른 미구현 후보는 계속 비활성이다. 이번23후보 전체 권리표는 [호환성 문서](ON_DEVICE_MODEL_COMPATIBILITY.md), 조건과 원문은 앱 라이선스 화면에 있다. 연구 실행 허용을 제품용 배포 승인으로 확대하지 않는다.

## 한계와 다음 검토

의미/발음·자연스러움·학습 적합성의 사람 점수, 정확한 peak RAM/SoC 온도/mWh/들리는 첫 소리, 장시간·다른 기기·release 성능은 미측정이다. 화면·충전·선행 시험·파일 캐시를 통제한 교차 반복 시험이 아니므로 배터리 온도와 속도 차이를 모델 단독 원인으로 해석하지 않는다. 가중치35/30/15/10/10 및30/25/15/15/15는 보존하되 미측정 항목을0이나 임의 점수로 채우지 않는다.

우선 사용자가 CSV의 여행 의도·예약 명의·식당 bill·금액·알레르기·부정문을 검수하고 같은 문장의 Google/Supertonic WAV를 들어야 한다. 그 결과로 허용 가능한 품질을 정한 다음 저장량·실제 총 메모리·지연을 비교한다. Samsung의 외부 앱 호출 허용 경로와 MPL/native 배포 의무는 별도 후속 기술·권리 검토다. 현재 데이터를 종합 우승 모델 선정으로 포장하지 않는다.

## 검증과 Git

직접 Dart 정적 분석0진단, 변경 범위12개 테스트+번역 어댑터2개 테스트 통과, ARM64 debug APK 빌드와 실제 installed SHA 일치, ZIP ABI/가중치 미포함·ELF 의존성·Python 도구 구문 검사를 확인했다. `flutter analyze`의 Unicode 경로 LSP 오류는 직접 Dart analyzer로 대체했고 성공으로 보고하지 않았다. 전체 production 테스트·Playwright E2E는 실행하지 않았다.

원시 JSONL은 [실제 journal](../model_lab/verification/device-results-2026-11-02.jsonl), 오프라인/해제 근거는 [세션 기록](../model_lab/verification/device-sessions-2026-11-02.json), 같은 조건별 집계는 `tool/summarize_results.py`로 재현한다. VM 인증 URL·raw serial·다른 앱 process 목록·가중치·WAV는 Git에 넣지 않았다.

아이콘 **0d9bab3**, 모델 통합 **733116c**, 실측·문서 별도 로컬 체크포인트. 기존 사용자 dirty diff SHA `7030EE15013F5EEA5D610E8EDB8817225DE41D24DED28F07711AC47262ACEECD` 일치 확인. 정식 앱·서버·다른 프로젝트 변경 없음, reset/clean/stash/rebase/push 없음.

마지막 [정리 상태](../model_lab/verification/device-cleanup-state.json)에서 모델 리소스 해제,299개 기록 보존, Wi-Fi/mobile-data1/1 복원, 최종 앱 PSS414,203KiB를 확인했다. 홈 화면으로 전환하여 Lab 창의 keep-screen-on이 화면을 계속 켜 두지 않게 했고, 마지막으로 만든 VM forward만 제거했다. 다운로드 모델과 WAV는 사용자가 재검토할 수 있게 폰과 PC에 보존했다.
