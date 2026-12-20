# ECC для DICES

[Исходная версия ECC](https://github.com/affaan-m/ECC/tree/f3b439f4c137b8eaca6c733514e3b00314cdb05e) · [Лицензия MIT](ECC-LICENSE.txt)

Навыки доступны из корня проекта через `$имя-навыка`. Например, `$godot-testing` помогает подобрать проверки для изменений GDScript. Для отдельной проверки можно попросить Codex вызвать `ecc_gdscript_reviewer`. Агенты наследуют модель текущего сеанса.

## Навыки

* [godot-patterns](skills/godot-patterns/SKILL.md) · [источник](https://github.com/affaan-m/ECC/tree/f3b439f4c137b8eaca6c733514e3b00314cdb05e/skills/godot-patterns)
* [godot-testing](skills/godot-testing/SKILL.md) · [источник](https://github.com/affaan-m/ECC/tree/f3b439f4c137b8eaca6c733514e3b00314cdb05e/skills/godot-testing)
* [ecc-guide](skills/ecc-guide/SKILL.md) · [источник](https://github.com/affaan-m/ECC/tree/f3b439f4c137b8eaca6c733514e3b00314cdb05e/skills/ecc-guide)
* [verification-loop](skills/verification-loop/SKILL.md) · [источник](https://github.com/affaan-m/ECC/tree/f3b439f4c137b8eaca6c733514e3b00314cdb05e/.agents/skills/verification-loop)
* [change-impact](skills/change-impact/SKILL.md) · [источник](https://github.com/affaan-m/ECC/tree/f3b439f4c137b8eaca6c733514e3b00314cdb05e/.agents/skills/change-impact)
* [tdd-workflow](skills/tdd-workflow/SKILL.md) · [источник](https://github.com/affaan-m/ECC/tree/f3b439f4c137b8eaca6c733514e3b00314cdb05e/.agents/skills/tdd-workflow)
* [strategic-compact](skills/strategic-compact/SKILL.md) · [источник](https://github.com/affaan-m/ECC/tree/f3b439f4c137b8eaca6c733514e3b00314cdb05e/.agents/skills/strategic-compact)
* [context-budget](skills/context-budget/SKILL.md) · [источник](https://github.com/affaan-m/ECC/tree/f3b439f4c137b8eaca6c733514e3b00314cdb05e/skills/context-budget)

## Агенты

Конфигурации адаптированы под Codex, Godot 4.8 и проверки DICES. Источник указан в заголовке каждого файла. При обновлении сохраняйте правила проекта из [AGENTS.md](../AGENTS.md), изолированный режим интерфейса `--qa` и отсутствие жёсткой привязки к модели.

* [ecc_architect](../.codex/agents/ecc_architect.toml) — Assess game architecture, boundaries, data flow, and long-term design tradeoffs.
* [ecc_docs_researcher](../.codex/agents/ecc_docs_researcher.toml) — Documentation specialist that verifies APIs, framework behavior, and release notes.
* [ecc_explorer](../.codex/agents/ecc_explorer.toml) — Read-only codebase explorer for gathering evidence before changes are proposed.
* [ecc_gdscript_reviewer](../.codex/agents/ecc_gdscript_reviewer.toml) — Review Godot scenes and GDScript for correctness, lifecycle, typing, signals and performance.
* [ecc_performance_optimizer](../.codex/agents/ecc_performance_optimizer.toml) — Profile Godot frame time, rendering, allocations and simulation cost in DICES.
* [ecc_planner](../.codex/agents/ecc_planner.toml) — Plan DICES features and refactors in independently testable steps.
* [ecc_reviewer](../.codex/agents/ecc_reviewer.toml) — PR reviewer focused on correctness, security, and missing tests.
* [ecc_silent_failure_hunter](../.codex/agents/ecc_silent_failure_hunter.toml) — Trace silent failures, error handling and fallback paths in saves, loading and game actions.
* [ecc_tdd_guide](../.codex/agents/ecc_tdd_guide.toml) — Design and run GDScript tests for rules, seeded runs, save round-trips and UI behavior.

Глобальные настройки Codex, хуки, MCP-серверы и сторонние плагины в этот набор не входят.
