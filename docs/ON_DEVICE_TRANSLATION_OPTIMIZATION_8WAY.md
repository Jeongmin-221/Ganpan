# Traversation Model Lab — 번역 최적화 8종 실험

> 보관 기록: 이 문서가 링크하는 `model_lab/`·`translation-lab/` 실험 코드는 2026-11-05 정리에서 제거했다. 실측 결과는 `model_lab/verification/`에 있고, 코드는 커밋 `9e98fe3`에서 볼 수 있다.

작성일: **2026-11-03 KST**. 실험 ID: `optimization-8way-2026-11-03-v1`.

**Android 실측을 완료했다.** 개발10문장×8조건을 새로 실행했고, 형식 검증을 통과한 **HY-A/B/C/D와 TG-A/C/D의7조건**은 독립28문장 평가까지 완료했다. TG-B는 문맥을 적용한 개발4문장 모두에서 원문 밖 설명/표지가 출력되어 확장하지 않았다. 사용자 중지 요청으로 취소된1건을 보존하고, 재개 후 미완료53건만 실행했다. 총277회 모델 호출, 고유 입력·조건276쌍, 모델 로드5회다.

**품질 평가는 미완료다.** 사람의 의미·자연스러움 평가와 A 대비 개선/악화 수는 모두 `null`이다. 관측한 출력으로는 HY-C의 용어 지시가 우선 검수할 후보지만, 포장·역 이름 등의 오역이 남아 최종 엔진 채택을 확정하지 않는다. [같은 입력8조건 비교 CSV](../model_lab/verification/optimization-8way-2026-11-03-v1/device-run-2026-11-03/exports/same-input-comparison.csv)와 [실측 증거 안내](../model_lab/verification/optimization-8way-2026-11-03-v1/device-run-2026-11-03/README.md)에 전체 결과가 있다.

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

GGUF는 앱 전용 기존 저장소에서만 읽으며 bytes/SHA를 다시 검사한다. 파일이 없거나 다르면 실패하고 자동 다운로드하지 않는다. 이번5회 로드에서 기존 파일의 크기/SHA가 모두 일치했다. 템플릿은 모델에 내장된 것을 계속 썼고 architecture/template SHA를 각 행에 기록했다. HY template SHA는 `b7491ec0e9c869dfce20f2176758099bf248d979dd05530ede99deb21698acee`, TG는 `5e85514635b80a62b64c9982810bfdfbdd482be9a59ed12c25ded2bf3aabddaf`다.

## 3. 8조건 정의

| 조건 | 모델 입력 처리 | 출력 처리 | 현재 상태 |
| --- | --- | --- | --- |
| TG-A | 기존 전용 템플릿에 원문 text | 기존 출력 유지 | 개발10/10, 평가28/28 형식 통과 |
| TG-B | 전용 템플릿은 유지, text에 문맥/원문 표지를 넣는 **비공식 실험** | 문맥·지시 유출 검출 시 실패, 원본 보존 | 개발6/10 형식 통과; 문맥 적용4/4 실패, 평가 제외 |
| TG-C | A와 같은 원문/템플릿 | 검수된 용어의 후보 누락 경고만, 자동 교정 없음 | 개발10/10, 평가28/28 형식 통과 |
| TG-D | 명시적 상황·의미에 맞는 검수 규칙으로만 입력 명확화, 기존 템플릿 | 용어/중요 정보 검토 경고, 자동 교정 없음 | 개발10/10, 평가28/28 형식 통과; 취소1건 별도 |
| HY-A | 기존 공식 기본 번역 instruction | 기존 출력 유지 | 개발10/10, 평가28/28 형식 통과 |
| HY-B | 공식 background/source 구분 형식 | 문맥·지시 유출 검출 시 실패, 원본 보존 | 개발10/10, 평가28/28 형식 통과 |
| HY-C | 공식 terminology 지시, 확인된 항목만 제공 | 용어 후보 검토, 원본 보존 | 개발10/10, 평가28/28 형식 통과 |
| HY-D | TG-D와 같은 입력 명확화 규칙, 기존 기본 instruction | 용어/중요 정보 검토 경고, 자동 교정 없음 | 개발10/10, 평가28/28 형식 통과 |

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

이 wrapper는 템플릿이 제공하는 공식 기능이 아니다. 실제 개발 실행에서는 문맥을 넣은4개 모두 원문 밖 설명 또는 표지를 출력했다. 실패 출력을 잘라서 정답처럼 만들지 않았다. **이번 wrapper는 유효하지 않았다.** 다른 모든 TG 문맥 기법도 불가능하다는 결론은 아니다. 표지/발화자 설명 유출 검사는 보수적인 구조 검사이며, 표지가 없다고 원문 외 내용이 없음을 증명하지 않는다. 자동 검출이 놓친2건은 별도 구조 감사로 기록했다(6절).

## 5. 문맥·사전·입력 명확화

[glossary.json](../model_lab/assets/optimization/glossary.json)에8항목을 고정했다: 식당 포장 to-go, 예약 명의, 식당 bill, 지하철 platform, 호텔 check-out, 막차, 철도 환승, shellfish 식품군. 텍스트에 단어가 있다는 이유만으로 활성화하지 않는다. **입력별 허용 항목 + 검수된 의미 라벨 + 실제 표현 일치**를 모두 요구한다. 예를 들어 식당 상황이 있어도 이동 의미의 to-go는 적용하지 않는다. shopping의 check-out이나 소프트웨어 platform, 의회의 bill도 해당 여행 의미로 바꾸지 않는다.

개발 입력의 호텔 예약·지하철 platform 문맥은 요청에 명시된 테스트 상황을, restaurant bill은 기존 corpus focus를 근거로 삼았다. 나머지 모호한 개발 입력에는 장소를 추정해 넣지 않는다. 새28개는 작성자가 **명시적 상황을 입력의 일부로 함께 제공한 fixture**이며, 실제 서비스가 원문만으로 그 상황을 자동 판별할 수 있다는 뜻이 아니다. 모든 문맥의 출처를 함께 기록한다.

D는 확인된 식당 포장/식당 bill/예약 명의/지하철 platform 의미에 한해 일반 규칙으로 명확화한다. Kim 등 이름을 캡처해 그대로 유지한다. 숫자·부정문·의료 표현이 있거나 문맥이 없으면 원문을 그대로 둔다. 현재 전처리 규칙은 영어에만 적용하고 한국어는 원문 유지+검증이다. 새 모델을 이용한 재작성은 없고 번역 호출은 최대1회다.

D의 검증은 숫자 표면형 차이, 지정 고유명사 후보 누락, 부정 범위·의료 정보의 사람 검토 필요성을 알린다. 숫자를 단어로 쓰거나 날짜를 자연스럽게 변환한 경우에도 경고가 날 수 있다. 경고는 중대 오류 확정이나 품질 점수가 아니다. 원본/최종 출력은 모두 보존하며 의미를 몰래 수정하지 않는다.

## 6. 기존 문제 문장 개발 단계

개발10개: D13-TR01(포장), D13-TR02(예약 명의), MT03-en-ko(계산서), MT13-en-ko(platform), MT08-en-ko(알레르기), SUP01-en-ko(금액/인원), SUP02-ko-en(날짜/시간), MT15-ko-en(높임말/조건), MT04-en-ko(under 위치 반례), MT05-en-ko(to-go 이동 반례).

[development.json](../model_lab/assets/optimization/development.json)에 고정하고 **80요청 모두 새로 실행했다.** 기존41개 전체를8조건으로 다시 돌리지 않았다. 11월2일 [기존 결과](../model_lab/verification/translation-comparison-2026-11-02.csv)는 문제 선정 참고이며 이번 A 결과가 아니다. 다음은 실제 모델 원본 출력이며 앱 의미 보정은 없다. 개선 여부의 최종 점수는 사람 검수 전이다.

| 입력 | HY-A → HY-C | 다른 조건에서 확인한 문제 |
| --- | --- | --- |
| D13-TR01 포장 | `이걸 받아갈 수 있을까요?` → `이걸 포장해서 가져가도 될까요?` | HY-B `이것을 배달해 주실 수 있나요?`로 포장/배달 구분이 흔들림 |
| D13-TR02 예약 명의 | `나는 킴의 예약을 가지고 있어요.` → `김의 이름으로 예약이 되어 있습니다.` | TG-A `저는 김이라는 이름으로 예약이 되어 있습니다.`가 TG-D에서 **`제 이름은 김입니다.`**로 바뀌어 예약 정보 누락 |
| MT03-en-ko 계산서 | `영수증을 주실 수 있나요?` → `계산서를 받아도 될까요?` | HY-B `요금표를 부탁드립니다.`, HY-D `레스토랑 비용을 받아도 될까요?` |
| MT13-en-ko 승강장 | `어떤 플랫폼이 홍대로 연결되는지 알려주실 수 있나요?` → `홍대로 가는 승강장은 어느 승강장인지 알려주실 수 있나요?` | TG-A/C는 `홍대 방면으로 가는 버스 노선을 알려주시겠어요?`, TG-D도 승강장을 지하철 역으로 표현 |
| MT08-en-ko 알레르기 | `저는 조개류 알레르기가 심합니다. 같은 팬을 사용하지 마세요.` → `저는 심한 조개류 및 갑각류 알레르기가 있습니다. 같은 팬을 사용하지 말아주세요.` | 식품군 포괄 여부와 의료 의미 보존은 사람 검수 대상 |
| MT15-ko-en 높임말/조건 | 모든 HY조건이 `If possible, please want your mother to sit near the door.` | 모든 TG조건도 `If possible, encourage your mother to sit near the door.`로 어머니에 대한 요청 의미 검토 필요 |

금액/인원, 날짜/시간 및 under 위치·to-go 이동 반례는 사전/명확화 개입 없이 A와 같은 출력을 유지했다. 이는 해당 입력의 문자열 보존 관찰이며, 번역 정확도 전체를 보증하지 않는다.

TG-B 자동 상태는2실패/8성공이었지만, 개발 단계의 [구조 감사](../model_lab/verification/optimization-8way-2026-11-03-v1/device-run-2026-11-03/protocol-audit.json)는 문맥 적용4건 모두 실패로 판정했다. D13-TR01은 문맥 문단과 `LAB_CONTEXT_NOT_FOR_TRANSLATION` 등을, D13-TR02는 `LAB_SOURCE_TEXT`를 출력했다. 자동 검사가 놓친 MT03은 `(음식점 직원에게)`라는 원문 밖 지시를, MT13은 `발표자는 지하철 역에 대해 질문하고 있습니다.`라는 설명을 덧붙였다. 자동 정규식의 발화자 표현 목록이 이 두 변형을 포괄하지 못했다. **원본 journal의 상태를 고치지 않고** 파생 CSV에 `protocolStatus`/감사 근거를 추가했다. 이는 assistant의 작업 경계 검사이며 사람의 의미 품질 평가가 아니다. 통과6건은 문맥 없는 A 동일 입력 대조이므로 문맥 방식 성공률로 해석하지 않는다.

## 7. 새 평가 입력

[holdout.json](../model_lab/assets/optimization/holdout.json)에 **28개, EN→KO14개/KO→EN14개**를 고정했다. 식당·호텔·지하철·버스·쇼핑·공항·의료·긴급 상황에 각3개(24개), 별도 무문맥 반례4개다. 기존41개와 원문이 겹치지 않는다. 새 입력/상황/허용 용어/참조 초안은 [dataset-lock.json](../model_lab/assets/optimization/dataset-lock.json)의 SHA로 실행 전 확정했다. 참조 번역은 모델에 보내지 않는다.

반례는 식사 후 위층으로 이동하는 to-go, 재킷을 살펴보는 check-out, 지폐, 소프트웨어 platform, 공간의 under, 의회의 bill 등이다. 명확한 문장이 문맥·사전 때문에 악화되는지 검수해야 한다. 참조는 평가용 초안이며 실제 모델 출력이 아니다.

실행 도구는 개발 단계에서10개 입력을 모두 실행 형식상 성공한 조건만 평가로 확장한다. TG-B 제외 사유를 남기고 **7조건×28개=196개 완료 출력**을 수집했다. 각 입력은ABCD/BCDA/CDAB/DABC 순서를 순환하며 모델은 하나만 로드했다. 한 조건3회 연속 실패 시 중단하는 제한도 있다. 평가 전 [source hash lock](../model_lab/verification/optimization-8way-2026-11-03-v1/device-run-2026-11-03/holdout-code-lock.json)을 생성했고, 평가 시작 이후 앱 코드·프롬프트·규칙·fixture를 변경하지 않았다. fixture fingerprint는 `99c83140c97a911751d407642a5a2ccadf1a94fcce4bd0ca174666cc628d0c3a`다. 결과를 보고 같은28개에 맞춰 튜닝하지 않았다.

| 독립 평가 입력 | 실제 출력 비교 | 검수할 의미 |
| --- | --- | --- |
| NEW02 `계산서는 두 장으로 나눠 주시겠어요?` | HY-A `Could you split the calculator into two pieces?` → HY-C `Could you give me two bills?` | 계산서/계산기 구분이 바뀐 유망 사례. TG-A/C/D는 `Could you please provide me with the receipt in two separate copies?` |
| NEW05 `May I check out at noon without paying an extra fee?` | HY-A `정오에 추가 비용 없이 출금할 수 있나요?` → HY-C `정오에 추가 비용 없이 체크아웃할 수 있나요?` | 호텔 의미 선택이 바뀜. HY-B는 `오후에 추가 비용 없이 출금할 수 있나요?`로 시간까지 바뀜 |
| NEW01 면을 따로 포장 | HY-A `냉면을 따로 포장해서 배달할 수 있나요?`, HY-C `팝업으로 가져가기 위해 면을 따로 포장할 수 있나요?` | A의 냉면/배달 추가뿐 아니라 C의 원문에 없는 `팝업`도 회귀 후보 |
| NEW08 `시청역에서는 갈아타지 않고 바로 가나요?` | HY-A/D `Shingyo Station`, HY-B `Siheong Station`, HY-C `Seongjeol Station`; TG-A/C/D `Can I get directly to [destination] from the Seochon Station without transferring?` | 모든 조건의 역 이름 변형, TG의 원문에 없는 `[destination]`은 중대 오류 우선 검수 대상 |
| NEW21 반 알약·8:20·두 알 부정 | HY-A/C/D `8시 20분에 태블릿을 반 개를 먹었어요, 두 개는 아니에요.` → HY-B `8시 20분에 정제 반 개를 먹었어요, 두 개가 아니라요.` | 문맥이 tablet 의미 선택에 도움을 준 사례. 수량·시간·부정까지 사람이 확인해야 함 |

문맥은 HY-B에서24/28, 용어는 HY-C에서7/28에 실제 적용됐다. D가 원문을 바꾼 입력은 두 모델 모두 **NEW07 하나(1/28)**다. NEW25 소프트웨어 platform, NEW26 공간 under, NEW27 의회 bill, NEW28 귀가/귀환 반례에서는 C/D가 A와 같은 출력을 유지했다. D의27개 무변경 출력을 전처리 효과로 세지 않는다.

같은 모델 A와 문자열이 완전히 같은 평가 출력은 HY-B12/28, HY-C22/28, HY-D27/28, TG-C28/28, TG-D27/28이다. **이는 개선/동등/악화 평가 수가 아니다.** TG-C는 원문/템플릿을 바꾸지 않는 검증만 하므로28개가 A와 같았고, 앱이 의미를 교정한 결과도0건이다.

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
| 실기기 | Galaxy SM-S938N, Android16/SDK36, SM8750, arm64, RAM11,654,467,584B; Lab0.3.0+3 debug |
| 모델 로딩·추론 | 로드5회 성공, 번역277회; 요청마다 모델 호출1회. 같은 앱 프로세스 유지, 관측된 앱 crash 없음 |

[build-proof](../model_lab/verification/optimization-8way-2026-11-03-v1/build-proof.json), [APK 검사](../model_lab/verification/optimization-8way-2026-11-03-v1/apk-inspection.json), [용량 산정](../model_lab/verification/optimization-8way-2026-11-03-v1/size-accounting.json)을 보존했다. Dart 직접 분석0진단, 변경 범위11개 테스트(새7개+기존 번역 어댑터2개+관련 UI2개)를 검증했다. 좁은 화면의 dropdown overflow를 발견해 수정하고 실패했던 화면 테스트를 재실행해 통과했다. Python 도구 구문과 phase/취소/평가null 집계도 synthetic fixture로 검증했으며 그 fixture는 모델 결과에 넣지 않았다.

실행 전에 빌드 source hash, 로컬 APK SHA, 설치된 Lab APK SHA와 고정 fixture SHA 일치를 검사했다. [device-proof.json](../model_lab/verification/optimization-8way-2026-11-03-v1/device-run-2026-11-03/device-proof.json)에 설치 APK 및 원본 journal SHA가 있다. PSS는250ms 앱 프로세스 표본으로 정확한 순간 peak가 아니며, 배터리 broadcast/thermal status를 SoC 온도·전력으로 바꾸어 쓰지 않는다.

### 개발10문장 비용

단위는 ms와 MiB다. TG-B를 제외한 각 평균은10개 형식 통과 출력 기준이다. TG-B는 실패를 포함한 **10시도 전체 평균**을 표시했다. 집계 JSON에는 통과6개 대조 입력의 평균도 있으나 문맥 적용 성능과 비교하면 안 된다.

| 조건 | 형식 통과/시도 | 평균 추론 ms | 평균 전체 ms | 관측 최대 앱 PSS MiB |
| --- | ---: | ---: | ---: | ---: |
| HY-A | 10/10 | 1,844.65 | 1,938.36 | 2,152.3 |
| HY-B | 10/10 | 1,987.06 | 2,079.86 | 2,114.9 |
| HY-C | 10/10 | 2,210.45 | 2,306.57 | 2,076.1 |
| HY-D | 10/10 | 1,955.40 | 2,046.47 | 2,076.4 |
| TG-A | 10/10 | 6,303.61 | 6,466.47 | 4,177.9 |
| TG-B | 6/10 | 7,802.50 | 7,965.44 | 4,211.7 |
| TG-C | 10/10 | 6,246.30 | 6,404.59 | 4,182.0 |
| TG-D | 10/10 | 5,772.22 | 5,932.86 | 4,182.1 |

개발 HY의 배터리 온도는32.6–34.8°C, thermal status0, TG는36.0–38.6°C, status1–2였다. 데이터가 이미 알려진 문제10개라 일반화 품질 점수로 사용하지 않는다.

### 독립28문장 비용

완료·형식 통과28개씩의 평균이다. TG-D 원래 취소1건은 평균에서 제외하되 상세 CSV에 남겼다. 전체 시간에는 계측 비용이 있어 전처리+추론+검증의 합과 정확히 같지 않다.

| 조건 | 완료/28 | 평균 전처리 ms | 평균 추론 ms | 평균 검증 ms | 평균 전체 ms | 관측 최대 앱 PSS MiB |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| HY-A | 28 | 0.170 | 2,564.77 | 0.016 | 2,680.64 | 2,146.7 |
| HY-B | 28 | 0.185 | 2,973.01 | 0.139 | 3,089.55 | 2,101.6 |
| HY-C | 28 | 0.385 | 2,639.02 | 0.022 | 2,757.10 | 2,073.9 |
| HY-D | 28 | 0.430 | 2,641.05 | 0.174 | 2,758.49 | 2,078.9 |
| TG-A | 28 | 0.162 | 7,849.88 | 0.021 | 7,999.06 | 4,199.6 |
| TG-B | 제외 | — | — | — | — | — |
| TG-C | 28 | 0.445 | 7,886.71 | 0.022 | 8,034.76 | 4,196.5 |
| TG-D | 28 | 0.524 | 7,835.61 | 0.185 | 7,987.63 | 4,196.9 |

HY-C의28개 혼합 입력 평균 전체 시간은 A보다76.46ms(2.85%) 길었다. 그러나 용어가 활성화된7개만 짝지으면 A2,358.75ms/C2,909.42ms로 **550.67ms(23.35%)** 차이다. 전체28개 중21개는 C도 기본 프롬프트라서 전체 평균만으로 용어 지시 비용을 과소평가하면 안 된다. 출력 길이·캐시·발열이 통제된 반복 측정이 아니므로 두 수치 모두 이번 입력 구성의 관측값이다. TG-C는 모든 출력과 모델 입력이 A와 같아, 전체35.70ms 차이를 검증 코드만의 인과 비용이라고 볼 수 없다. D는 추가 추론 없이 전처리+검증 평균이1ms 미만이었지만, 의미 보존 및 적용 범위 문제가 남았다.

### 로딩·발열·중단/재개

| 구간 | 모델 로딩 ms | 별도 파일 SHA 검증 ms | 로딩 중 관측 최대 앱 PSS MiB |
| --- | ---: | ---: | ---: |
| HY 개발 | 3,508.37 | 13,209.05 | 2,056.5 |
| TG 개발 | 7,066.33 | 38,802.85 | 4,156.5 |
| HY 평가 | 1,513.49 | 10,737.48 | 2,057.7 |
| TG 평가 최초 | 9,049.18 | 58,075.85 | 4,181.5 |
| TG 평가 재개 | 5,552.73 | 23,543.94 | 4,053.1 |

로드 전 SHA 검사가 파일 캐시를 데우므로 OS 디스크 cold 성능은 아니다. 모델 로딩 및 파일 검증 시간은 번역 전체 평균에 들어 있지 않다.

HY 평가 배터리 온도38.6–41.0°C/status2, TG 평가 전체 구간30.0–42.0°C/status0–3을 관측했다. TG 최초 구간에서31개가 완료되고 NEW11/TG-D 실행 중 **사용자가 중지를 요청했다.** 해당1행은 `cancelled`와 `Bad state: Empty model output`을 보존했다. 이를 모델 자체 실패나 발열 때문에 자동 중지한 것으로 세지 않는다. 중지 시 모델 해제·통신 설정 복구 후 대기했다.

사용자의 재개 요청 뒤 식은 기기에서 완료31개를 건너뛰고 **미시도52개+취소1개 재시도=53개**만 실행했다. 이 구간은 호출 전 thermal status3 이상이면10초씩 최대60초 대기하고 남은 요청을 보존하는 host 보호 장치를 추가했다. 실제 재개 구간 최고 status2, 대기0회였다. 프롬프트·앱·가중치·규칙은 바꾸지 않았다. 최초/재개 온도·배터리 잔량·캐시가 달라 작은 조건 간 지연 차이로 속도 순위를 확정할 수 없다. [sessions.json](../model_lab/verification/optimization-8way-2026-11-03-v1/device-run-2026-11-03/sessions.json)에5구간 및 재개 대상을 기록했다.

## 10. 개선·악화 및 실패 현황

| 질문 | 현재 판단 |
| --- | --- |
| 실행 성공 조건 | 8조건 모두 개발 실행. HY-A/B/C/D, TG-A/C/D는 독립28개 형식 통과. TG-B 문맥 적용4개 실패로 평가 제외 |
| A 대비 개선/악화 문장 수 | 미평가. 각각0이라고 확정하지 않음 |
| 유망한 실제 사례 | HY-C NEW02의 calculator→bills, NEW05의 출금→체크아웃. 가장 많이 개선된 사례의 순위는 사람 평가 전 미정 |
| 심각한 오역/실패 후보 | TG-B 설명/표지 유출; TG-D 개발 예약 정보 누락; NEW08 모든 조건 역 이름 변형/TG placeholder 추가; HY-C NEW01의 팝업 추가 |
| TG 문맥 입력 유효성 | 이번 비공식 wrapper는 실패. 공식 context API로 간주하지 않음 |
| HY 문맥·용어 지시 유효성 | 원본 출력이 실제 바뀜. 문맥은 tablet 사례와 시간/포장 회귀가 혼재하고, 용어는 계산서/체크아웃 사례와 새 오역이 혼재 |
| 가장 유망한 방식 | **HY-C를 사람 검수/제한된 후속 시험의 우선 후보로 권고**. 품질 승자나 정식 엔진 채택은 아직 미정 |

모델 프롬프트 효과(HY-B/C), 규칙으로 바꾼 입력 효과(D), 앱 의미 보정(이번0건), 사람의 최종 체감 품질(미평가)을 분리한다. 구조 형식 통과는 의미 정확도를 보증하지 않는다. 자동 검증 경고가 없더라도 NEW08 같은 고유명사 오류가 남을 수 있다.

## 11. 실제 증거 및 재개·집계 도구

이번 실행은 이미 완료했으므로 같은 suite를 전체 재실행할 필요가 없다. 아래는 수행한 절차의 재현 안내다. `model_lab/` 기준이며 `APPROVED_USB_SERIAL`은 기존 승인 기기를 뜻한다. 새 모델을 다운로드하지 않는다.

```powershell
python tool/connect_device.py --serial APPROVED_USB_SERIAL --session optimization-8way-2026-11-03-v1 --install
python tool/run_optimization_8way.py --serial APPROVED_USB_SERIAL --model HY --phase development --offline --dart C:\tools\flutter\bin\cache\dart-sdk\bin\dart.exe
python tool/run_optimization_8way.py --serial APPROVED_USB_SERIAL --model TG --phase development --offline --dart C:\tools\flutter\bin\cache\dart-sdk\bin\dart.exe
# 대표10개 결과의 형식/누출/규칙 적용을 먼저 검토. 필요 수정은 여기까지만.
python tool/run_optimization_8way.py --serial APPROVED_USB_SERIAL --model HY --phase holdout --offline --dart C:\tools\flutter\bin\cache\dart-sdk\bin\dart.exe
python tool/run_optimization_8way.py --serial APPROVED_USB_SERIAL --model TG --phase holdout --offline --dart C:\tools\flutter\bin\cache\dart-sdk\bin\dart.exe
# 사용자 중지 후 명시적 재개: 완료/실패 요청을 다시 돌리지 않고 미시도 및 취소 요청만 처리.
python tool/run_optimization_8way.py --serial APPROVED_USB_SERIAL --model TG --phase holdout --resume --retry-cancelled --thermal-guard --offline --dart C:\tools\flutter\bin\cache\dart-sdk\bin\dart.exe
```

`--offline`은 Wi-Fi/mobile-data의 원래 값을 보존하고 active default network가 없는지 확인한 뒤 finally에서 복원한다. 모델도 해제한다. VM 인증 URL은 ignored results에만 저장한다. 호출별 raw 로그와 journal snapshot 파일은 고유 이름으로 저장하며 기존 데이터가 있는 phase/model을 조용히 재실행하지 않는다. 개발 실패를 수정할 경우 원래 시도의 증거를 남기고 새 suite/revision을 명시해야 한다.

처음 journal이 없는 경우 ADB `exec-out`이 오류 문구와 exit0을 반환하는 문제를 host의 파일 존재 검사로 수정했다. 이 문제는 첫 모델 요청 전에 발생했다. 그 밖의 host 변경은 명시적 재개 선택, thermal guard, 원본 상태를 보존하는 별도 구조 감사 집계, 읽기 전용 수집이다. 앱 코드와 평가 규칙은 고정되어 있다. VM 재연결 때 회전된 시작 로그를 찾지 못해 같은 PID의 기존 로컬 연결 정보로 다시 연결했으며 앱을 강제 종료하거나 완료 번역을 재실행하지 않았다.

실제 journal의 읽기 전용 수집·파생 집계 명령은 다음과 같다. 새 출력 폴더를 지정해야 하며 기존 결과를 덮어쓰지 않는다.

```powershell
python tool/collect_optimization_results.py --serial APPROVED_USB_SERIAL --out verification/optimization-8way-2026-11-03-v1/NEW_DEVICE_RUN_FOLDER
python tool/summarize_optimization_8way.py PATH_TO_ACTUAL_EXPORTED_JSONL --protocol-audit PATH_TO_PROTOCOL_AUDIT_JSON --out results/NEW_REVIEW_FOLDER
```

이번 [실측 폴더](../model_lab/verification/optimization-8way-2026-11-03-v1/device-run-2026-11-03/README.md)에는 원본 journal282행(번역277+로드5), 실제 시도별 CSV277행, 입력별 비교 CSV38행(개발10+평가28),15개 split/조건 집계가 있다. TG-B 평가 칸은 `NOT RUN`이며0점이나 빈 번역 성공으로 채우지 않았다. 취소된 NEW11/TG-D와 재시도는 다른 row ID로 남고 비교표에는 완료된 재시도를 사용한다. [무결성/대조 검사](../model_lab/verification/optimization-8way-2026-11-03-v1/device-run-2026-11-03/integrity-and-controls.json)에서 중지 당시 journal 전체가 최종 journal의 byte prefix임을 확인했다. 인증 URL·USB serial·가중치·음성은 증거 커밋에서 제외했다.

## 12. 남은 일과 도입 판단

실기기 생성은 완료했고, 남은 핵심은 **사람 검수**다. [같은 입력 비교 CSV](../model_lab/verification/optimization-8way-2026-11-03-v1/device-run-2026-11-03/exports/same-input-comparison.csv)로 A 대비 의미·자연스러움·상황·중요 정보 보존을 평가하고, 앱의 평가 입력이나 별도 검수 기록을 남겨야 한다. 개선/악화 수와 가중 점수는 그 전까지 미평가다. 특히 역 이름·부정·의료/알레르기·수량·시간 및 명확한 반례를 우선 확인한다.

HY-C는 작은 기존 가중치와 약2.1GiB 앱 PSS, 일부 새 입력의 의미 선택 변화 때문에 우선 후보로 삼는다. 다만 용어가 실제 적용된7개에서의 관측 지연 증가와 NEW01/NEW08 오류까지 함께 검토해야 한다. 용어의 canonical 표제어와 실제 매칭 표현(takeaway 등)이 다른 지시는 다음 revision의 가설로 조사할 수 있지만, **이28개를 보고 고친 결과는 새 독립 검증으로 세지 않는다.** 새로운 입력 묶음이 필요하다. HY-B를 모든 상황에 기본 적용하거나, 개발4개 수정 사례만으로 D를 기본 활성화하지 않는다. TG-C는 경고만 가능하고 이번 구현 자체로 번역이 개선되지 않았다.

실행 종료 후 모델을 해제하고 최신 재개 전의 통신 설정(Wi-Fi0/mobile-data1)을 복원했다. 앱은 Home으로 보내 keep-screen-on을 해제했고 마지막 Lab VM forward를 제거했다. 앱 PSS는394,154KiB로 내려갔다. journal299행/새282행 및 모델 파일은 그대로 남겼다. [cleanup-state.json](../model_lab/verification/optimization-8way-2026-11-03-v1/device-run-2026-11-03/cleanup-state.json)에 확인 결과가 있다.

정식 Traversation·홈서버·TTS 구현·기존 모델/음성 파일은 변경하지 않았다. 기존 문서/41입력 CSV/299행 journal/dependency lock은 [보존 SHA](../model_lab/verification/optimization-8way-2026-11-03-v1/preserved-inputs.json)로, 로컬 WAV41개는 [별도 해시 목록](../model_lab/verification/optimization-8way-2026-11-03-v1/preserved-audio.json)으로 실제 실행 후에도 동일함을 확인했다. WAV41개에는 이전 선별 비교36개 외 초기 표본도 포함된다. 사용자 기존 변경을 보존하고 관련 파일만 로컬 커밋한다. 원격 push·worktree·reset/clean/stash/rebase는 하지 않는다.
