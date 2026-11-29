# Rule: Command Execution & Environment Governance

**Scope**: All terminal commands, build tasks, test runners, and script executions across the workspace (`application/`, `server/`, `scrapper/`, `packages/`, `scripts/`).

---

## 1. Absolute Directives (Zero Exceptions)

### 1.1 Never Chain `cd` with Sibling Commands
- **Rule**: Never run chained statements that change directory before executing a command (e.g., `cd application; flutter test ...`, `cd server && npm start`).
- **Why**:
  1. Each command runs in a new process session on Windows PowerShell; working directory state does not persist across tool calls.
  2. In PowerShell, chaining with `;` or `&&` does not cleanly propagate the working directory to child process trees (such as batch scripts, Dart subprocesses, or node daemons), leading to relative path resolution failures and silent hanging.
  3. Errors in the first command can muffle or corrupt the exit status of the subsequent command.
- **Enforced Alternatives**:
  - Use CLI-native directory flags:
    - Git: `git -C application status` (never `cd application; git status`)
    - NPM / Node: `npm --prefix server start` or `npm --prefix server test`
    - Python: `python scrapper/scripts/sync_katha_to_mongo.py` from repository root
    - Dart / Flutter: execute target relative to current working directory without chained directory switches.

---

### 1.2 Awareness of Windows Batch Script Locks (`flutter.bat`, `shared.bat`)
- **Rule**: Recognize that `C:\flutter\bin\internal\shared.bat` contains an internal file-descriptor spinlock:
  ```batch
  :acquire_lock
  2>NUL (
    CALL :subroutine %* 2>&3 9> "%cache_dir%\flutter.bat.lock" || GOTO acquire_lock
  )
  ```
- **Why**: In Standard Sandbox Mode (`BypassSandbox: false`), write operations outside the workspace (including `C:\flutter\bin\cache\flutter.bat.lock` and `lockfile`) are denied by OS permissions. Because errors are redirected to `2>NUL` and followed by `|| GOTO acquire_lock`, running `flutter` under restricted permissions causes an **infinite busy-wait retry loop** that never produces output and never terminates.
- **Enforced Approach**:
  - Do not blindly run repeated sandboxed `flutter` commands if the SDK cache is locked.
  - For tasks requiring SDK lock acquisition outside the workspace, request/use `BypassSandbox: true` or recommend running the test suite in the user's interactive terminal.

---

### 1.3 Prefer Subagents for Complex, Multi-Step Workflows
- **Rule**: When executing complex, exploratory, or multi-component investigations, dispatch focused **subagents** rather than executing long compounding shell scripts.
- **Why**: Subagents run with clean, isolated context windows, inspect and edit code directly, and report back verifiable structured findings without polluting the main conversation session or getting caught in process race conditions.

---

### 1.4 Single-Command, Auto-Approvable Shapes
- Avoid shell substitutions: avoid `$(...)`, backticks, or variable interpolations where a literal path or clean invocation suffices.
- Avoid piping long chains when a single script or direct file read can inspect the data deterministically.
- Always provide clear, accurate 2–5 word noun phrases for `toolSummary`.
