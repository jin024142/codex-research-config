# Codex Research Config

Codex Cloud에서 여러 연구 프로젝트에 공통으로 사용할 수 있는 연구용 전역 지침 및 스킬 설정 저장소입니다.

## 포함된 스킬 모음

| 원본 | 고정 리비전 | 설치 범위 |
| --- | --- | --- |
| [ARS-Codex](https://github.com/Imbad0202/academic-research-skills-codex) | `75340519f3679592a1a1033726448616ab5322f0` (v3.24.6) | academic-research-suite 1개 |
| [Nature Skills](https://github.com/Yuan1z0825/nature-skills) | `53cecc0d65c9a0113bd34e00e1e0567c8c38f60e` | 스킬 24개 + nature-shared 지원 패키지 |
| [Supervisor-Skills](https://github.com/HKUSTDial/Supervisor-Skills) | `30759eb2fb907f7263cbae40e2d9720f5294a526` | skills/ 아래 핵심 스킬 10개 |

각 원본을 Git submodule로 참조합니다. 원본 소스는 이 저장소에 중복 저장하지 않으며, 지정한 commit을 GitHub에서 받아옵니다. 원본 저장소의 LICENSE 및 저작권 고지가 적용됩니다. ARS-Codex: CC BY-NC 4.0, Nature Skills: Apache-2.0, Supervisor-Skills: CC BY-NC-SA 4.0.

## 설치

Linux 기반 Codex Cloud 환경에서 이 저장소를 체크아웃한 뒤 실행합니다.

```bash
bash setup.sh
```

스크립트는 기록된 정확한 submodule 리비전을 받아 각 전체 스킬 디렉터리를 `$HOME/.agents/skills/`에 복사합니다. Nature의 공유 패키지와 각 스킬의 파일 구조도 보존합니다. 기존 설치와의 충돌을 발견하면 덮어쓰지 않고 오류를 알립니다. `skills/` 아래 직접 작성한 스킬은 기존처럼 전역 디렉터리에 연결합니다.

스크립트는 저장소 루트의 `AGENTS.md`도 `$CODEX_HOME/AGENTS.md`(기본값: `$HOME/.codex/AGENTS.md`)에 설치합니다. 기존 전역 파일이 있다면 그 내용은 보존하고 관리되는 구역만 추가 또는 갱신합니다. `AGENTS.override.md`가 활성화되어 있으면 그 파일을 변경하지 않고 경고합니다. 새 Codex 작업부터 공통 지침과 현재 프로젝트의 `AGENTS.md`가 함께 적용됩니다.

수행에 Python 3.8 이상, Git 및 GitHub 네트워크 접근이 필요합니다. 개별 스킬의 추가 Python, Node.js, R 의존성, API 인증 및 선택적 hook은 자동으로 설치하거나 활성화하지 않습니다. 각 스킬의 공식 문서를 확인하십시오.

새 Codex 대화에서 `$academic-research-suite`, `$nature-statistics`, `$pre-submission-reviewer` 등을 호출하고 인식을 확인합니다. 환경의 실제 런타임이 사용자 수준 스킬을 지원해야 하며, CLI에서는 `/skills`로 확인할 수 있습니다.

## Codex Cloud에서 재사용

1. 재사용 가능한 Cloud 환경을 생성 또는 편집합니다.
2. 이 저장소를 연결하고 GitHub 접근을 허용합니다.
3. 설치 스크립트로 이 저장소 루트에서 `bash setup.sh`를 실행하도록 구성합니다.
4. 설치 결과를 검토하고 환경을 Publish합니다.
5. 새 Cloud 작업에서 전역 지침과 스킬 인식을 확인합니다.

이는 프로젝트 공통 Agent Skills 등록 방식이며, 계정 전역 플러그인 설치와는 다릅니다. 현재 Cloud 작업의 VM이 유실되어도 저장소의 고정 리비전과 스크립트를 이용해 다시 설치할 수 있습니다.

## 업데이트

원본 스킬을 업데이트할 때는 submodule의 새 commit을 검토하고 저장소에서 그 리비전을 커밋합니다. 설치 대상에 기존 버전이 있다면 이를 검토하고 백업/이동한 후 다시 `bash setup.sh`를 실행하십시오. 기존 스킬 폴더를 자동 삭제하지 않습니다.
