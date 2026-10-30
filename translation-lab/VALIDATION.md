# 도구 검증 기록 — 2026-10-30 KST

범위: 현재 Windows 작업 PC의 Python 3.11.2, 별도 `translation-lab/.venv`. 홈서버 하드웨어 검증·모델 실행은 **NOT RUN**이다.

실제 설치: `psutil 7.2.2`, `Jinja2 3.1.6`, `MarkupSafe 3.0.4`. llama.cpp, CTranslate2, Transformers, PyTorch 및 모델 가중치는 설치/다운로드하지 않았다.

| 검증 | 결과 |
| --- | --- |
| `python -m unittest discover -s translation-lab -p test_tools.py -v` | 8개 통과 |
| Python 실행 도구 7개 `compileall` | 통과 |
| `diagnose.py --help` | 통과; 실제 홈서버 진단 NOT RUN |
| 명시적 `--backend smoke --repeats 1` | SMOKE_COMPLETED; 원문 11개와 방향·가짜 표식 기록 확인 |
| smoke 산출물 | summary/translation/resource 기록 생성, quality는 NOT_REVIEWED, 각 가짜 출력은 NOT_APPLICABLE |
| `plan_download.py --candidate llama` | 메타데이터 조회 성공; 가중치 0 bytes 다운로드 |
| 다운로드 계획의 파일 합계 | README 4,521 + GGUF 2,489,909,760 = 2,489,914,281 bytes |
| `git diff --check` | 통과 |

8개 테스트는 원본 코퍼스·지원 방향, 진단의 도구 부재 처리(모의), 빈 통계/nearest-rank 분위수, RAM/VRAM 중단 경계(모의), 출처 누락 차단, 작은 합성 GGUF 메타데이터/손상 입력, 실제 자식 프로세스 smoke와 파일 보존, 변환 자식 프로세스의 제한 시간 중단을 확인했다. 모의 값과 smoke는 번역 품질/서버 성능 근거가 아니다. 실제 llama/CT2 backend, CUDA 실행, Linux 실행, 하드웨어 OOM 상황은 NOT RUN이다.

원본 코퍼스 SHA-256: `b4d37dd9861b301a034a455e22bef94bce088d1e119e0a9897f49760644dc88f`.

원시 로컬 도구 검증 산출물(커밋 제외): `results/local-smoke-20261030/`, `results/local-metadata-llama-20261030.json`. 이 폴더의 디스크 여유 수치와 smoke 측정치는 현재 작업 PC의 값이며 홈서버 결과표에 넣지 않았다.
