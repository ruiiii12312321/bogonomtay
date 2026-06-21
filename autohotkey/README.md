# bogonomtay

# Nôm Tày Smart Keyboard (AutoHotkey v2)

Offline Windows input method prototype for typing Nôm Tày Unicode characters using Vietnamese-style Latin input.

## Files

- [main.ahk](file:///d:/autohotkey/main.ahk): app + GUI + input hook
- [dictionary.json](file:///d:/autohotkey/dictionary.json): Latin → Nôm Tày candidate list
- [config.json](file:///d:/autohotkey/config.json): hotkeys + toggles

## Run

1. Install AutoHotkey v2.
2. Double-click `main.ahk`.
3. Press `Ctrl+Alt+N` (default) to enable/disable.

## How conversion works

- While enabled, the app watches what you type.
- When you press a delimiter (Space/Enter/Tab or punctuation), the last word is looked up in `dictionary.json`.
- If there are multiple candidates, a small popup appears and you press `1..9` to select.

## Update dictionary

- Use the GUI (Latin + Nôm Tày → Add Entry), or edit `dictionary.json` and press `Ctrl+Alt+R` to reload.

