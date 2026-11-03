# Traversation — HY-C 정식 통합 · 2026-11-03

사용자 결정에 따라 정식 번역 엔진을 **HY-C: Hy-MT2 1.8B Q4_K_M + 검증된 terminology 지시**로 확정했다. Model Lab이나 새 비교 실험을 만들지 않았으며 기존 실측 자료를 수정하지 않았다. 이번 검증은 코드·정적 분석·소수 모의 테스트다. 새 정식 APK 빌드·설치·실기기 추론/음성 확인은 수행하지 않았다.

## 실제 호출 경로

`main.dart`의 정식 번역 화면 `ReferenceTranslator`와 기존 `InterpreterPage`는 `ConversationController` → `TranslationConfiguration.create()` → **`HyCTranslationEngine`**를 사용한다. 단독 `TranslationController`의 기본 엔진도 같다. debug/release 모두 동일하며 서버 선택·환경변수·토큰·네트워크 fallback을 읽지 않는다. 엔진은 Android 로컬 파일 검증 뒤 `ModelSource.path`로만 모델을 연다.

- `flutter_app/lib/translation/hy_runtime.dart`: Model Lab과 같은 llamadart0.17.4, native0.8.0-1, CPU4threads, context2048, gpuLayers0, mmap, max256, seed42, temp0.7/topK20/topP0.6/penalty1.05. embedded Hunyuan template SHA도 일치해야 한다.
- `hy_terminology.dart` 및 `assets/translation/hy-c-glossary.json`: 검수된8항목과 **동일한 HY-C 프롬프트**. 원문과 모델 출력을 의미 보정하지 않으며 번역당 추론1회다.
- 사용자가 HY-C 설정에서 **표현의 뜻을 직접 확인한 경우에만** 해당 sense와 실제 표현이 일치하는 용어를 지시에 넣는다. 위치·관심사·이전 대화에서 장소나 뜻을 추정하지 않는다. 선택은 화면 세션에만 존재하고 기본값은 모두 해제다. 선택하지 않았거나 맞는 표현이 없으면 Model Lab HY-C와 같이 공식 기본 번역 지시를 사용한다. 주제가 바뀌면 확인 항목을 다시 검토한다.
- STT·TTS는 기존 `VoiceService`를 유지한다. 입력 방향을 요청 시 고정하고, 읽기는 반대 언어를 사용한다. 취소/화면 종료 시 오래된 출력과 자동 읽기를 폐기하며, 네이티브 작업 종료 전에 모델 메모리를 해제하지 않는다.

## 기존 모델 재사용

검증 파일은 `Hy-MT2-1.8B-Q4_K_M.gguf`, **1,133,080,448B**, SHA-256 `dc5f44fcf1fa496ee7ad725982c0c8c553a4de00259b53af84c4b89fb0c06699`, revision `a0c709d9fac510f2c807aa3af52872340dc37a4a`다. APK에는 가중치를 넣지 않고 URL 다운로드 기능도 제공하지 않는다.

Android의 **기존 GGUF 파일 선택**은 로컬 파일 선택기(`EXTRA_LOCAL_ONLY`)를 열고 이미 있는 파일을 앱 전용 `files/translation-models/`로 복사한다. 임시 파일의 크기/SHA가 맞아야 atomic rename으로 반영하며, 실패/취소 시 기존 정상 모델은 유지한다. 모델이 없거나 다르면 정상 안내를 표시하고 추론·가짜 결과·자동 다운로드를 만들지 않는다. 최초 로드 전에 전체 SHA를 다시 확인한다. ARM64 Android/API26 이상만 지원한다.

Model Lab과 정식 앱은 Android sandbox가 다르므로 Lab 내부 경로를 직접 읽을 수 없다. 이미 보유한 GGUF를 휴대폰의 공유 저장소로 복사한 뒤 선택해야 한다. 원본이 Lab 내부에만 있으면 승인된 USB 개발 환경에서 **그 기존 파일을 복사해 준비**한다. 새 모델을 받을 필요는 없고 Lab 원본은 삭제하지 않는다. 이번 작업에서는 연결 기기나 모델 파일을 조작하지 않았다.

## 제거·보존 범위

서버 HTTP 클라이언트, 서버 계약·토큰 제공자·Pairing 상태, 8자리 UI, 수동 Bearer UI, 서버 모드/환경변수, 서버 전용 테스트와3개 전용 문서를 참조 확인 후 제거했다. 과거 HTTPS QA 보고서는 당시 기록임을 표시하고 폐기한 실행 명령을 제거했다. 연구·실측 보고서는 과거 근거로 보존하며 현재 제품 경로를 이 문서로 안내한다.

공통 HTTP·보안 저장 패키지와 다른 기능의 권한/외부 링크는 유지했다. 번역 서버 전용 계약은 다른 소비자가 없음을 확인했다. 예전 보안 저장소 항목은 새 앱에서 읽거나 쓰지 않으며, 학습 데이터 보존을 위해 포괄 삭제·설정 초기화를 하지 않았다. 이전 인증 파일의 backup 제외 규칙은 보호 목적으로 유지하고 큰 로컬 모델도 backup/기기 전송 대상에서 제외했다. 학습·단어장·언어·음성·학습 위치 저장 키와 저장 로직은 바꾸지 않았다.

기존 dirty/untracked 파일 중 제거 대상의 원문을 포함한 작업 전284개 파일은 `output/hyc-integration-backup-20261103T090941Z/files/`에 SHA manifest와 함께 보존했다. 백업은 커밋하지 않는다. 관련 없는 사용자 변경은 작업 트리에 남긴다. 다른 홈서버 프로젝트·프로세스·배포에는 접근/변경하지 않았다. Model Lab의 코드·실험 결과는 변경하지 않았고 원격 push도 하지 않는다.

## 검증과 휴대폰 최소 확인

관련 **13개 고유 테스트**를 확인했다: 새 HY-C9개(단위7+정식 화면2), 기존 대화·통역3개와 표현 직접 저장1개. 모의 런타임은 실제 번역 품질 평가가 아니다. 정식 화면 테스트가 실제 `HyCTranslationEngine`을 거쳐 용어 지시·양방향/STT/TTS·서버 UI 부재·기존 설정 보존을 확인한다. 로컬 추론 테스트는 HTTP 생성 자체를 금지한 영역에서 실행한다. 누락/불일치 모델은 추론0회, 정상 요청은1회, 잘린 출력/취소된 출력은 결과로 채택하지 않는다.

`dart analyze lib test tool`은 오류·경고·info0개로 통과했다. 변경한 Android Kotlin2개도 기존 캐시의 Android/Flutter 클래스로 정적 컴파일을 통과했다. 기존 사용자 UI/현지화 변경을 커밋과 분리한 후보 소스에서도 정적 분석과 정식 화면·직접 저장 테스트를 확인했다. Gradle/APK 빌드, 실기기 검증, 전체 E2E는 하지 않았다.

```powershell
# flutter_app/에서; 테스트는 필요한 이름만 골라 실행해도 된다.
C:\tools\flutter\bin\cache\dart-sdk\bin\dart.exe analyze lib test tool
flutter test --no-pub test/hy_c_integration_test.dart --timeout 45s
flutter test --no-pub test/translation_test.dart test/conversation_test.dart --name "both microphone buttons|typed translation joins|two microphones finalize" --timeout 45s
```

휴대폰에서는 다음만 추가 확인한다. 기존 앱을 삭제하거나 데이터를 초기화하지 않는다.

1. 기존 GGUF를 가져온 뒤 네트워크를 끄고 정식 통역 화면에서 EN→KO/KO→EN 텍스트 번역. HY-C 표시가 있고 Pairing/토큰/서버 설정이 없는지 확인.
2. HY-C 설정에서 확실한 용어 뜻만 확인해 적용하고, 선택하지 않은 모호한 뜻이 강제되지 않는지 확인. 모델 누락/잘못된 파일은 별도 테스트 설치에서 안내만 확인.
3. 마이크 → 번역 → 반대 언어 읽기, 언어 전환·중지·화면 이탈. STT/TTS 제공자는 별도로 인터넷이 필요할 수 있다.
4. 기존 학습 진도·단어장·언어·음성 설정이 유지되는지 확인.

이번에는 APK 빌드·실기기 검증을 하지 않았으므로 Android 파일 선택/실제 모델 로딩과 발화·청취는 위 확인이 남아 있다.
