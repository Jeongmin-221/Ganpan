# Traversation — 자체 번역 서버 Phase 1

> 보관 기록: 이 문서가 링크하는 `model_lab/`·`translation-lab/` 실험 코드는 2026-11-05 정리에서 제거했다. 실측 결과는 `model_lab/verification/`에 있고, 코드는 커밋 `9e98fe3`에서 볼 수 있다.

작성일: **2026-10-30 KST** · 작업 기준 커밋: `9f4e4d8` · 범위: 번역 서버 가능성 조사 및 독립 실험 도구 준비

**현재 판정: 홈서버 실측 NOT RUN / 모델 선정 보류.**

현재 세션은 Windows의 프로젝트 체크아웃에서 실행된다. 홈서버를 식별할 주소·승인된 접속 경로가 제공되지 않았고 접근 가능한 프로젝트 문서에서도 해당 경로를 찾지 못했다. 접속 성공/실패를 확인하기 위한 임의 SSH 접속, 사설망 탐색, 포트 스캔은 하지 않았다. 따라서 현재 작업 PC의 사양·도구 검증 시간을 홈서버 결과로 대체하지 않는다.

이번에 확보한 근거는 공식 모델/라이선스/런타임 문서, 고정 revision의 공개 파일 메타데이터, 기존 D13 실측 기록, 새 진단·벤치마크 도구의 로컬 기본 검증이다. **실제 서버에서 운영 가능한지 판정하는 실증 완료 기준은 아직 충족하지 못했다.** 아래 도구 준비가 완료됐으며, 서버에서 실행한 결과를 받아야 후속 판정할 수 있다.

## 1. 실제 서버 사양

| 항목 | 사용자 제공 추정 정보 | 실제 확인 |
| --- | --- | --- |
| CPU | Intel Core i5 10세대 | 정확한 모델·물리 코어·논리 스레드 **NOT RUN** |
| RAM | 16 GB | 총량·가용량·swap **NOT RUN** |
| GPU | NVIDIA GTX 1650 | 실제 모델·compute capability **NOT RUN** |
| VRAM | 약 4 GB | 실제 총량·가용량 **NOT RUN** |
| NVIDIA 드라이버 | 미제공 | **NOT RUN** |
| CUDA | 미제공 | toolkit/cuBLAS 존재·런타임 추론 **NOT RUN** |
| OS | 미제공 | **NOT RUN** |
| 디스크 | 미제공 | 모델 저장 위치별 가용 공간 **NOT RUN** |
| Python·Docker·CMake | 미제공 | 설치/버전·Docker 데몬 접근 **NOT RUN** |
| CPU/GPU 현재 점유율 | 다른 서비스 운영 없음으로 전달받음 | 실제 점유율·프로세스 상태 **NOT RUN** |

진단 도구: [`translation-lab/diagnose.py`](../translation-lab/diagnose.py). 설정 변경이나 설치 없이 읽기 전용 명령으로 조사한다. NVIDIA 도구 부재/권한 오류는 `UNAVAILABLE`로 기록한다. `nvidia-smi`의 CUDA Version 표시는 드라이버 능력이며 설치된 toolkit이나 CUDA 추론 성공을 증명하지 않는다. 실제 실행 방법은 [실험 안내](../translation-lab/README.md)에 있다.

```text
python translation-lab/diagnose.py --scope home-server --output translation-lab/results/hardware.json
```

이 명령은 실제 홈서버에서 실행해야 한다. 이번 세션에서는 **NOT RUN**이다.

## 2. 모델 후보·출처·라이선스

### A. TranslateGemma 4B

원본: [`google/translategemma-4b-it`](https://huggingface.co/google/translategemma-4b-it), revision `10042cb0e6e7fdce748996a71dc3dc432a4e0c89`. 한국어↔영어용 후보로 조사했다. 공식 모델은 Gemma 조건 적용 및 Hugging Face 접근 동의가 필요하다. [공식 모델 카드](https://huggingface.co/google/translategemma-4b-it)

공식 조건은 조건을 준수하는 사용/수정/배포를 허용하며, hosted API도 배포 정의에 포함한다. 향후 서비스 검토에서는 사용 제한 전달, 조건 제공, 수정 표시 등 적용 의무를 확인해야 한다. 이번에 계정 약관 동의를 대신 수행하거나 서비스 배포를 승인한 것은 아니다. [Gemma 이용 조건](https://ai.google.dev/gemma/terms)

GGUF 후보는 **Google 공식 양자화 릴리스가 아닌** [`mradermacher/translategemma-4b-it-GGUF`](https://huggingface.co/mradermacher/translategemma-4b-it-GGUF)의 Q4_K_M 변환본이다. 제작자 카드가 공식 원본을 출처로 명시하며 Gemma 라이선스를 표시한다. 원본과 변환본을 별도로 식별한다.

| 항목 | 공개 메타데이터로 확인한 값 |
| --- | --- |
| GGUF repo revision | `d37868f759d2f817a43d28dd80cf9f982ffa62fd` |
| 파일 | `translategemma-4b-it.Q4_K_M.gguf` |
| 가중치 파일 크기 | **2,489,909,760 bytes**, 약 2.49 GB / 2.32 GiB |
| GGUF + README 계획 합계 | **2,489,914,281 bytes** |
| GGUF SHA-256 | `81200d03e843d2ec1ece6eeafe7d13cb6e5211e1fcd336ade55790b683a08330` |
| 실제 파일 다운로드/체크섬 검증 | **NOT RUN**. 위 해시는 서버에서 직접 계산한 값이 아니라 배포 메타데이터 값 |

4비트 파일 크기만으로 4 GB VRAM에 전체 추론이 들어간다고 판단하지 않는다. KV 캐시·연산 버퍼·드라이버·화면 점유량이 추가되며, CPU 일부 오프로드가 필요할 수 있다. 전체 오프로드/혼합 실행의 성공과 속도는 실측 전이다.

**템플릿 검토:** 공식 입력은 사용자 content 한 항목에 `type`, `source_lang_code`, `target_lang_code`, `text`를 요구한다. 일반 대화 메시지로 바꾸면 번역 전용 정보가 손실될 수 있다. EN→KO와 KO→EN 각각 이 필드를 명시해야 한다. [공식 사용법](https://huggingface.co/google/translategemma-4b-it#usage)

공식 `chat_template.jinja`는 메타데이터상 16,982 bytes이며, 이번 비인증 raw 접근은 **HTTP 401**이었다. 우회 다운로드를 하지 않았다. llama.cpp 공개 소스에 포함된 사본은 읽었지만 공식 파일/실제 GGUF의 일치 증거로 대체하지 않았다. **GGUF 내 템플릿 보존 여부 NOT RUN.** 벤치마크는 사용자가 공식 경로에서 확보한 파일과 GGUF 템플릿의 SHA-256이 다르거나 누락되면 실행을 차단한다.

### B. 경량 OPUS-MT / CTranslate2

| 방향 | 공식 후보 | 가중치 하나의 크기 | 라이선스 및 서비스 검토 |
| --- | --- | --- | --- |
| EN→KO | [`Helsinki-NLP/opus-mt-tc-big-en-ko`](https://huggingface.co/Helsinki-NLP/opus-mt-tc-big-en-ko) | `model.safetensors` **418,346,322 bytes** | **CC BY 4.0**. 상업적 이용도 허용하는 조건이며 출처/라이선스 링크/변경 표시 의무를 적용해 검토 |
| KO→EN | [`Helsinki-NLP/opus-mt-ko-en`](https://huggingface.co/Helsinki-NLP/opus-mt-ko-en) | `pytorch_model.bin` **312,087,009 bytes** | **Apache 2.0**. 이용·배포 조건, 라이선스/관련 고지·수정 표시를 적용해 검토 |

라이선스는 방향별 모델 카드에서 각각 확인했다. OPUS-MT 전체에 동일 라이선스를 적용하지 않는다. [CC BY 4.0 원문](https://creativecommons.org/licenses/by/4.0/), [Apache 2.0 원문](https://www.apache.org/licenses/LICENSE-2.0)

고정 원본 revision은 EN→KO `ae8606b7b29a495f31ce679cee2007f536a3a5ce`, KO→EN `e42d1f41b66194e6d10512f8a27bebc1f4f5097e`이다. 두 가중치 합계는 **730,433,331 bytes**이며 tokenizer/config, 환경 패키지와 변환 산출물 공간은 별도다. source weight와 양자화된 CTranslate2 모델은 서로 다른 산출물이다. 크기·해시·revision은 [`model_catalog.json`](../translation-lab/model_catalog.json)에 보존했다.

CTranslate2 공식 가이드는 MarianMT 변환과 tokenizer 사용 예시를 제공한다. 두 체크포인트의 실제 INT8 변환/실행은 아직 **NOT RUN**이다. CPU INT8을 첫 비교 대상으로 두며, GPU는 기존 CUDA 라이브러리와 지원 compute type을 확인한 경우에만 별도 시험한다. [MarianMT 가이드](https://opennmt.net/CTranslate2/guides/transformers.html#marianmt), [설치 조건](https://opennmt.net/CTranslate2/installation.html), [양자화/실제 연산 타입](https://opennmt.net/CTranslate2/quantization.html)

CT2는 여기서 llama.cpp와 같은 CPU/GPU 부분 레이어 오프로드를 제공하는 것으로 취급하지 않는다. GPU 지원 여부와 속도는 장치·라이브러리·연산 타입에 따라 별도 확인한다. EN→KO 카드의 빈 다국어 태그 상용구만 보고 임의 언어 접두사를 넣지 않으며, tokenizer/config와 실제 출력 검증이 남아 있다.

## 3. 실행 환경·버전 및 격리

| 구분 | 사용/계획한 환경 | 상태 |
| --- | --- | --- |
| 도구 기본 검증 | 현재 Windows 작업 PC, Python **3.11.2** | 실행함. 홈서버 환경으로 해석하지 않음 |
| 소규모 격리 venv | `translation-lab/.venv` | 로컬 생성, 시스템 패키지 변경 없음 |
| 실제 설치한 최소 패키지 | psutil **7.2.2**, Jinja2 **3.1.6**, MarkupSafe **3.0.4** | 도구 검증에만 사용 |
| llama.cpp | 소스 revision `e0f142d5ddc1461ce721644d92af33db23545105` 검토 | 바이너리 설치/빌드/실행 **NOT RUN** |
| CTranslate2 | **4.8.4**를 별도 requirements에 고정 | 설치/변환/실행 **NOT RUN** |
| Transformers | **4.57.6** 계획 | 설치/실행 **NOT RUN** |
| SentencePiece / sacremoses | **0.2.2 / 0.2.0** 계획 | 설치/실행 **NOT RUN** |
| PyTorch·CUDA·Docker | 서버 진단 후 필요한 구성만 결정 | **NOT RUN** |

llama.cpp에서는 TranslateGemma 전용 파서 회귀 수정이 2026-10-07 병합된 것을 확인했다. 이 사실은 해당 서버 바이너리의 동작 보증이 아니다. 실행 전 실제 `--version`과 빌드 정보를 기록한다. [공식 수정 PR #30096](https://github.com/ggml-org/llama.cpp/pull/30096)

벤치마크는 매 요청마다 공식 템플릿을 렌더링하고 native `/tokenize` → 정수 토큰 배열 `/completion`을 사용하도록 준비했다. 채팅 필드 변환과 BOS 중복을 피하기 위한 구현이며 실제 런타임 검증은 남아 있다. llama 서버는 도구의 자식 프로세스로 **127.0.0.1**에만 실행하고 종료 시 정리한다. [llama-server API](https://github.com/ggml-org/llama.cpp/blob/e0f142d5ddc1461ce721644d92af33db23545105/tools/server/README.md)

서버용 다운로드/실행 명령은 [README](../translation-lab/README.md)에 준비했다. 라이선스·하드웨어 검토 후에만 manifest를 만들며, 모델 체크섬·템플릿 일치·로컬 자산을 확인한다. 런타임 중 HF 네트워크 다운로드는 비활성화했다. 서버 호환성이 확인되지 않아 이번에는 모델 가중치를 **다운로드하지 않았다**. 대형 원본 4B 체크포인트·12B/27B·여러 양자화·mmproj도 받지 않았다.

## 4. 모델별 실행 가능 여부

| 후보/실행 방식 | 문서상 근거 | 실제 서버 결과 |
| --- | --- | --- |
| TranslateGemma Q4_K_M / CPU | GGUF 후보와 llama.cpp 관련 소스/서버 API 확인 | **NOT RUN** |
| TranslateGemma / GPU 중심 | 실제 CUDA 빌드·가용 VRAM·전체 오프로드 확인 필요 | **NOT RUN** |
| TranslateGemma / CPU+GPU 혼합 | `--n-gpu-layers` 단계별 계획 및 실제 offload 로그 수집 준비 | **NOT RUN** |
| OPUS EN→KO / CPU INT8 | MarianMT 변환 가이드 존재 | 변환·추론 **NOT RUN** |
| OPUS KO→EN / CPU INT8 | MarianMT 변환 가이드 존재 | 변환·추론 **NOT RUN** |
| OPUS 두 방향 / CUDA | 기존 CUDA/cuBLAS·지원 compute type 확인 필요 | **NOT RUN** |
| CT2 / CPU+GPU 부분 레이어 혼합 | 본 실험 경로에서 지원하지 않음 | **UNSUPPORTED — 실행 대상 제외** |

문서상 경로가 있다는 이유로 실제 장비의 실행 가능성을 PASS로 선언하지 않는다. CPU·GPU 드라이버·라이브러리 확인 결과에 따라 일부 실행이 불가능할 수 있다.

## 5. CPU/GPU/혼합 성능 비교

모든 실행을 단일 요청으로 계획했다. TranslateGemma는 동일 Q4_K_M, context 2,048, batch/ubatch 128, 최대 출력 128토큰, greedy/seed 42, prompt cache 비활성 상태를 기준으로 한다. 부분 오프로드 8/16/24와 전체 요청 99는 계획값이며, 실제 층 수는 로그로 확인한다. 장비에 무리가 있으면 높은 설정으로 진행하지 않는다. CT2는 방향별 별도 프로세스, beam size 1, inter_threads 1, 최대 출력 128토큰을 기준으로 한다.

| 실행 설정 | 로딩 / 첫 완성 응답 | 평균 / p50 / p95 | 출력 토큰/초 | 최대 RAM / VRAM | CPU/GPU 활용·오류 |
| --- | --- | --- | --- | --- | --- |
| TranslateGemma CPU, layers 0 | **NOT RUN** | **NOT RUN** | **NOT RUN** | **NOT RUN** | **NOT RUN** |
| TranslateGemma 혼합, layers 8 | **NOT RUN** | **NOT RUN** | **NOT RUN** | **NOT RUN** | **NOT RUN** |
| TranslateGemma 혼합, layers 16 | **NOT RUN** | **NOT RUN** | **NOT RUN** | **NOT RUN** | **NOT RUN** |
| TranslateGemma 혼합, layers 24 | **NOT RUN** | **NOT RUN** | **NOT RUN** | **NOT RUN** | **NOT RUN** |
| TranslateGemma GPU 중심, layers 99 요청 | **NOT RUN** | **NOT RUN** | **NOT RUN** | **NOT RUN** | **NOT RUN** |
| OPUS EN→KO CPU INT8 | **NOT RUN** | **NOT RUN** | **NOT RUN** | **NOT RUN** | **NOT RUN** |
| OPUS KO→EN CPU INT8 | **NOT RUN** | **NOT RUN** | **NOT RUN** | **NOT RUN** | **NOT RUN** |
| OPUS EN→KO CUDA 후보 | **NOT RUN** | **NOT RUN** | **NOT RUN** | **NOT RUN** | **NOT RUN** |
| OPUS KO→EN CUDA 후보 | **NOT RUN** | **NOT RUN** | **NOT RUN** | **NOT RUN** | **NOT RUN** |

**3초 목표 달성 여부: NOT RUN.** CPU+GPU 혼합이 GPU 중심보다 빠르다는 결론도 없다. 요청 오류/OOM 관측 역시 NOT RUN이며 “오류 없음”으로 표시하지 않는다.

도구는 초기화, 첫 응답, 모든 요청/첫 요청 제외 반복의 평균·nearest-rank p50/p95, 방향별 지연을 분리한다. 기본 3회 반복은 표본 안정성이 낮으며 KO→EN은 한 문장만 반복한다. 모델 로딩에는 런타임 import와 llama-server 자체 warmup이 포함될 수 있다. OS 페이지 캐시는 비우지 않으므로 완전한 cold-boot 로딩 실험이 아니다. 첫 응답은 전체 번역 완성 시간이며 streaming TTFT는 **NOT RUN**이다.

RAM은 워커/서버 프로세스 트리 RSS 합산, VRAM·GPU 사용률은 **장치 0 전체 값**과 baseline으로 기록한다. 공유 페이지 중복 계상 및 기존 화면 점유량이 있을 수 있으므로 모델 전용 메모리로 단정하지 않는다. RSS 약 250 ms, GPU 약 1초 표본의 최대값이며 짧은 피크는 놓칠 수 있다. CPU는 프로세스 1코어=100%와 시스템 전체=100% 기준을 구분한다. 실제 오프로드 층/버퍼는 별도 서버 로그로 확인한다.

RSS 8 GiB 초과, 가용 RAM 2 GiB 미만, GPU 실행 중 가용 VRAM 256 MiB 미만, 요청 30초/로딩 180초 초과, 오류/잘림에서 실행을 중단한다. 이는 **감시 방식이며 OS hard cap이 아니다**. 변환도 별도 감시 도구로 8 GiB/300초 기준을 적용한다. 심한 시스템 지연이 보이면 수동 중단한다. 이번에 실제 OOM을 유발하는 검증은 하지 않았다.

## 6. D13 여행 문장 번역 결과

원본 [`d13_travel_cases.json`](../flutter_app/test/fixtures/d13_travel_cases.json)을 그대로 읽는다. **EN→KO 10개, KO→EN 1개**이며 임의 역번역 문장을 추가하거나 미지원 방향으로 실행하지 않는다. 원본 SHA-256: `b4d37dd9861b301a034a455e22bef94bce088d1e119e0a9897f49760644dc88f`.

아래 ML Kit 열은 [2026-10-29 D13 조사 보고서 5절](D13_TRANSLATION_STABILIZATION_2026-10-29.md)의 **과거 실제 출력**을 옮긴 것이다. 이번 세션의 기기 실행/재검증 결과가 아니다. 새 모델 원출력은 아직 존재하지 않는다.

| ID·방향 | 원문 | 기존 ML Kit 실제 출력 | TranslateGemma | 해당 방향 OPUS-MT |
| --- | --- | --- | --- | --- |
| A EN→KO | Could I get this to go please? | 제발 가려고 할 수 있을까요? | **NOT RUN** | **NOT RUN** |
| B EN→KO | I have a reservation under Kim. | 나는 kim 밑에서 예약이있다. | **NOT RUN** | **NOT RUN** |
| C EN→KO | Could I have this as takeaway? | 이것을 테이크 아웃으로 가질 수 있을까요? | **NOT RUN** | **NOT RUN** |
| D EN→KO | Two coffees to go, please. | 두 개의 커피, 제발. | **NOT RUN** | **NOT RUN** |
| E EN→KO | The reservation is under Park. | 예약은 공원 밑에 있습니다. | **NOT RUN** | **NOT RUN** |
| F EN→KO | Could I have the bill, please? | 법안을 가질 수 있을까요? | **NOT RUN** | **NOT RUN** |
| G EN→KO | Can you confirm my hotel reservation? | 내 호텔 예약을 확인할 수 있습니까? | **NOT RUN** | **NOT RUN** |
| H EN→KO | Where is the nearest subway station? | 가장 가까운 지하철역은 어디에 있습니까? | **NOT RUN** | **NOT RUN** |
| I KO→EN | 포장해 주세요. | Packed. | **NOT RUN** | **NOT RUN** |
| J EN→KO | My bag is under the table. | 내 가방이 테이블 아래에 있습니다. | **NOT RUN** | **NOT RUN** |
| K EN→KO | I need to go to Seoul Station. | 서울 역에 가야 해. | **NOT RUN** | **NOT RUN** |

| 의미 기준 | 기존 ML Kit 기록의 핵심 문제 | 새 모델 검토 |
| --- | --- | --- |
| A/C/D/I 포장 | A는 이동 의향, D는 포장 누락, I는 완료 상태로 바뀜. C는 포장 의미 유지지만 어색함 | **NOT RUN** |
| B/E 이름·예약 명의 | B의 Kim 명의가 밑으로, E의 Park가 공원/공원 밑으로 바뀜 | **NOT RUN** |
| F 계산서 | 식당 계산서를 법안으로 번역. 지폐와도 구분해야 함 | **NOT RUN** |
| G 기존 예약 확인 | 기존 확인 요청 의미는 유지된 것으로 기록 | **NOT RUN** |
| H/J/K 위치·이동 | 위치·이동 의미 유지. under/to go의 전역 치환을 막는 대조군 포함 | **NOT RUN** |
| 정중함·수량·자연스러움 | 의미 판정과 별도로 검토. K 등의 말투도 확인 필요 | **NOT RUN** |

정답 문자열 일치가 아니라 핵심 의미를 검토한다. 모델이 설명하거나 명령에 답하면 실패다. 실제 실행 시 각 반복의 원문·raw_output·프롬프트/방향·오류를 JSONL로 보존하며, 사람이 판정하기 전 `NOT_REVIEWED`를 유지한다. 코드 테스트/3초 이내 응답만으로 품질 PASS를 부여하지 않는다.

## 7. ML Kit와 비교한 결론

기존 D13 기록에서는 A/B/D/E/F/I의 핵심 의미 오류가 남아 있다. 해당 실측은 ML Kit 플러그인 `0.15.1`, Android 네이티브 `17.0.3` 및 당시 다운로드 모델/기기 조건의 결과다. 서버 모델은 실제 출력이 없어 **품질 개선·동등·악화 모두 판단 보류**다.

기존 보고서에는 이번 비교와 같은 조건의 평균/p95·메모리 수치가 없으므로 성능 우열도 판단하지 않는다. 온라인 Google Translate/Cloud Translation 결과로 ML Kit나 자체 모델 결과를 대체하지 않았다. 이번에 외부 번역 API를 호출하지 않았다.

## 8. 서버 운영 적합성

| 평가 항목 | 현재 결론 |
| --- | --- |
| 현재 서버에서 모델을 로드할 수 있는가 | **NOT RUN** |
| 짧은 여행 문장 3초 이내 완성 | **NOT RUN** |
| D13 핵심 의미 개선 | **NOT RUN** |
| CPU/GPU의 실질적 활용도 | **NOT RUN** |
| 장시간 안정성/발열/메모리 증가 | **NOT RUN** |
| 최대 동시 처리량/사용자 수 | **NOT RUN**. 단일 요청 실측도 없어 숫자 추정하지 않음 |
| 현재 모델 선정 | **보류** |

4 GB VRAM과 16 GB RAM이 실제로 확인될 경우 검토할 문제는 제한된 GPU 버퍼 여유, 부분 오프로드의 CPU/메모리 전송 비용, 모델 재로딩, 장시간 발열/클럭 저하, 메모리 부족/스왑, 단일 워커 대기열 지연이다. 이는 **측정할 위험 항목이며 관측된 장애가 아니다**. CPU INT8 소형 모델의 메모리/지연 이점도 아직 가설이다. 혼합 실행이 가장 빠르다고 가정하지 않는다.

단일 요청 실측 후 관측된 서비스 시간으로 순차 처리 용량을 거칠게 추정할 수는 있으나, 그 수치는 실제 동시 사용자 지원 근거가 될 수 없다. 장시간 운영·대기열·동시성 측정은 별도 범위에서 필요하다. 이번에는 부하 테스트를 하지 않았다.

## 9. 남은 기술적 문제와 검증 범위

1. 홈서버 식별/승인된 실행 경로 및 실제 진단 결과 부재.
2. 공식 TranslateGemma 접근 조건 이행과 템플릿 확보, GGUF 템플릿/해시 검증 미실행.
3. GTX 1650의 실제 VRAM/드라이버/compute capability와 llama CUDA 빌드 호환성 미확인.
4. 두 OPUS 원본의 실제 CT2 INT8 변환·tokenizer·연산 타입 검증 미실행. KO→EN의 `.bin` 로딩에 맞는 PyTorch 환경도 결정 전.
5. 모든 실제 번역·성능·OOM/실행 오류 관측 미실행. Linux에서 새 도구 실행도 NOT RUN.
6. 단일 KO→EN 문장 및 총 11문장의 작은 편향 표본. 향후 양방향/여행 문맥/고유명사 변형의 검수 코퍼스 확대 필요.
7. 모니터링은 샘플링 기반으로 순간 피크와 프로세스별 GPU 메모리를 정확히 분리하지 못함. 왕복 시간에는 감시/IPC 오버헤드가 포함됨.

**이번에 실제 검증한 것은 도구 기본 동작뿐이다.** 현재 작업 PC의 격리 환경에서 8개 테스트 통과, Python 도구 7개 구문 컴파일, 진단 CLI 도움말, 모델 없는 11문장 smoke, GGUF 다운로드 계획의 공개 메타데이터 조회와 결과 기록을 확인했다. 진단의 장비 정보/부재 처리 일부는 모의 검증이다. [검증 기록](../translation-lab/VALIDATION.md)

smoke는 `[SMOKE ONLY: no translation model]` 표식을 반환하며 품질 판정은 `NOT_APPLICABLE`이다. 그 지연·메모리·로컬 디스크 값은 이 보고서의 모델/홈서버 수치에 사용하지 않았다.

Flutter 실행 코드·UI·ML Kit·저장 구조·개인화 단어장을 변경하지 않았다. Android 연결, ADB, APK 빌드/설치, Playwright E2E, 공개 API 배포, 포트 개방, 자동 시작 등록, GPU 드라이버/기존 서비스 변경은 수행하지 않았다. 기존 사용자 수정/미추적 파일은 보존했다.

## 10. 다음 단계 권장안

1. 실제 홈서버에서 진단만 실행하고 결과를 확보한다. 설치/드라이버 변경 없이 CPU/GPU 실행 전제를 판별한다.
2. 충분한 여유 공간과 라이선스 검토 후 모델을 하나씩 준비한다. TranslateGemma는 먼저 공식 템플릿 접근/일치가 확인돼야 한다. 불충족이면 해당 후보를 중단하고 사유를 남긴다.
3. 단일 요청으로 CPU 기준을 측정한다. TranslateGemma는 VRAM 여유를 보면서 일부 층부터 단계적으로 시험하고, 가능할 때만 GPU 중심과 비교한다. 소형 모델은 CPU INT8을 먼저 확인한 뒤 기존 CUDA 환경에서만 GPU를 추가 비교한다.
4. 실제 D13 출력 전체를 과거 ML Kit 결과와 의미 단위로 대조한다. 속도와 품질을 각각 판정하고 실패를 보존한다.
5. 평균/p95·오류·샘플 최대 RAM/VRAM·실제 offload 증거를 이 문서의 NOT RUN 칸에 반영한다. 근거가 충분할 때만 후속 모델 선정과 장시간 안정성 시험을 검토한다.

현재 추천은 **특정 모델 채택이 아니라 위 실측의 완료**다. 서비스 배포나 Flutter 통합은 이 Phase 1에 포함하지 않는다.

## 11. 로컬 커밋 및 산출물

| 항목 | 값 |
| --- | --- |
| 시작 기준 | `9f4e4d8` |
| 검증한 진단/벤치마크 도구·출처 메타데이터 로컬 커밋 | **`3f8f38ee17f381dd28084ddb7c59e88e96227274`** |
| 이 보고서 | 위 도구 커밋을 참조하는 후속 문서 커밋으로 기록. 자체 커밋 해시를 본문에 순환 삽입하지 않음 |
| 실행 안내 | [`translation-lab/README.md`](../translation-lab/README.md) |
| 도구 검증 증거 | [`translation-lab/VALIDATION.md`](../translation-lab/VALIDATION.md) |
| 모델 출처/용량/해시 | [`translation-lab/model_catalog.json`](../translation-lab/model_catalog.json) |
| 모델/환경/원시 실험 출력 | `translation-lab/models/`, `.venv/`, `results/` — Git 제외 |
| Git 보호 | 이번 파일만 선택적으로 stage/commit. reset/clean/stash/rebase/force push 사용 안 함 |
| 원격 push·실제 배포 | 수행하지 않음 |

최종 상태는 **준비 도구 검증 완료, 홈서버 모델 실증 NOT RUN, 모델 선정 보류**다.
