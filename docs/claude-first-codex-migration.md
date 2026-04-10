# CLAUDE 정본 프로젝트를 Codex에 연결하는 마이그레이션 규칙

## 목적

- `CLAUDE.md`와 `.claude/*`가 실제 최신인 프로젝트를 Codex에서도 무리 없이 쓰게 만드는 공용 마이그레이션 규칙을 남긴다.
- Claude용 문서와 Codex용 문서를 사람이 따로 관리하는 구조를 피한다.
- 다른 프로젝트에서도 같은 방식으로 바로 적용할 수 있게 최소 구현 규칙과 체크리스트를 제공한다.

## 이 규칙이 필요한 상황

- 실제 정본이 Cursor rule이 아니라 `CLAUDE.md`, `.claude/skills/*`, `.claude/agents/*` 쪽으로 이미 넘어간 프로젝트
- Codex를 같이 쓰고 싶지만 `AGENTS.md`, `.codex/`, `.agents/skills`가 없거나 오래된 프로젝트
- 수동 복붙 운영을 하면 곧 drift가 날 것이 뻔한 프로젝트

## 한 문장 원칙

- **Claude 문서를 Codex용으로 다시 쓰지 말고, Codex가 Claude 정본을 직접 읽게 만든다.**

## 구조를 쉬운 말로

| 하고 싶은 일 | 기본 위치 | 쉬운 설명 |
| --- | --- | --- |
| 항상 기억해야 하는 상위 정책 | `CLAUDE.md` | 프로젝트의 헌법 |
| 반복 절차 실행 | `.claude/skills/*` | 백업, 배포, push 같은 런북 |
| 역할별 작업 기준 | `.claude/agents/*` | 분류기, 리뷰어, 작성자 같은 역할 playbook |
| Codex 진입점 | `AGENTS.md` | Codex가 먼저 보는 입구 |
| Codex 프로젝트 설정 | `.codex/config.toml` | 어떤 문서를 읽고 어떤 승인 정책을 쓸지 정함 |
| 위험 명령 가드 | `.codex/rules/*.rules` | 실행해도 되는지, 물어볼지, 막을지 정함 |
| 추가 안전장치 | `.codex/hooks.json` | rules로 부족한 부분을 한 번 더 막음 |

## 표준 마이그레이션 규칙

### 1. 정본은 Claude 쪽으로 고정한다

- 아래 세 가지를 정본으로 본다.
- `CLAUDE.md`
- `.claude/skills/*`
- `.claude/agents/*`
- 기존 `AGENTS.md`, `.cursor/rules`, `.cursorrules` 같은 파일은 정본이 아니라 브리지, 참고자료, legacy인지 먼저 분명히 정리한다.

### 2. `AGENTS.md`는 장문 규칙집이 아니라 얇은 입구로 둔다

- 가장 좋은 방법은 `AGENTS.md -> CLAUDE.md` symlink다.
- symlink가 애매한 환경이면 얇은 포인터 파일로 둔다.
- 핵심은 `AGENTS.md`에 별도 규칙 본문을 길게 복사하지 않는 것이다.

예시:

```md
# AGENTS.md

이 프로젝트의 정본 작업 규칙은 `CLAUDE.md`이다.
먼저 `CLAUDE.md`를 읽고 따른다.
```

### 3. Codex가 `CLAUDE.md`를 직접 읽게 설정한다

- `.codex/config.toml`에 `project_doc_fallback_filenames = ["CLAUDE.md"]`를 넣는다.
- 이렇게 해야 `AGENTS.md`가 없거나 얇더라도 Codex가 `CLAUDE.md`를 instruction source로 읽을 수 있다.

예시:

```toml
approval_policy = "on-request"
project_doc_fallback_filenames = ["CLAUDE.md"]
```

### 4. `.claude/skills/*`는 최대한 그대로 재사용한다

- Codex 쪽에서는 `.agents/skills`를 보기 때문에, 내용 복붙 대신 경로만 연결한다.
- 추천 방식은 `.agents/skills -> ../.claude/skills` symlink다.
- 같은 skill을 두 군데에서 손으로 수정하는 구조는 만들지 않는다.

### 5. `.claude/agents/*`는 기본적으로 playbook으로 본다

- 모든 Claude agent를 Codex native custom agent로 바꾸려 하지 않는다.
- 먼저 문서형 playbook으로 읽게 두고, 정말 이득이 큰 경우만 native custom agent로 승격한다.

Codex custom agent 후보 기준:

- 책임이 좁다
- 입력/출력 계약이 명확하다
- 부작용이 적다
- 반복적으로 명시적 spawn 가치가 있다

일괄 변환을 피해야 하는 경우:

- bash 실행과 운영 절차가 중심이다
- 거의 같은 writer 역할이 여러 개로 쪼개져 있다
- 상위 skill이 오케스트레이션하는 내부 단계에 가깝다

### 6. 기존 규칙은 성격에 따라 분해해서 옮긴다

- Cursor나 다른 도구의 rule 한 파일이 Codex에서 그대로 한 파일로 대응되지는 않는다.
- 아래처럼 역할별로 나눠 넣는 게 안정적이다.

| 규칙 성격 | 넣을 위치 | 예시 |
| --- | --- | --- |
| 항상 지켜야 하는 정책 | `CLAUDE.md` | 승인 전 배포 금지, MCP 우선 확인, 문서 동기화 필수 |
| 정해진 순서의 절차 | `.claude/skills/*` | 백업 후 배포, push 후 노트 업데이트 |
| 실행 자체를 막거나 확인할 명령 | `.codex/rules/*.rules` | `git restore`, 직접 `supabase functions deploy`, `psql` |
| 환경별 기본값 | `.codex/config.toml` | approval policy, fallback filename |
| 보조 차단/리마인드 | `.codex/hooks.json` | 금지 명령 2차 차단, 후속 업데이트 알림 |

### 7. 머신별 경로는 repo가 아니라 로컬 설정에 둔다

- Obsidian vault 경로 같은 절대경로는 프로젝트 repo에 넣지 않는다.
- 이런 값은 사용자 로컬 `~/.codex/config.toml`에 둔다.
- 이유는 사람마다 경로가 다르고, repo에 넣으면 다른 머신에서 바로 깨질 수 있기 때문이다.

### 7-1. 프로젝트별 MCP 서버는 로컬 `.codex/config.toml`로 제한할 수 있다

- 모든 MCP 서버를 글로벌 `codex mcp add`로 넣을 필요는 없다.
- 프로젝트마다 다른 키/서버가 필요하면, repo의 `.codex/config.toml`에 `[mcp_servers.<name>]`를 직접 두는 방식이 더 안전하다.
- 이 방식이면 해당 저장소에서만 MCP가 보이고, 다른 프로젝트에는 같은 서버나 키가 따라붙지 않는다.
- 시크릿은 repo에 직접 적지 말고 `.env.local` 또는 shell env에서 읽는 wrapper script를 통해 연결한다.

예시:

```toml
sandbox_mode = "workspace-write"

[sandbox_workspace_write]
writable_roots = [
  "/absolute/path/to/your/ObsidianVault"
]
```

## 하지 말아야 할 것

- `CLAUDE.md`와 `AGENTS.md`를 둘 다 사람이 직접 장문 편집하는 구조
- `.claude/skills`를 복사해 `.agents/skills`에 별도 보관하는 구조
- `.claude/agents/*.md`를 전부 자동 변환해서 Codex custom agent로 억지 승격하는 구조
- 예전 `.cursor/rules`나 `.cursorrules`에 새 정책을 계속 추가하는 구조
- 머신별 절대경로를 repo의 `.codex/config.toml`에 그대로 커밋하는 구조

## 프로젝트 적용 체크리스트

- [ ] `CLAUDE.md`가 실제 최신 정본인지 확인
- [ ] `.claude/skills/*`와 `.claude/agents/*` 중 정본이 맞는지 확인
- [ ] 오래된 `AGENTS.md`, `.cursor/rules`, `.cursorrules`를 정본에서 제외
- [ ] `AGENTS.md`를 symlink 또는 얇은 포인터로 정리
- [ ] `.codex/config.toml`에 `project_doc_fallback_filenames = ["CLAUDE.md"]` 추가
- [ ] `.agents/skills`를 `.claude/skills`로 연결
- [ ] 위험 명령 목록을 `.codex/rules/*.rules`로 정리
- [ ] 정말 필요한 경우에만 `.codex/hooks.json` 추가
- [ ] 머신별 경로는 `~/.codex/config.toml`로 분리
- [ ] `readlink`, `codex execpolicy check` 등으로 실제 동작 검증

## 최소 구현 예시

```bash
ln -s CLAUDE.md AGENTS.md
mkdir -p .agents
ln -s ../.claude/skills .agents/skills
```

```toml
# .codex/config.toml
approval_policy = "on-request"
project_doc_fallback_filenames = ["CLAUDE.md"]
```

```rules
# .codex/rules/project.rules
prompt git push
prompt ./scripts/edge_backup.sh
prompt ./scripts/edge_deploy.sh
forbidden git restore
forbidden git checkout --
forbidden supabase functions deploy
```

## 검증 방법

- `AGENTS.md`가 실제로 `CLAUDE.md`를 가리키는지 확인
- `.agents/skills`가 실제로 `.claude/skills`를 가리키는지 확인
- `codex execpolicy check`로 `prompt`와 `forbidden`이 기대대로 나오는지 확인
- 외부 경로가 필요하면 로컬 `~/.codex/config.toml` 기준으로 실제 create/read/delete를 한 번 검증

## 이 규칙을 쓸 때의 기본 판단

- **정본은 적게, 브리지는 얇게, 가드는 실행단에 둔다.**
- Codex용 문서를 또 하나의 정본으로 키우기 시작하면 결국 다시 drift가 난다.
- 먼저 direct-read와 symlink로 해결하고, 정말 필요한 경우에만 native Codex 기능으로 좁게 래핑한다.

## 작업 내역

- Claude 중심 프로젝트를 Codex에서도 쓰기 위한 공용 규칙을 다른 프로젝트에서도 재사용 가능하도록 일반화했다.
- 정본, 브리지, 실행 가드, 로컬 머신 설정을 각각 어디에 두어야 하는지 한 문서로 정리했다.
- 실제 적용 시 필요한 최소 파일 구조와 검증 절차까지 포함했다.
- Codex 가드는 정본을 다시 쓰는 대신, 선언형 설정과 얇은 브리지로 유지하는 방향을 기본값으로 삼았다.

