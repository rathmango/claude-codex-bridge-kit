# claude-codex-bridge-kit

`CLAUDE.md`, `.claude/skills/*`, `.claude/agents/*`를 정본으로 쓰는 프로젝트를 Codex에서도 drift 없이 연결하기 위한 공용 브리지 레포다.

## 목표

- Claude 정본 프로젝트를 Codex에 붙일 때 매번 같은 실수를 반복하지 않게 한다.
- `CLAUDE.md`와 `AGENTS.md`를 이중 정본으로 키우는 구조를 피한다.
- `.claude/skills`와 `.agents/skills`를 복붙하지 않고 연결 기반으로 재사용한다.
- 새 프로젝트에 최소 파일 세트와 검증 절차를 바로 적용할 수 있게 한다.

## 한 문장 원칙

- **Claude 문서를 Codex용으로 다시 쓰지 말고, Codex가 Claude 정본을 직접 읽게 만든다.**

## 이 레포에 들어있는 것

- [docs/claude-first-codex-migration.md](/Users/mingyu/Library/Mobile%20Documents/com~apple~CloudDocs/250610_enhanz/claude-codex-bridge-kit/docs/claude-first-codex-migration.md)
  - 공용 마이그레이션 규칙과 체크리스트
- [scripts/bootstrap_bridge.sh](/Users/mingyu/Library/Mobile%20Documents/com~apple~CloudDocs/250610_enhanz/claude-codex-bridge-kit/scripts/bootstrap_bridge.sh)
  - 대상 프로젝트에 최소 브리지를 생성하는 설치 스크립트
- [scripts/verify_bridge.sh](/Users/mingyu/Library/Mobile%20Documents/com~apple~CloudDocs/250610_enhanz/claude-codex-bridge-kit/scripts/verify_bridge.sh)
  - 적용 상태를 빠르게 확인하는 검증 스크립트
- [templates/AGENTS.md](/Users/mingyu/Library/Mobile%20Documents/com~apple~CloudDocs/250610_enhanz/claude-codex-bridge-kit/templates/AGENTS.md)
  - symlink를 못 쓸 때 쓰는 얇은 포인터 템플릿
- [templates/.codex/config.toml](/Users/mingyu/Library/Mobile%20Documents/com~apple~CloudDocs/250610_enhanz/claude-codex-bridge-kit/templates/.codex/config.toml)
  - 최소 Codex 설정 템플릿
- [templates/.codex/rules/project.rules](/Users/mingyu/Library/Mobile%20Documents/com~apple~CloudDocs/250610_enhanz/claude-codex-bridge-kit/templates/.codex/rules/project.rules)
  - 위험 명령 가드 템플릿
- [examples/claude-first-project](/Users/mingyu/Library/Mobile%20Documents/com~apple~CloudDocs/250610_enhanz/claude-codex-bridge-kit/examples/claude-first-project)
  - 실제 브리지 형태를 보여주는 최소 예제

## 빠른 시작

대상 프로젝트에 이미 `CLAUDE.md`와 `.claude/skills/`가 있다고 가정한다.

```bash
git clone <this-repo>
cd claude-codex-bridge-kit

./scripts/bootstrap_bridge.sh /path/to/target-project
./scripts/verify_bridge.sh /path/to/target-project
```

symlink를 쓰기 어려운 환경이면 포인터 파일 모드도 가능하다.

```bash
./scripts/bootstrap_bridge.sh --pointer /path/to/target-project
```

## 기본 생성물

- `AGENTS.md -> CLAUDE.md` symlink
- `.agents/skills -> ../.claude/skills` symlink
- `.codex/config.toml` 기본 파일
- `.codex/rules/project.rules` 기본 파일
- `.codex/hooks.json` 기본 파일

기본값은 안전하게 `기존 파일이 없을 때만` 생성한다.

## 언제 별도 레포로 쓰는가

- runtime memory처럼 특정 기능 문서화가 아니라, 프로젝트 전체 에이전트 운영 브리지를 여러 repo에 재사용하고 싶을 때
- Claude/Codex를 같이 쓰는 방식 자체를 템플릿화하고 싶을 때
- `AGENTS.md`, `.codex/`, `.agents/skills`, hooks, rules를 한 번에 가져오고 싶을 때

## 핵심 원칙

- 정본은 적게 둔다.
- 브리지는 얇게 둔다.
- 가드는 실행단에 둔다.
- symlink와 direct-read로 먼저 해결하고, native 기능 래핑은 정말 필요한 범위만 쓴다.

## 검증된 흐름

이 레포의 예제는 아래 구조를 보여준다.

```text
CLAUDE.md
.claude/skills/*
.claude/agents/*
AGENTS.md -> CLAUDE.md
.agents/skills -> ../.claude/skills
.codex/config.toml
.codex/rules/project.rules
```

## 다음 확장 포인트

- `codex execpolicy check` 출력 비교용 스모크 테스트
- Claude/Codex 공용 hook 샘플
- Cursor legacy rule에서 브리지 구조로 옮기는 변환 체크리스트
- 여러 preset 지원
