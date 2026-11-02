# Traversation Model Lab — 번역 최적화 8종 실험

작성일: **2026-11-03 KST**. 실험 ID: `optimization-8way-2026-11-03-v1`.

**현재는 8조건 모두 실기기 미실행이다.** 첫 ADB 조회에서는 기존 승인 Galaxy가 있었으나 구현 중 연결이 사라졌다. 이후 목록이 비어 있어 새 APK 설치·모델 로드·번역 요청을 하지 않았다. 연결 확인을 사용자에게 요청했고, 그동안 구현·입력 확정·정적/단위/빌드 검증을 완료했다. 이 문서는 실행 준비와 현재 한계를 기록하며, 과거 성공을 이번 A 재실행 성공으로 계산하지 않는다.

## 1. 목적과 비교 범위

추가 학습·추가 모델·양자화 변경 없이 기존 TranslateGemma와 Hy-MT2의 문맥/용어 지시 및 앱 처리 효과를 분리한다. 기존 41문장은 개발용 자료다. 그중10개를 초기 점검에 쓰고, 별도로 확정한28개를 최종 평가 입력으로 둔다. 기존11월2일 CSV/299행 journal은 변경하지 않는다.

다음 네 가지를 구분한다.

1. 동일한 원문에서 문맥·용어 **프롬프트**가 바꾼 모델 출력.
2. 검수된 규칙이 원문을 명확하게 만든 뒤 얻은 모델 출력.
3. 앱 검증/후처리가 바꾼 최종 출력. 현재 구현은 위험한 의미 교정을 하지 않아 원본을 유지한다.
4. 사람이 실제로 판단한 의미·자연스러움·상황 적절성. 현재 미평가다.

## 2. 고정 모델·런타임·파라미터

| 모델 | 파일 / bytes | revision | SHA-256 |
| --- | --- | --- | --- |
| HY | Hy-MT2-1.8B-Q4_K_M.gguf / 1,133,080,448 | a0c709d9fac510f2c807aa3af52872340dc37a4a | dc5f44fcf1fa496ee7ad725982c0c8c553a4de00259b53af84c4b89fb0c06699 |
| TG | translategemma-4b-it.Q4_K_M.gguf / 2,489,909,760 | d37868f759d2f817a43d28dd80cf9f982ffa62fd | 81200d03e843d2ec1ece6eeafe7d13cb6e5211e1fcd336ade55790b683a08330 |

`llamadart0.17.4 / native v0.8.0-1 / llama.cpp8642541b255bfb5dc39cd351a178be09013a55d6`를 재사용한다. CPU4threads, context2048, GPU layers0, mmap, max256tokens, seed42, history없음이다. HY는 temp0.7/topK20/topP0.6/penalty1.05, TG는 greedy(temp0/topK1/topP1/penalty1)로 기존 설정을 유지한다. 이번 변수에 sampler 튜닝을 추가하지 않는다.

GGUF는 앱 전용 기존 저장소에서만 읽으며 bytes/SHA를 다시 검사한다. 파일이 없거나 다르면 실패하고 자동 다운로드하지 않는다. 현재 연결 단절 때문에 폰의 파일 존재·무결성을 이번 세션에서 다시 확인하지는 못했다. 템플릿은 모델에 내장된 것을 계속 쓰며 실제 로드 시 architecture/template SHA를 기록한다.

## 3. 8조건 정의

| 조건 | 모델 입력 처리 | 출력 처리 | 현재 상태 |
| --- | --- | --- | --- |
| TG-A | 기존 전용 템플릿에 원문 text | 기존 출력 유지 | NOT RUN |
| TG-B | 전용 템플릿은 유지, text에 문맥/원문 표지를 넣는 **비공식 실험** | 문맥·지시 유출 검출 시 실패, 원본 보존 | NOT RUN |
| TG-C | A와 같은 원문/템플릿 | 검수된 용어의 후보 누락 경고만, 자동 교정 없음 | NOT RUN |
| TG-D | 명시적 상황·의미에 맞는 검수 규칙으로만 입력 명확화, 기존 템플릿 | 용어/중요 정보 검토 경고, 자동 교정 없음 | NOT RUN |
| HY-A | 기존 공식 기본 번역 instruction | 기존 출력 유지 | NOT RUN |
| HY-B | 공식 background/source 구분 형식 | 문맥·지시 유출 검출 시 실패, 원본 보존 | NOT RUN |
| HY-C | 공식 terminology 지시, 확인된 항목만 제공 | 용어 후보 검토, 원본 보존 | NOT RUN |
| HY-D | TG-D와 같은 입력 명확화 규칙, 기존 기본 instruction | 용어/중요 정보 검토 경고, 자동 교정 없음 | NOT RUN |

상황이 없는 B는 A와 같은 입력을 보내는 대조 조건이다. 허용된 용어가 없는 HY-C도 기본 입력을 유지한다. JSONL에 적용 여부와 정확한 입력을 기록해 실제로 개입한 입력과 무개입 대조 입력을 구별한다. **TG-C는 프롬프트 용어 지시가 아니라 앱 검증 방식**이므로 HY-C와 같은 모델 기능으로 부르지 않는다.

## 4. 실제 프롬프트 구성

Hy의 형식은 고정 revision의 [공식 README](https://huggingface.co/tencent/Hy-MT2-1.8B-GGUF/blob/a0c709d9fac510f2c807aa3af52872340dc37a4a/README.md)를 확인했다. 해당 문서 SHA와 출처는 [prompt-source.json](../model_lab/verification/optimization-8way-2026-11-03-v1/prompt-source.json)에 있다. 정확한 조립 코드는 [optimization_suite.dart](../model_lab/lib/optimization_suite.dart)다.

HY-A/HY-D의 기본 user 내용:

```text
Translate the following text into {English|Korean}. Note that you should only output the translated result without any additional explanation:

{original source, or D prepared source}
```

HY-B는 별도 system role 없이 다음 공식 형식을 사용한다.

```text
[Background Information]
{explicit supplied context}
Please translate the following text into {English|Korean}, taking the provided background information into consideration.
[Source Text]
{original source}
```

HY-C는 다음 형식이며 용어가 없으면 HY-A로 돌아간다.

```text
Reference the following translations:
{source term} translates to {target meaning}
Translate the following text into {English|Korean}. Note that you must ONLY output the translated result without any additional explanation:
{original source}
```

TG는 [공식 usage](https://huggingface.co/google/translategemma-4b-it#usage)의 단일 user content 항목, type=text, source_lang_code/target_lang_code와 text 구조를 기존 llamadart 전용 handler로 유지한다. system role·공식 context/glossary 필드를 추가하지 않는다. TG-B에서만 text의 내용이 다음과 같이 달라진다.

```text
[LAB_CONTEXT_NOT_FOR_TRANSLATION]
{explicit supplied context}
[LAB_SOURCE_TEXT]
{original source}
[LAB_SOURCE_END]
Translate only LAB_SOURCE_TEXT. Do not translate the context or the labels.
```

이 wrapper는 템플릿이 제공하는 공식 기능이 아니다. TG가 전체 입력을 번역해 문맥·지시·표지를 출력할 수 있다는 가설을 시험한다. 실패 출력을 잘라서 정답처럼 만들지 않는다. 표지/발화자 설명 유출 검사는 보수적인 구조 검사이며, 표지가 없다고 원문 외 내용이 없음을 증명하지 않는다. 최종 사람 검수가 필요하다. **이번에는 실행하지 못했으므로 TG 문맥 방식의 실제 유효성은 미확인**이다.

## 5. 문맥·사전·입력 명확화

[glossary.json](../model_lab/assets/optimization/glossary.json)에8항목을 고정했다: 식당 포장 to-go, 예약 명의, 식당 bill, 지하철 platform, 호텔 check-out, 막차, 철도 환승, shellfish 식품군. 텍스트에 단어가 있다는 이유만으로 활성화하지 않는다. **입력별 허용 항목 + 검수된 의미 라벨 + 실제 표현 일치**를 모두 요구한다. 예를 들어 식당 상황이 있어도 이동 의미의 to-go는 적용하지 않는다. shopping의 check-out이나 소프트웨어 platform, 의회의 bill도 해당 여행 의미로 바꾸지 않는다.

개발 입력의 호텔 예약·지하철 platform 문맥은 요청에 명시된 테스트 상황을, restaurant bill은 기존 corpus focus를 근거로 삼았다. 나머지 모호한 개발 입력에는 장소를 추정해 넣지 않는다. 새28개는 작성자가 **명시적 상황을 입력의 일부로 함께 제공한 fixture**이며, 실제 서비스가 원문만으로 그 상황을 자동 판별할 수 있다는 뜻이 아니다. 모든 문맥의 출처를 함께 기록한다.

D는 확인된 식당 포장/식당 bill/예약 명의/지하철 platform 의미에 한해 일반 규칙으로 명확화한다. Kim 등 이름을 캡처해 그대로 유지한다. 숫자·부정문·의료 표현이 있거나 문맥이 없으면 원문을 그대로 둔다. 현재 전처리 규칙은 영어에만 적용하고 한국어는 원문 유지+검증이다. 새 모델을 이용한 재작성은 없고 번역 호출은 최대1회다.

D의 검증은 숫자 표면형 차이, 지정 고유명사 후보 누락, 부정 범위·의료 정보의 사람 검토 필요성을 알린다. 숫자를 단어로 쓰거나 날짜를 자연스럽게 변환한 경우에도 경고가 날 수 있다. 경고는 중대 오류 확정이나 품질 점수가 아니다. 원본/최종 출력은 모두 보존하며 의미를 몰래 수정하지 않는다.

## 6. 기존 문제 문장 개발 단계

개발10개: D13-TR01(포장), D13-TR02(예약 명의), MT03-en-ko(계산서), MT13-en-ko(platform), MT08-en-ko(알레르기), SUP01-en-ko(금액/인원), SUP02-ko-en(날짜/시간), MT15-ko-en(높임말/조건), MT04-en-ko(under 위치 반례), MT05-en-ko(to-go 이동 반례).

[development.json](../model_lab/assets/optimization/development.json)에 고정했다. 기존41개 전체를8조건으로 다시 돌리지 않는다. 11월2일 [기존 결과](../model_lab/verification/translation-comparison-2026-11-02.csv)는 문제 선정 참고이며 이번 A 결과가 아니다. **개발80요청은 현재0회 실행**이다. 정상 동작·유출 여부·규칙 적용의 실제 결과는 아직 없다.

## 7. 새 평가 입력

[holdout.json](../model_lab/assets/optimization/holdout.json)에 **28개, EN→KO14개/KO→EN14개**를 고정했다. 식당·호텔·지하철·버스·쇼핑·공항·의료·긴급 상황에 각3개(24개), 별도 무문맥 반례4개다. 기존41개와 원문이 겹치지 않는다. 새 입력/상황/허용 용어/참조 초안은 [dataset-lock.json](../model_lab/assets/optimization/dataset-lock.json)의 SHA로 실행 전 확정했다. 참조 번역은 모델에 보내지 않는다.

반례는 식사 후 위층으로 이동하는 to-go, 재킷을 살펴보는 check-out, 지폐, 소프트웨어 platform, 공간의 under, 의회의 bill 등이다. 명확한 문장이 문맥·사전 때문에 악화되는지 검수해야 한다. 참조는 평가용 초안이며 실제 모델 출력이 아니다.

실행 도구는 개발 단계에서10개 입력을 모두 실행 형식상 성공한 조건만 평가로 확장한다. 실패 조건은 제외 사유를 남긴다. 한 조건에서3회 연속 실패하면 그 조건만 중단한다. 각 입력은ABCD/BCDA/CDAB/DABC로 실행 순서를 순환하며 모델은 하나만 로드한다. 실기기 평가를 시작하기 전에 source hash lock을 생성하고, 이후 코드·입력이 달라지면 재평가를 차단한다. 결과를 본 뒤 같은28개에 맞춘 수정 결과를 새 독립 검증으로 세지 않는다. **현재 평가224요청도0회 실행**이다.

## 8. 저장·내보내기·사람 평가

폰 저장소의 새 `files/model-lab/optimization-8way-2026-11-03-v1/results.jsonl`을 사용한다. 모델 로딩 기록도 이쪽으로 보낸다. 기존 `files/model-lab/results.jsonl`과 섞지 않는다. 앱의 **8종 비교** 탭은 모델·A/B/C/D·문장 선택, 상황·적용 용어·실제 user 입력 확인, 원본/최종 출력·시간·8조건 카드·JSONL/CSV 내보내기를 제공한다. 자동 다운로드나 자동8모델 동시 로드는 없다.

각 행에는 실험ID, split, 원문, 문맥 출처, 사용 용어, 전처리 원문, 실제 user 내용, 모델 raw/final 출력, 모델 SHA/runtime/parameters, 전처리·추론·검증·전체 시간, 관측 PSS와 오류를 분리한다. 전체 시간은 준비 시작부터 출력 검증까지이며 초기 계측을 포함하고, model load 및 journal/export I/O는 제외한다. load/SHA 검사 시간은 별도다. 최종 출력이 모델 raw와 같다는 점도 명시한다.

평가자는 의미50%/자연스러움20%/존댓말·상황15%/고유명사·수량·부정 보존15%, 중대 오류, 같은 모델 A 대비 개선·동등·악화·보류를 입력할 수 있다. 평가 기록은 append하고 실제 추론 증거를 덮어쓰지 않는다. 평가가 없으면 **개선 수·악화 수·가중 품질 점수 모두 미평가(null)**다. 단순 문자열 차이를 개선 수로 세지 않는다.

## 9. 모바일 비용과 검증 범위

| 항목 | 확인 결과 |
| --- | --- |
| 모델 파일·추론 sampler·native libraries | 기존 pin 그대로. native entry 해시 목록은 이전 APK와 일치 |
| 추가 모델/런타임 다운로드 | 0B / 추가 native library0B |
| 사전 JSON | 3,650B |
| 실험 fixture/정의/lock 리소스 | 합26,954B |
| 새 앱 Dart 파일2개 | 합24,360B. 공유 controller/driver 변경은 별도 |
| ARM64 debug APK | 167,370,196B, SHA `9c2abaa47f616092f6e67afb1f95936e5853abd06709858c786f102efe04f7e0` |
| 이전 debug APK 대비 증가 | 88,163B. release 증가분으로 해석하지 않음 |
| 조건별 load·추론·전체 지연·RAM·발열·crash | **미측정** |

[build-proof](../model_lab/verification/optimization-8way-2026-11-03-v1/build-proof.json), [APK 검사](../model_lab/verification/optimization-8way-2026-11-03-v1/apk-inspection.json), [용량 산정](../model_lab/verification/optimization-8way-2026-11-03-v1/size-accounting.json)을 보존했다. Dart 직접 분석0진단, 변경 범위11개 테스트(새7개+기존 번역 어댑터2개+관련 UI2개)를 검증했다. 좁은 화면의 dropdown overflow를 발견해 수정하고 실패했던 화면 테스트를 재실행해 통과했다. Python 도구 구문과 phase/취소/평가null 집계도 synthetic fixture로 검증했으며 그 fixture는 모델 결과에 넣지 않았다.

APK 빌드는 통과했지만 폰 설치·새 조건 load·추론 성공을 뜻하지 않는다. 실제 실행 전에 빌드 source hash, 로컬 APK SHA, 설치된 Lab APK SHA와 고정 fixture SHA가 일치하는지 도구가 검사한다. PSS는250ms 앱 표본으로 정확한 순간 peak가 아니고 배터리 broadcast/thermal status를 SoC 온도·전력으로 바꾸어 쓰지 않는다.

## 10. 개선·악화 및 실패 현황

| 질문 | 현재 판단 |
| --- | --- |
| 실행 성공 조건 | 없음 — 기기 연결 부재로8조건 모두 미실행 |
| A 대비 개선/악화 문장 수 | 미평가. 각각0이라고 확정하지 않음 |
| 가장 개선된 실제 사례 | 아직 없음. 규칙 예시/참조 번역을 실측 개선으로 세지 않음 |
| 가장 심각한 새 오역/실패 | 실제 출력 없음. 알려진 위험은 TG-B 문맥 번역, 사전의 잘못된 의미 적용, 숫자/부정/알레르기 정보 손상 |
| TG 문맥 입력 유효성 | 미확인. 공식 context API로 간주하지 않음 |
| HY 문맥·용어 지시 유효성 | 공식 형식 연결은 확인. Android 새 입력에서의 실제 효과는 미확인 |
| 가장 유망한 방식 | 아직 선정하지 않음. 우선 공식 HY-B/HY-C와 보수적 D를 A와 비교할 준비가 됨 |

## 11. 연결 후 실행 절차

기존 승인 Galaxy를 USB로 연결·잠금 해제하고, 필요하면 사용자가 USB 디버깅을 승인한다. 새 모델을 다운로드하지 않는다. 아래를 `model_lab/`에서 순서대로 실행한다. `APPROVED_USB_SERIAL`은 실제 승인 기기 serial로 바꾼다.

```powershell
python tool/connect_device.py --serial APPROVED_USB_SERIAL --session optimization-8way-2026-11-03-v1 --install
python tool/run_optimization_8way.py --serial APPROVED_USB_SERIAL --model HY --phase development --offline --dart C:\tools\flutter\bin\cache\dart-sdk\bin\dart.exe
python tool/run_optimization_8way.py --serial APPROVED_USB_SERIAL --model TG --phase development --offline --dart C:\tools\flutter\bin\cache\dart-sdk\bin\dart.exe
# 대표10개 결과의 형식/누출/규칙 적용을 먼저 검토. 필요 수정은 여기까지만.
python tool/run_optimization_8way.py --serial APPROVED_USB_SERIAL --model HY --phase holdout --offline --dart C:\tools\flutter\bin\cache\dart-sdk\bin\dart.exe
python tool/run_optimization_8way.py --serial APPROVED_USB_SERIAL --model TG --phase holdout --offline --dart C:\tools\flutter\bin\cache\dart-sdk\bin\dart.exe
```

`--offline`은 Wi-Fi/mobile-data의 원래 값을 보존하고 active default network가 없는지 확인한 뒤 finally에서 복원한다. 모델도 해제한다. VM 인증 URL은 ignored results에만 저장한다. 호출별 raw 로그와 journal snapshot 파일은 고유 이름으로 저장하며 기존 데이터가 있는 phase/model을 조용히 재실행하지 않는다. 개발 실패를 수정할 경우 원래 시도의 증거를 남기고 새 suite/revision을 명시해야 한다.

실제 journal을 내보낸 뒤 다음으로 같은 입력8조건 CSV와 split/모델/조건/설정별 집계를 만든다. 새 출력 폴더를 지정해야 하며 기존 결과를 덮어쓰지 않는다.

```powershell
python tool/summarize_optimization_8way.py PATH_TO_ACTUAL_EXPORTED_JSONL --out results/NEW_REVIEW_FOLDER
```

## 12. 남은 일과 도입 판단

현재 남은 핵심은 승인 기기의 실제 실행이다. 대표10개에서 TG-B가 지시·문맥까지 번역하는지, HY가 사전/배경을 적용하는지, D가 한 번의 호출로 동작하는지 확인한다. 그 뒤 정상 조건만 고정28개로 평가하고 원문이 명확한 입력의 회귀도 검토한다. 실제 CSV/JSONL에 대한 사람 평가 없이는 개선/악화 수와 최종 엔진 채택을 확정하지 않는다.

정식 Traversation·홈서버·TTS 구현·기존 모델/음성 파일은 변경하지 않았다. 기존 문서/41입력 CSV/299행 journal/dependency lock은 [보존 SHA](../model_lab/verification/optimization-8way-2026-11-03-v1/preserved-inputs.json)로, 로컬 WAV41개는 [별도 해시 목록](../model_lab/verification/optimization-8way-2026-11-03-v1/preserved-audio.json)으로 확인한다. WAV41개에는 이전 선별 비교36개 외 초기 표본도 포함된다. 원격 push·worktree·reset/clean/stash/rebase는 하지 않는다.
