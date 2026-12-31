# Writing Assistant for Windows

A lightweight Windows tray app that checks your spelling and grammar **inline, in any app**, including Slack, Teams, Outlook, browsers and Notepad. It can also rewrite your text with AI (Claude) in a professional tone, right where you're typing.

- **One small `.exe`, nothing to install.** Runs on any Windows 10/11 PC (uses the built-in .NET Framework 4.8).
- **Inline underlines as you type.** Red for spelling/grammar, blue for style.
- **Fix in place.** Hover a mistake and click the suggestion, or click the round button for **Auto-fix**.
- **✨ Make professional.** One click (or `Ctrl+Alt+F`) rewrites your message with Claude and replaces it in the text box.
- **Built for chat.** Never flags Slack syntax: `:emoji:`, `@mentions`, `#channels`, links and `` `code` ``.
- **Works with Claude as an MCP tool.** Claude Code / Claude Desktop can call the checker before posting a message.

> Not affiliated with Slack, Microsoft or Anthropic.

---

## Install

1. Download `WritingAssistant.exe` from the [latest release](../../releases/latest).
2. Put it somewhere permanent, e.g. `%LOCALAPPDATA%\Programs\WritingAssistant\`.
3. Double-click it. A ✓ icon appears in the system tray.
   - The exe isn't code-signed, so Windows SmartScreen may warn the first time: click **More info → Run anyway**.
4. It starts automatically with Windows from then on. To turn that off, untick **Start with Windows** in the tray menu, or **Start automatically when Windows starts** in **Settings…**.

## How to use

| What you want | How |
|---|---|
| See mistakes | Just type. After a short pause, mistakes are underlined in the app you're typing in. |
| Fix one mistake | Hover the underline → click the green suggestion. |
| Fix everything | Click the round button next to the text box → **✓ Auto-fix**. |
| Fix spelling & grammar with AI, keeping your words and tone | Round button → **✨ Fix**. |
| Make it professional | Round button → **✨ Professional**, or press `Ctrl+Alt+F`. |
| Paraphrase (Professional, Friendly, Shorter, Simple, Creative…) | Round button → **Rewrite…** |
| Synonyms | In the editor window, double-click any word. |
| Undo any fix | `Ctrl+Z` in your app. |

**Hotkeys:** `Ctrl+Alt+G` opens the check / Auto-fix card, and `Ctrl+Alt+F` rewrites with AI in place.

**Where it's active:** tray icon → **Inline checking**: *In all apps* (default), just the apps you tick (Slack, Claude desktop, Microsoft Teams, Outlook, Chrome, Edge, WhatsApp, Discord), or *Off* (hotkeys only). Password fields, password managers, terminals and Windows security screens are always skipped.

**Choose the buttons:** tray icon → **Quick menu buttons**. Untick any of Auto-fix, Fix, Professional, the list of mistakes, Rewrite…, Open editor or Settings to hide it from the card.

## AI setup (optional)

The AI features use **Claude through [Claude Code](https://claude.com/claude-code)**, so they run on your own Claude plan (Pro, Max, Team or Enterprise). No API key is needed.

1. Install Claude Code.
2. Tray icon → **Settings…** → **Sign in** (or **Sign in with company SSO**).
3. Pick a model (Opus for best quality, Haiku for speed).

AI fixes are **professional by default**. Untick *Make messages professional when fixing with AI* in Settings to only fix mistakes and keep your tone.

## Use it from Claude (MCP)

The exe doubles as an MCP server (`--mcp`), exposing two tools:

- `check_spelling_grammar`: lists issues with suggestions plus a corrected version of the text
- `add_to_dictionary`: adds names and jargon to your personal dictionary

Register it with Claude Code:

```bash
claude mcp add writing-assistant --scope user -- "C:\path\to\WritingAssistant.exe" --mcp
```

## How it works

- **Finding the text box:** Windows UI Automation reads the focused text field and the on-screen position of each word. For Chromium/Electron apps (Slack, Teams, browsers) the app first wakes their accessibility tree. If an app hides its text, the button sits on the window and reads the text via the clipboard when clicked.
- **Underlines:** drawn on a transparent, click-through overlay window.
- **Fixing in place:** selects the exact range via UI Automation and pastes the replacement. Your clipboard is restored afterwards.
- **Spelling & grammar:** [LanguageTool](https://languagetool.org) public API.
- **Synonyms:** [Datamuse](https://www.datamuse.com/api/) API.
- **AI rewrites:** Claude, via `claude -p` with no tools and no MCP servers.

## Privacy

- Text you type in watched text boxes is sent to **LanguageTool** for checking. Turn inline checking off (tray menu) for sensitive work, or limit it to *selected apps*.
- AI rewrites send the text to **Anthropic** under your own Claude account.
- Password fields are never read. Nothing is stored except your settings (registry, `HKCU\Software\SlackSpellCheck`), your personal dictionary (`%APPDATA%\SlackSpellCheck\dictionary.txt`) and an activity log.

## Activity log

Tray icon → **Open activity log** shows what the app has been doing: when it started (by Windows at sign-in or by hand), sleep/wake, which app's text box it's watching, each check (length, number of issues, time taken), fixes applied, AI rewrites with their **token usage** (input/output, cache, API-equivalent cost and a running total for the day), LanguageTool rate limits and any errors. The token count also shows after each AI rewrite. It never records the text you type.

The log is at `%APPDATA%\SlackSpellCheck\app.log` and rolls over to `app.old.log` at 1 MB.

## Build from source

No Visual Studio or NuGet needed, only the C# compiler that ships with Windows:

```powershell
git clone https://github.com/jamsheerply/writing-assistant.git
cd writing-assistant
.\build.ps1
```

This produces `WritingAssistant.exe` from `SlackSpellCheck.cs` (a single C# file targeting .NET Framework 4.8).

## Customize it

The whole app is one file, `SlackSpellCheck.cs`, so changes are easy to find:

- **Which apps are checked:** the default app list and the "Zoho Desk only" browser rule (search for `ZohoDesk` and `OnZohoDesk`).
- **Where the button sits:** `PlaceBadge`, plus `FindComposer` (Slack) and `ActionRow` (Claude desktop).
- **AI prompts and models:** the `Claude.Rewrite` calls for **Fix** and **Professional**.
- **Spell-check service:** swap the LanguageTool URL for your own server if you host one.

Edit the file, run `.\build.ps1`, and run the new `WritingAssistant.exe`.

## Limitations

- The free LanguageTool API allows about 20 checks a minute, so checks run at most every 3 seconds.
- Live checking covers fields up to 6,000 characters.

## License

[MIT](LICENSE). You can download, install, modify, redistribute and even sell this software, including in your company, as long as you keep the copyright and license notice. It is provided as is, with no warranty.
