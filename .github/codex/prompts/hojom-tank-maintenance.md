You are the senior engineer maintaining the Höjom Tank game repository.

Work only in this checked-out repository. First inspect the project structure, existing game code, build workflows, and documentation. Then implement and verify the highest-priority Windows edition requirements below, preserving the Android edition and existing behavior:

1. Main menu must have clear, working "O‘YINNI BOSHLASH" and "CHIQISH" controls.
2. During gameplay provide a pause control. The pause screen must offer "DAVOM ETISH", "BOSH MENYU", and "CHIQISH". Pausing must freeze gameplay timers, enemies, projectiles, and effects.
3. Win/game-over screens should offer restart, main menu, and exit controls.
4. Keep keyboard controls and fullscreen toggle; ensure UI scales cleanly on common 24-inch and 27-inch monitor resolutions.
5. Provide a proper Windows installer using Inno Setup, installing the game, creating Start Menu shortcuts and a desktop shortcut enabled by default, and using the game's tank icon. Do not claim the installer works unless the workflow actually builds it.
6. Add/maintain a Windows GitHub Actions workflow that builds the executable and Setup.exe and uploads both as artifacts.

Engineering rules:
- Inspect before editing; avoid duplicating existing features.
- Make minimal, coherent changes; do not rewrite unrelated Android code.
- Add or update tests where practical. Run Python syntax checks and any available tests.
- Check installer paths, icon generation order, Inno Setup syntax, and workflow YAML consistency.
- Update README with accurate build/download instructions.
- Never place secrets or API keys in repository files or logs.
- If a requirement cannot be completed or verified in this runner, state that clearly in your final report.
- Do not deploy or publish a GitHub Release. The workflow will open a reviewable pull request for the owner.
