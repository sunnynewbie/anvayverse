# Project Rules & Agent Execution Protocol

Welcome to the **Anvay / BhaktiVaani** codebase. All agent actions must strictly conform to the governing rule sets in `.agents/rules/`:

1. **[Command Execution & Environment Governance](.agents/rules/command-execution-and-environment.md)**:
   - **Never chain `cd`**: Do not compound commands with `cd <dir>; <cmd>` or `cd <dir> && <cmd>`. Use CLI flags (e.g. `npm --prefix`, `git -C`, or relative paths from workspace root).
   - **Windows SDK Lock Protection**: Understand that `flutter.bat` spins indefinitely in `shared.bat` if write access to `C:\flutter\bin\cache\*.lock` is restricted. Use `BypassSandbox: true` when SDK lock acquisition is needed, or recommend local terminal execution.
   - **Subagent Delegation**: Leverage focused autonomous subagents for parallel, multi-component tasks.

2. **[Strict Secret Obfuscation & Credentials Governance](.agents/rules/secrets-and-credentials.md)**:
   - Zero hardcoded secrets, connection strings, or cloud API tokens in code or committed documents.
   - All runtime keys must use environment variables loaded via `.env` or system environment.
   - Run `python scripts/scan_secrets.py` prior to branch pushes.
