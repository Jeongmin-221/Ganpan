# Traversation 온디바이스 모델 도입 가능성

> 보관 기록: 이 문서가 링크하는 `model_lab/`·`translation-lab/` 실험 코드는 2026-11-05 정리에서 제거했다. 실측 결과는 `model_lab/verification/`에 있고, 코드는 커밋 `9e98fe3`에서 볼 수 있다.

확인일 **2026-11-02 KST**. [기존 조사](TRANSLATION_TTS_MODEL_RESEARCH.md)의 11개 번역 / 12개 TTS를 재검토한 뒤 독립 Model Lab의 실제 Android 실행을 진행했다. **현재의 실행 수치·출력·오류는 [실기기 결과 보고서](ON_DEVICE_MODEL_RESULTS_2026-11-02.md)가 기준**이다. APK 빌드와 실제 추론을 구별하며 청취·장시간 시험·제품 승인까지 완료했다고 보지 않는다.

## 0. 실기기 통합 이후의 현재 상태

SM-S938N / Android16 / SM8750 / arm64-v8a / RAM11,654,467,584B. 기존 승인 USB 기기에서 Lab만 설치했다. 모델은 동시에 올리지 않고 해제 후 다음 모델을 실행했다.

| 대상 | 실제 실행 경로·결과 | 다운로드 / 모델 설치 | 현재 권리 범위 |
| --- | --- | --- | --- |
| ML Kit | 양방향·오프라인 SDK 번역 성공, D13 포장/예약/계산서 오역 재현 | KO/EN 팩 SDK 관리, 실제 팩 합 미측정 | PASS, SDK/출처·개인정보 조건 유지 |
| Hy-MT2 | 공식 pinned Q4, llama.cpp CPU 실제 load·양방향·오프라인 reload·해제 성공 | 1,133,080,448B / 같은 크기+receipt | PASS, Apache2.0 + MIT/vendor 고지. 품질 합격과 별개 |
| Mozilla | 공식 Android base-memory + 공식 WASM3.0/v0.6.0을 로컬 WebView CPU에서 실행, 양방향·오프라인 성공 | 전체80,326,631B / 110,972,091B | CONDITIONAL 개인 연구. MPL 원문·covered source/bridge 제공 경로 포함, 출시용 전체 고지 검토 필요 |
| TranslateGemma | 동의 완료 후 pinned 제3자 Q4·전용 template로 실제 load·양방향·오프라인41문장·해제 성공 | 2,489,909,760B / 같은 크기+receipt | CONDITIONAL 개인 연구. Gemma 계약·금지 용도 정책·Notice 적용 |
| Google TTS | 실제 offline KO voice·WAV 생성. 공개 default/voice ID 근거와 Binder 확인 한계를 기록 | Lab에 엔진·팩 재배포 없음, 설치 팩 용량 미측정 | PASS 설치 서비스 호출 범위. 음원 제품 재배포 권리 별도 |
| Samsung TTS | 설치 확인. private engine 접근 거부와 Google 대체 연결을 발견하여 차단, Samsung 합성 성공으로 세지 않음 | 재배포 없음 | 서비스 호출의 권리와 이 기기의 접근 실패를 구별 |
| Supertonic3 | sherpa_onnx2.0.1 ARM64 CPU 내장, 실제 load·44.1kHz WAV 성공 | 직접7파일145,295,768B / 같은 크기. native 별도27.18MB | CONDITIONAL 개인 연구. 원본 OpenRAIL-M과 Apache/MIT runtime 권리를 구별, native 전체 제품 audit 미완료 |

Mozilla native NDK 경로는 이 Windows 환경의 CMake가 compiler 식별 후 fail-fast(-1073740791)하여 채택하지 않았다. 엔진을 재작성하지 않고 공식 WASM을 최소 Platform Channel/WebView bridge로 연결했다. WebView156.0.8078.47에서 실제 동작했고 renderer 메모리는 앱 PSS와 별도다. [bundle pin](../model_lab/assets/mozilla-bundle.json)에 공식 source/glue revision·파일 SHA를 보존했다.

Supertonic의 maintainer mirror7파일은 공식 sherpa 배포 압축본 SHA `82fa96f91c4ef8abaae3a14a3f4153facf88bed821d1f7331cec2700f432c427`을 받아 모두 byte-identical임을 확인했다. 압축본128,774,318B와 직접 다운로드145,295,768B는 서로 다른 전송 형식이다. 안내 페이지24kHz와 달리 **canonical tts.json과 실제 native/WAV는44100Hz**이다. mirror의 MIT 파일로 원본 가중치 OpenRAIL-M을 덮어쓰지 않는다.

`CONDITIONAL` 전체를 활성화하지 않는다. catalog의 명시적 `researchOnly:true`와 구현이 모두 있는 Mozilla·TranslateGemma·Supertonic만 개인 실험을 허용하고 다운로드 전 해당 조건을 확인한다. BLOCKED/UNKNOWN 및 나머지 미구현 후보는 비활성이다. 정식 Traversation의 기본 엔진·의존성은 바꾸지 않았다.

**아래 1절 이후는 초기 체크포인트 f543b0f 당시의 23개 후보 검토 기록이다.** 그 안의 NOT RUN·미구현·추정 RAM·구형 APK 크기는 당시 상태이며 위 현재 상태와 실기기 보고서로 갱신된다. 변경하지 않은 후보의 계약 검토 근거로 보존한다.

## 1. 판정과 증거 수준

| 표시 | 뜻 |
| --- | --- |
| PASS | 아래 명시한 범위와 고지 조건으로 도입 가능. 무조건적인 재배포 허가나 품질 합격을 뜻하지 않음 |
| CONDITIONAL | 선택할 바이너리·추가 데이터·계약 조건 중 미해결 사항 있음. 현재 코드의 실행/다운로드 대상에서 제외 |
| BLOCKED | 현재 상업 도입 불가. 연구·개인 이용도 별도 약관을 따라야 함 |
| UNKNOWN | 충분한 권리 근거 없음. PASS로 보정하지 않음. 이번 23개 항목은 알려진 제한/미해결 조건을 이유로 위 세 상태로 분류 |
| 코드 준비 | 실제 호출 구현은 있으나 해당 모델을 이번 작업에서 로드·실행하지 않음 |
| 코드 연결·컴파일 | 플랫폼 호출 경로와 APK 컴파일 확인. 휴대폰 출력 검증과 별개 |
| 미구현 | 선택 UI/출처만 제공. 실행 버튼 비활성, 더미·서버 대체 응답 없음 |

`assets/catalog.json`에 상태·이유를, `assets/revalidation.json`에 공개 HF revision/파일 메타데이터와 Mozilla registry를 보관했다. 재확인 스크립트는 가중치를 받거나 승인 pin을 갱신하지 않는다. 라이선스 tag만으로 결론을 내리지 않고 연결한 원문·모델 카드를 함께 확인했다.

공식 Android SDK, 제작자의 Android 시연, 저장소의 과거 실기기 결과, 이번 코드/빌드 검증을 구분한다. 이전 D13 기록의 기기는 **SM-S938N / Android 16**이며, 현재 연결·실제 SoC/RAM은 확인하지 않았다. 시작한 Lab이 해당 기기의 Build/ABI/총 RAM을 기록한다. 칩에 NPU가 있다는 이유로 이 실험이 NPU를 사용한다고 표시하지 않는다.

## 2. 번역 11개 재검토

MB/GB는 10진, MiB/GiB는 2진. 아래 ‘원본’은 선택한 본체 파일이며 저장소의 중복 형식을 모두 합친 크기가 아니다. `?`는 미확정이며 0 bytes가 아니다. RAM 범위는 기존 보고서의 **계획 예산 추정**을 유지한 것으로 Android 실측이 아니다. 토크나이저·사전·런타임을 포함한 전체가 확정되지 않은 후보는 총 설치량을 제시하지 않는다.

| 후보·형태 | 파일·추가 다운로드 / 설치 | 실행 RAM | Android 근거·현재 상태 | 라이선스·남은 일 |
| --- | --- | --- | --- | --- |
| Google ML Kit, SDK | 공식 언어팩 약 30MB 안내. 실제 KO/EN 팩 합·공유 여부·설치량은 기기에서 확인. APK에 팩 없음 | 공개 고정 수치 없음 | 공식 Android API; 기존 D13 네이티브 실행 기록. 이번 Lab SDK 연결·컴파일, 실기기 미실행 | **PASS**, [SDK 약관](https://developers.google.com/ml-kit/terms), [번역 조건](https://developers.google.com/ml-kit/language/translation/translation-terms?hl=en), [출처 표시](https://docs.cloud.google.com/translate/attribution). 모델 추출·재배포 방식 아님 |
| TranslateGemma 4B, 번역 LLM | BF16 **8,600,277,880 B**; 제3자 Q4_K_M **2,489,909,760 B**. GGUF tokenizer/template 포함 여부를 파일별 검증해야 함. 전체 설치 ? | Q4 추정 3–5GiB | llama.cpp ARM64 경로는 있으나 이 gated 원본 템플릿·Q4를 Android에서 미검증; **미구현** | **CONDITIONAL**, [Gemma 계약](https://ai.google.dev/gemma/terms), [원본](https://huggingface.co/google/translategemma-4b-it), [Q4 저장소](https://huggingface.co/mradermacher/translategemma-4b-it-GGUF). 계약 동의·고지·변환 출처·템플릿 확인 필요 |
| HyperCLOVA X SEED Text Instruct 1.5B, 범용 LLM | BF16 **3,171,119,736 B**. 승인한 Q4 없음. 약 0.79GB는 산술 하한으로 다운로드 파일이 아님. tokenizer/config 추가 | Q4 추정 1.3–2.5GiB | Llama 계열 변환 가능성; 정확한 Android 파일·native 조합 미확정; **미구현** | **CONDITIONAL**, [NAVER LICENSE](https://huggingface.co/naver-hyperclovax/HyperCLOVAX-SEED-Text-Instruct-1.5B/blob/main/LICENSE)의 MAU 및 NAVER 경쟁 서비스 조건 검토. MIT로 취급 금지 |
| NLLB distilled 600M, encoder-decoder | 원본 **2,460,457,927 B**. INT8 약 0.6GB는 가중치 산술치; sentencepiece·encoder/decoder·runtime 합 ? | INT8 추정 1–2GiB | ONNX/CT2 변환·Android native audit 필요; **미구현** | **BLOCKED**, [CC BY-NC 4.0](https://huggingface.co/facebook/nllb-200-distilled-600M). 상업 후보 제외 |
| M2M100 418M, encoder-decoder | 원본 **1,935,796,948 B**. INT8 약 0.42GB 산술치, 변환 파일·sentencepiece·native 추가 | INT8 추정 0.8–1.8GiB | 데스크톱 ORT/CT2 성공만으로 Android 승인하지 않음; **미구현** | **CONDITIONAL**, [MIT 가중치](https://huggingface.co/facebook/m2m100_418M). 선택할 변환/runtime/tokenizer 전체 고지 미완료 |
| OPUS-MT tc-big EN→KO, Marian | **418,346,322 B**. INT8 약 209MB 추정, source/target SPM·vocab·config 추가. 양방향은 아래 모델도 필요 | 한 방향 추정 0.4–1GiB | Android encoder/decoder 및 변환 bundle 미선정; **미구현** | **CONDITIONAL**, [CC BY 4.0](https://huggingface.co/Helsinki-NLP/opus-mt-tc-big-en-ko). 출처/변경 표시 및 runtime 의무 별도 |
| OPUS-MT KO→EN, Marian | **312,087,009 B**. INT8 약 78MB 추정. SPM·vocab·config·runtime 추가 | 한 방향 추정 0.25–0.7GiB | 위와 같은 이식 부담; **미구현** | **CONDITIONAL**, [Apache 2.0](https://huggingface.co/Helsinki-NLP/opus-mt-ko-en). EN→KO와 라이선스 동일하다고 가정하지 않음 |
| Mozilla/Bergamot base-memory, 엔진+모델 | 두 방향 model/lex/vocab gzip 합 **75,265,938 B**. 압축 해제 모델 본체 합 **87,827,574 B**에 사전/vocab·native 추가. 전체 해제량 ? | 한 방향 추정 0.15–0.6GiB | 공식 registry **Release Android** 및 과거 ARM NDK workflow. 유지되는 Flutter Android 바이너리 전체 묶음 미선정; **미구현**, registry manifest만 준비 | **CONDITIONAL**, [Mozilla 현재 소스](https://github.com/mozilla/translations), [Bergamot MPL-2.0](https://github.com/browsermt/bergamot-translator/blob/main/LICENSE). covered 파일의 소스·수정본 제공/고지. 앱 전체를 자동 MPL로 바꾼다는 뜻 아님 |
| HY-MT1.5 1.8B, 번역 LLM | BF16 **4,077,072,784 B** / 공식 Q4 약 1.133GB. 파일이 있어도 이 작업에 설치하지 않음 | Q4 추정 1.7–3GiB | 공식 모바일 demo는 **1.5** 사례. 2의 실측으로 전용하지 않음; **미구현** | **BLOCKED**, [Tencent 1.5 License](https://huggingface.co/tencent/HY-MT1.5-1.8B/blob/main/License.txt)의 한국·EU·UK 제외. 한국에서 개인 실험도 임의 허용하지 않음 |
| **Hy-MT2 1.8B Q4_K_M**, 번역 LLM | BF16 **4,077,072,784 B** / 공식 GGUF **1,133,080,448 B**. tokenizer와 chat template는 GGUF 내부; 외부 tokenizer 불필요. 압축 안 함, 모델 설치 크기=파일 크기+작은 receipt | Q4 추정 1.7–3GiB; 실제 PSS 미측정 | 최신 고정 llama.cpp의 Hunyuan Dense 지원 코드·ARM64 CPU 라이브러리 검사 및 APK 컴파일. **코드 준비**, 실제 파일 로드·번역 미실행 | **PASS**, [공식 GGUF LICENSE](https://huggingface.co/tencent/Hy-MT2-1.8B-GGUF/blob/a0c709d9fac510f2c807aa3af52872340dc37a4a/LICENSE.txt) **Apache 2.0**, MIT 엔진+vendor 고지 포함. 1.5 계약과 구별 |
| Tiny Aya Water 3.35B, 범용 다국어 LLM | BF16 **6,698,488,528 B**. Q4 약 1.67GB는 산술 하한, 채택 파일 아님 | Q4 추정 2.5–4GiB | 해당 Android 양자화·런타임 미확정; **미구현** | **BLOCKED**, [CC BY-NC 4.0 + AUP](https://huggingface.co/CohereLabs/tiny-aya-water). 상업 후보 제외 |

Mozilla registry의 base URL, 두 방향의 정확한 각 파일 경로·모델 해제 SHA는 `model_lab/assets/revalidation.json`의 `mozilla.pairs`에 있다. [공식 registry](https://storage.googleapis.com/moz-fx-translations-data--303e-prod-translations-data/db/models.json)의 생성 시각도 보관했다. 미해결 runtime을 우회해 다운로드 기능만 활성화하지 않았다. 이전 [ARM workflow](https://github.com/browsermt/bergamot-translator/blob/main/.github/workflows/arm.yml)가 존재하는 것과 최신 모델의 Android 호출 검증은 다른 증거다.

## 3. TTS 12개 재검토

| 후보·형태 | 본체·전체 bundle / RAM | Android 근거·현재 상태 | 라이선스·남은 일 |
| --- | --- | --- | --- |
| Android TextToSpeech, 플랫폼 API | 모델 자체가 아님. API 크기를 음성 모델 용량으로 보고하지 않음 | API 26+의 [공식 TTS](https://developer.android.com/reference/android/speech/tts/TextToSpeech)를 Lab 네이티브에서 사용 | **PASS**, 설치된 service 호출 범위. 화자·엔진 가중치에 대한 재배포권이 아님 |
| Google 시스템 TTS, 설치된 엔진 | 엔진·KO 음성 팩 버전별 용량/RAM 미공개. Lab에 엔진/음성 포함 0 B, native 호출 코드만 추가 | `com.google.android.tts` 설치·KO offline voice 조회 후 호출. **코드 연결·컴파일**, 기기 미실행 | **PASS**, [설치된 시스템 서비스](https://support.google.com/accessibility/android/answer/11101402?hl=en) 사용. 엔진·음성 데이터 재배포 안 함. 생성 음원의 제품 재배포 권리는 별도 확인 |
| Samsung TTS, 설치된 엔진 | Galaxy별 팩/엔진 설치량·RAM 실제 측정 필요. Lab에 바이너리/음성 포함 안 함 | `com.samsung.SMT` 설치 여부 조회, KO offline voice 선택. **코드 연결·컴파일**, 기기 미실행 | **PASS**, [Samsung TTS 설정](https://www.samsung.com/us/support/answer/ANS10003701/) 경로. Galaxy에 있다고 현재 설치·고품질 KO 팩 존재를 단정하지 않음 |
| Piper KO kss medium, voice+엔진 | ONNX **63,221,984 B** + JSON **5,232 B** 외 phonemizer/native. 대략 0.15–0.4GiB 계획 예산, 실측 아님 | Android ONNX 경로가 있어도 KO 권리 해결 전 이식 안 함; **미구현** | **BLOCKED**, [KO MODEL_CARD](https://huggingface.co/rhasspy/piper-voices/blob/main/ko/ko_KR/kss/medium/MODEL_CARD)의 KSS **CC BY-NC-SA 4.0**, [현 엔진 GPL-3.0](https://github.com/OHF-Voice/piper1-gpl). catalog MIT tag로 NC 데이터 조건 제거 불가 |
| Kokoro-82M v1.0, 모델 | 원본 **327,212,226 B** + voices/G2P. 한국어 bundle 없음; RAM 비교 대상 제외 | [공식 voice/language 목록](https://huggingface.co/hexgrad/Kokoro-82M/blob/main/VOICES.md)에 한국어 없음; **미구현** | **PASS(가중치 Apache 2.0 범위)**, KO 미지원으로 제외. 모든 배포 G2P/voice까지 PASS라는 뜻 아님 |
| sherpa-onnx, 프레임워크 | 모델별 ONNX Runtime·G2P·dictionary·voices가 다름. 프레임워크에 단일 모델 용량/RAM 점수 없음 | 공식 Android/Dart 경로는 유효하나 선택할 Supertonic native bundle audit 미완료; **미구현** | **CONDITIONAL**, [프레임워크 Apache 2.0](https://github.com/k2-fsa/sherpa-onnx). 이것으로 모든 바이너리/음성/G2P가 Apache라고 보장하지 않음. GPL 의존성이 있다는 추측만으로 특정 바이너리의 라이선스를 확정하지도 않음 |
| MMS-TTS kor, 모델 | 원본 **145,217,528 B** + tokenizer/runtime. 추정 0.25–0.6GiB; 기기 실측 없음 | VITS/ONNX 변환 가능성, 해당 전체 Android bundle 미검증; **미구현** | **BLOCKED**, [CC BY-NC 4.0](https://huggingface.co/facebook/mms-tts-kor) |
| MeloTTS Korean, 모델+front end | checkpoint **207,860,748 B** 외 한국어 G2P·BERT `kykim/bert-kor-base`·tokenizer. checkpoint만 전체 용량으로 표시 금지. 예산 대략 0.6–1.5GiB, 전체 확정 아님 | [한국어 front end](https://github.com/myshell-ai/MeloTTS/blob/main/melo/text/korean.py) 의존성이 있어 checkpoint 단독 ORT로 끝나지 않음; **미구현** | **CONDITIONAL**, [모델 MIT](https://huggingface.co/myshell-ai/MeloTTS-Korean). G2P/BERT/사전의 선택 버전·네이티브 이식/고지 미완료 |
| **Supertonic 3 INT8**, 모델 | 원본 ONNX 4개 합 **398,075,273 B** + styles/indexer 약 3MB. sherpa int8 **압축 bundle 128,774,318 B**; 해제 전체·native 설치 합 ? / 기존 예산 0.25–0.7GiB, 실측 아님 | [공식 sherpa KO Android/Dart 예시](https://k2-fsa.github.io/sherpa/onnx/tts/all/Korean/supertonic-3-ko.html). 우리 binary/model chain 미검증; **내장 미구현**, 외부 TTS APK도 설치/연결하지 않음 | **CONDITIONAL**, [가중치 OpenRAIL-M](https://huggingface.co/Supertone/supertonic-3/blob/main/LICENSE), sample code MIT와 다름. 사용 제한 전달·라이선스/변경 고지·선택 native dependency audit 필요. [sample upstream](https://github.com/supertone-oss-archive/supertonic)은 확인 시 archive 상태 |
| Qwen3-TTS 0.6B CustomVoice, 모델 | 본체 **1,811,626,576 B** + speech tokenizer **682,293,092 B** = **2,493,919,668 B**. config 등 추가 / 추정 3–5GiB | KO Sohee 지원은 Android 실행 증거 아님. Android streaming/runtime·tokenizer 조합 미선정; **미구현** | **CONDITIONAL**, [Apache 2.0 가중치](https://huggingface.co/Qwen/Qwen3-TTS-12Hz-0.6B-CustomVoice). 선택 Android native 전체 별도 audit |
| Pocket TTS official, 모델 계열 | official code와 가중치 구별. KO model file 없음, 한국어 RAM/총용량 산출 안 함 | [현 공식 목록](https://github.com/kyutai-labs/pocket-tts)에 KO 없음; **미구현** | **PASS(코드 MIT/가중치 CC BY 4.0)**, 화자 권리 별도. 영어 초기 버전의 라이선스·언어 수를 최신 전체에 일괄 적용하지 않음 |
| Pocket TTS Korean 300M, 제3자 모델 | 본체 **1,344,315,200 B**, tokenizer/voice prompt/native 추가. 전체 ? / 추정 1.7–3GiB | 공식 Kyutai 한국어 모델 아님, 해당 Android bundle 미검증; **미구현** | **CONDITIONAL**, [CC BY 4.0 derivative](https://huggingface.co/seastar105/pocket-tts-korean-300m). prompt 오디오 화자 권리·한국어 변형·native 이식 필요 |

Supertonic OpenRAIL-M은 단순 NC와 다르므로 무조건 상업 불가로 분류하지 않았다. 다만 제한된 이용 목적·다운스트림 약관 전달 등을 실제 앱에서 충족해야 한다. 의료 조언 관련 제한은 원문대로 검토하며, 여행객이 알레르기 문장을 읽는 모든 행위를 자동으로 의료 조언이라고 단정하지 않는다. 해결 전엔 실험 앱에도 모델을 내장하지 않는다.

## 4. 선택한 정확한 실행 사슬

### 4.1 Hy-MT2: 권리 PASS, 코드 준비, 모바일 실행 NOT RUN

| 항목 | 고정 값 |
| --- | --- |
| 배포처 | `tencent/Hy-MT2-1.8B-GGUF` 공식 계정 |
| 파일 | `Hy-MT2-1.8B-Q4_K_M.gguf` |
| revision | `a0c709d9fac510f2c807aa3af52872340dc37a4a` |
| bytes | `1133080448` |
| SHA-256 | `dc5f44fcf1fa496ee7ad725982c0c8c553a4de00259b53af84c4b89fb0c06699` |
| 다운로드 | [revision 고정 HTTPS 파일](https://huggingface.co/tencent/Hy-MT2-1.8B-GGUF/resolve/a0c709d9fac510f2c807aa3af52872340dc37a4a/Hy-MT2-1.8B-Q4_K_M.gguf) |
| Flutter | `llamadart 0.17.4`, lockfile 고정 |
| native | [llamadart-native v0.8.0-1](https://github.com/leehack/llamadart-native/releases/tag/v0.8.0-1), **pre-release**; wrapper `f950319714bbc5e81e73b39c455dcdc91382f2d1` |
| llama.cpp | `8642541b255bfb5dc39cd351a178be09013a55d6`, release ref `v0.8.0` |
| native archive | Android ARM64 tar.gz `35,866,079 B`, SHA `3e4242c2f3559742dd17790ebe8c413555a5f6a746bdc849b498264859e216e1`, build hook가 검증 |
| 라이선스 | GGUF Apache 2.0; llamadart/llama.cpp MIT; CPU KleidiAI 1.32.0 Apache-2.0/BSD-3-Clause, json/httplib/hash vendor 고지 보존 |
| 백엔드 | **CPU 전용**, `compact` baseline `android_armv8.0_1`. Vulkan/OpenCL/LiteRT-LM·GPU offload·NPU 사용 안 함 |
| 자원 설정 | context 2048, threads/batch threads 4, batch 128/micro 64, mmap, gpuLayers 0 |
| 생성 설정 | maxTokens 256, temperature .7, topK 20, topP .6, repetition penalty 1.05, seed 42, thinking false |

공식 short translation instruction을 target English/Korean으로 구성하고 원문을 보존한다. GGUF 내장 template를 런타임에 적용하며, 로드 후 `hunyuan-dense` architecture와 비어 있지 않은 template를 검사해 아니면 실패한다. 실제 template SHA/백엔드를 실행 기록에 남긴다. 출력 한도 도달을 성공 번역으로 기록하지 않는다. 대화 이력은 없다. **이 bounded output/thinking 조건이 제공자 benchmark와 같다고 가정하지 않는다.** 1.25bit STQ 전용 커널을 Q4 CPU 실행과 혼동하지 않는다.

모델은 Git/APK에 없고, 처음 앱을 열어도 LlamaEngine을 만들지 않는다. 다운로드 확인 → 앱 전용 `.part` 스트리밍 → bytes/SHA 검증 → rename/receipt → 별도 ‘검사 후 모델 로드’ 순서다. 최소 여유 공간은 모델+256MiB = **1,401,515,904 B**다. 압축 해제나 같은 모델의 두 번째 복사본은 필요하지 않지만 다른 앱/OS 여유까지 보장하는 수치는 아니다. 취소 시 `.part` 삭제, resume 미지원. 매 로드 전 해시를 다시 검사하며 그 시간은 loadMs와 분리한다.

실행 중 다른 모델 전환을 막고, 번역/TTS 전환·해제·백그라운드 전환 시 native 정리 후 해제한다. 해제 호출 성공과 즉시 PSS 회수를 동일시하지 않는다. OOM/ABI/runtime crash는 아직 확인되지 않은 위험이다. native 버전이 pre-release이므로 기기 검증 뒤 업데이트/고정 방침을 결정한다.

### 4.2 ML Kit와 시스템 TTS

ML Kit `google_mlkit_translation 0.15.1`은 정식 앱과 같은 네이티브 SDK 호출 형태를 사용한다. 언어팩 준비 버튼을 누를 때만 Wi-Fi 다운로드를 요청한다. retained translator의 같은 방향 두 번째 이후를 warm으로 표시하지만 SDK 내부 cache는 불투명하다. 내부 모델 로드 시간/팩 bytes를 임의로 생성하지 않는다.

ML Kit 입력/출력은 기기에서 처리되지만 **SDK는 업데이트·모델 다운로드 및 성능/이용 지표 전송을 위해 Google과 통신할 수 있다.** 출처 그림/링크와 자동 번역 표시를 붙였다. 향후 출시 시 개인정보/스토어 고지에 SDK 사용·지표 수집을 반영해야 한다. ‘서버 번역을 호출하지 않음’을 ‘Google 통신이 전혀 없음’으로 설명하지 않는다. [공식 SDK 약관](https://developers.google.com/ml-kit/terms)

Google/Samsung은 시스템 엔진 요청·화자 열거·offline Korean 필터·재생·WAV 합성·중지·shutdown을 구현했다. 설치되지 않은 package나 미설치/network voice를 실행하지 않는다. 공개 TTS 생성자는 내부적으로 다른 엔진으로 fallback할 수 있으므로 기록의 engine은 **요청한 package**다. service Binder identity를 검증했다고 주장하지 않는다. 시스템 기본 엔진과 선택 화자를 확인하고 오프라인에서 실행해야 유효한 비교가 된다. `preparation.systemDefaultEngine`과 identity 한계를 export한다.

첫 PCM callback, onStart, WAV 합성 완료 시간을 구별한다. callback이 없는 엔진은 null. 실제 귀에 들리는 첫 소리는 별도 녹음/loopback이 필요하며 자동 측정하지 않았다. WAV는 RIFF/PCM 구조·길이·SHA를 검사하고 앱 전용 저장 후 SAF로 내보낸다. 시스템 엔진의 음성 가중치를 추출하거나 재배포하는 기능은 없다.

## 5. 앱 크기·RAM·발열의 해석

정식 `flutter_app`의 의존성·asset·코드는 이번 작업에서 수정하지 않아 **정식 앱 APK에 이번 변경으로 추가되는 모델/런타임은 0 B**다. Lab은 다른 Android package의 독립 앱이다. Lab ARM64 debug APK는 **116,612,647 B (약 116.61MB)**이며 [검사 JSON](../model_lab/verification/apk-inspection.json)에 SHA·각 파일 크기를 기록했다. ZIP 전체 해제 합은 **173,479,836 B**지만 Android의 dex 최적화·파일시스템 overhead까지 포함한 실제 설치량은 미측정이다. Flutter debug의 Vulkan validation layer도 포함되므로 이것을 LLM GPU 사용이나 정식 앱 release 증분으로 해석하지 않는다.

| 구성 | 기본 APK | 선택 다운로드/설치 | RAM·가속·열 |
| --- | --- | --- | --- |
| Lab Flutter + ML Kit + TTS bridge | debug Flutter/SDK·계측 코드 포함, APK 검사로 별도 기록 | ML Kit 관리 팩·시스템 음성 팩은 APK 밖, 실제 합 미측정 | CPU/GPU delegate는 ML Kit 내부, NPU 사용 확인 안 됨. system TTS RAM은 별도 process |
| llama.cpp CPU runtime | 선택한 `.so` 7개 **12,863,440 B (약 12.86MB)** APK 내 파일 크기 (strip 후). model 없는 상태에도 Lab APK에는 runtime 포함 | 개발 빌드 hook가 받는 35.87MB archive는 휴대폰 모델 다운로드 크기 아님 | 앱이 열렸다고 native 모델 상주하는 구조 아님. load 이후 PSS를 계측해야 함 |
| Hy-MT2 Q4 | 가중치 0 B | 1.133GB + receipt, 로드마다 hash read | 파일 크기≠상주 RAM. KV/workspace/Flutter·mmap residency 추가. CPU 반복 작업의 전력/열 미측정 |
| Supertonic·다른 후보 | 0 B | 다운로드 구현 안 함 | 동시 상주·배터리 효과는 측정 안 함 |

현재 원칙은 큰 번역 모델과 TTS 시험을 동시에 상주시켜 비교하지 않는 것이다. 각 load/inference/release의 앱 PSS와 baseline 차이를 기록하고 시스템 TTS 프로세스 PSS는 따로 수집한다. sample 최대 PSS를 실제 순간 peak로 단정하지 않는다. 배터리 온도는 SoC 온도가 아니고 thermal status는 도 단위 온도가 아니다. 배터리 소비 에너지는 미계측이다.

## 6. 구현 경계와 검증

`model_lab/`에 새 companion을 만들었으며 일반 화면에 진입점을 추가하지 않았다. `kDebugMode`, native `BuildConfig.DEBUG`, Gradle release/profile task 차단을 적용했다. `LabTranslationEngine`은 기존 `TranslationEngine`과 **호출 형태만 동일한 독립 타입**이다. 정식 앱을 path dependency로 묶어 모든 assets/plugins를 복제하지 않았으며, 채택 후 wrapper를 명시적으로 연결해야 한다. TTS는 계측 callback 때문에 전용 MethodChannel을 사용한다. 서버 URL/auth/서비스 및 학습·단어장·통역·간판·저장 데이터에는 접근하지 않았다.

| 항목 | 이번 결과 |
| --- | --- |
| Dart 직접 정적 분석 | `dart analyze --fatal-infos --format machine lib test` 통과 |
| Flutter 분석 명령 | 이 환경의 한글 경로에서 LSP 초기화 JSON 오류. `flutter analyze` 성공으로 보고하지 않음 |
| 제한 테스트 | **11개 통과**: 무결성/공간 부족 차단·catalog gate·직렬 기록·평가 보존·ML Kit 호출 mock·prompt·좁은 UI/미구현 버튼/실행 동시성 |
| 테스트의 범위 | 작은 fixture·mock·widget. 모델 정확도, 실제 음성, 실제 다운로드 성공의 증거 아님 |
| Android 네이티브 | Kotlin/Flutter/ARM64 debug APK 빌드 및 ZIP/ELF 의존성 검사. 결과는 `model_lab/verification/` |
| 네이티브 링크 | 선택한 llama/ggml/mtmd 7개 `.so` 간 참조와 Android libc/libm/libdl 확인. GPU/추가 ISA module 미포함. **기기 dynamic load는 미실행** |
| Python/PowerShell | 로컬 도구 구문 검사 및 집계기의 fixture 검증. ADB script 실행 안 함 |
| 실기기·성능·품질 | **전부 NOT RUN**. 시간/RAM/온도/발음 점수·종합 순위 없음 |

## 7. 채택 판단과 다음 장애 요인

| 목적 | 다음 시험 후보 | 채택 전 필요한 근거 |
| --- | --- | --- |
| 번역 품질 비교 | TranslateGemma 4B Q4는 공개 품질 비교군. 당장 실행 가능한 첫 고급 실험은 Hy-MT2 Q4 | TranslateGemma 계약/template 해결, Q4·한국어 여행 corpus와 폰 실측. 공개 원본 score를 Q4 Android score로 사용 금지 |
| 번역 경량성 | 기존 ML Kit; 추가 경량 포팅 후보 Mozilla base-memory | ML Kit D13 의미 오류 회귀, Mozilla JNI/runtime/MPL chain 해결 후 비교 |
| 번역 균형 | **선택형 Hy-MT2 Q4**를 실험 우선순위로 유지 | 의미 오류 개선이 1.133GB·RAM·p95·발열 부담을 정당화해야 함. 실측 전 최종 추천 순위 아님 |
| TTS 발음 | 설치된 Google/Samsung KO 고품질 offline voice를 먼저 같은 문장으로 청취 | 받침/연음/수사 오류와 자연스러움을 분리. 두 엔진 중 승자는 미정 |
| TTS 경량·균형 | **설치된 시스템 TTS 우선**, Supertonic 3 INT8은 다음 비교 후보 | 시스템 팩 용량·별도 PSS, Supertonic 약관/native 고지 및 APK/모델 사슬 해결. 더 자연스럽다는 이유만으로 학습 음성 승격 안 함 |

평가 비중은 번역 **품질35 / 용량·RAM30 / 속도·열15 / 권리10 / 통합10**, TTS **발음30 / 용량·RAM25 / 속도·열15 / 권리15 / 통합15**로 유지했다. 실측 없는 칸은 null이고 합산 점수는 만들지 않는다. BLOCKED는 점수와 무관하게 상업 출시에서 제외한다. PASS여도 심각한 여행 의미 오류·OOM·과열이 있으면 탈락한다. 실행 순서와 수집 항목은 [실기기 안내](ON_DEVICE_BENCHMARK_GUIDE.md)를 따른다.
