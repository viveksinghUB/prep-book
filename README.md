# Prep Notebook

A single-page notebook for coding-interview prep: patterns, problems, notes, hints, code, "try again" flags, a daily solve graph, spaced-repetition flashcards, and Claude to discuss problems and suggest similar ones.

**Mac app:** download `PrepNotebook.dmg` from the [latest release](https://github.com/viveksinghUB/prep-book/releases/latest), open it, and drag **Prep Notebook** into Applications.

**Or in a browser:** https://viveksinghub.github.io/prep-book/

Both come with the NeetCode 150 roadmap and a dynamic-programming starter list already loaded.

### First launch of the Mac app

The app isn't signed with a paid Apple Developer ID, so macOS blocks it the first time. Open it once, then go to **System Settings → Privacy & Security**, scroll down, and click **Open Anyway** next to "Prep Notebook". Or run this once in Terminal:

```sh
xattr -dr com.apple.quarantine "/Applications/Prep Notebook.app"
```

## Features

- **Topics → patterns → problems.** Each pattern has concept notes and links. Each problem has status (To do / Solved / Try again / Mastered), difficulty, a "found it tough" flag, problem and solution links, hints, key insight, notes and code.
- **Similar-problem ladders.** On any problem, "Find similar problems" asks Claude for 10–13 real LeetCode problems in three tiers (same skeleton, more states, hard) and files the ones you pick under it.
- **Discuss with Claude.** A chat per problem. Claude sees your notes and code, and coaches with hints instead of handing over solutions. Chats are saved with the problem.
- **Flashcards.** Problems and pattern notes as cards, scheduled by spaced repetition. Decks: due now, try again, tough, current pattern, all solved.
- **NeetCode 150 roadmap.** One click ("+ NeetCode 150 roadmap" in the sidebar) adds all 150 problems grouped into 18 concepts, with a map of which concept builds on which, progress per concept, and what is ready next. Problems you already have are linked in, not duplicated. The list lives in `nc150.json` and is embedded in the page.
- **Daily solve graph.** A GitHub-style grid of problems solved per day, with streaks.

## Your data

Everything is saved on your device (browser storage, or the Mac app's own storage); nothing is sent anywhere except Claude requests. Use **Settings → Download backup** regularly, and **Import a backup** to move to another browser or computer.

## Claude features

Add an Anthropic API key in **Settings** (create one at https://console.anthropic.com). The key is stored only in your browser and sent only to `api.anthropic.com`, through the official Anthropic TypeScript SDK. Requests use `claude-opus-5-5` and are billed to your API account.

## Run locally

It's one static page. Serve the folder with any static server, for example:

```sh
python3 -m http.server 8000
```

then open http://localhost:8000.

## Development

`mac/` holds the Mac app: a small Swift program that shows the page in a native window (`main.swift`), the icon drawing (`make-icon.swift`), and `build-app.sh`, which builds `mac/dist/Prep Notebook.app` (Apple Silicon + Intel) and `mac/dist/PrepNotebook.dmg` using only Apple's Command Line Tools.


`app.html` is the source. It is also published as a claude.ai artifact, where storage and Claude come from the artifact runtime instead. After editing it, run `./build.sh` to regenerate `index.html`.
