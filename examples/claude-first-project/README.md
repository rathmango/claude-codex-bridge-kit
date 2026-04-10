# Example: claude-first-project

이 예제는 Claude 정본 프로젝트가 Codex 브리지를 어떻게 붙이는지 보여준다.

보여주려는 핵심:

- `CLAUDE.md`가 정본이다.
- `AGENTS.md`는 얇은 브리지다.
- `.agents/skills`는 `.claude/skills`를 복붙하지 않고 연결한다.
- `.codex/config.toml`과 `.codex/rules/project.rules`는 실행 설정과 가드를 분리한다.

