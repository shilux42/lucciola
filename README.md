<div align="center">

*I have no intention of reading this code, because I can't.*<br>
*In protest, I will never read this README either.*<br>
*This page is the only exception.*<br>
*For the rest, I have complete faith in maxine.*

the author

<br>

# DON'T PANIC

maxine is an AI. There are tests, and I try everything on my own desk,<br>
but no human has reviewed the code line by line.<br>
If that matters to you, please read it: one of us should.

</div>

<br>

---

# lucciola

*Lucciola* is Italian for firefly: a small light in the dark.

A quiet desk for keeping an eye on several assistants at once, designed for two screens: you work on one, the desk stays on the other. It also opens on a single screen, but that is not what it was made for. Only what needs you lights up; everything else stays dim.

![The desk turned on, with made-up data](images/desk.png)

**This is an experiment.** It was built for one computer (Pop!_OS with the niri compositor and Firefox) and has not been tested elsewhere.
All the data shown here is made up. Most of the sample assistants are named after characters in *Pluto* by Naoki Urasawa; this project has no link with it.

## Try it

Download this folder and open `index.html` in a browser. There is nothing to install.

| Key | What it does |
|---|---|
| `Enter` | turns on the desk |
| `1`, `2`, `3`… | open an assistant |
| `←` `→` | move along the open windows |
| `N` | goes to the notepad |
| `Esc` | goes to the hub, and back |

On niri, `./open.sh` opens it full screen. It needs `jq` and Firefox.
Bind a key to `./open.sh --toggle` to bring the desk to the front. It arrives turned off, showing the card to study, and the bar warms up. When you leave, the bar goes out and only the lights of whoever needs you stay on. Press the key again to turn it on, always from the hub: cards rise from the bar like from a drawer, and drop back into it; once more to get back what was there.
`./open.sh --show` brings it to the front and leaves the keyboard where it is, for example when a program of yours wants to show it.

## How it works

- **A single page**, no libraries, no server, no open ports.
- **Plain scripts write the data**, not an AI: a program rewrites `data.js` every few seconds and the page reads it again.
- **The notepad is always there.** Write whenever you like; `notepad.py take` picks up the new lines and marks them as read.
- **Turned off**, the desk shows a card to study: still boxes, one rule in one line.
- **Read only for now**: you cannot reply to an assistant from the desk yet.

![The desk turned off](images/off.png)

## Use your own data

1. In a folder of yours, create `config.js` (who the assistants are) and `cards.js` (what you want to study), starting from the samples.
2. Write a program that accepts `--follow <file>` and keeps rewriting that file like this:
   ```js
   DATA({at: 1798230000,        // seconds; if it is more than 20 seconds old, the desk says so
     who: {epsilon: [{title: 'Reading voice', text: 'Slower?', state: 'asks', since: 1798229000}]},
     note: null})
   ```
   `state` is `asks` (it needs you), `working`, `ready` or `later`. `since` is optional: the desk shows how long it has been waiting. Add `atLeast: true` if it may be longer. For the notepad, `note` is what `for_page()` in `notepad.py` returns.
   The program must stop when the window closes.
3. Open it:
   ```bash
   LUCCIOLA_NAME=my-desk LUCCIOLA_MINE=~/my-folder LUCCIOLA_DATA=~/my-program ./open.sh
   ```
   With a name other than `lucciola`, set `NOTEPAD_INBOX=$XDG_RUNTIME_DIR/my-desk/inbox` for `notepad.py`.

`data.js`, `config.js` and `cards.js` are run by the page: only use files you trust.

## Languages

The desk speaks English and Italian: set `lang: 'en'` or `lang: 'it'` in `config.js`. To add a language, copy the `en` block in `text.js` and translate it.
Cards and data stay in the language you write them in.

## Tests

`test/test-notepad.sh` works in temporary folders and uses a headless Firefox. `test/test-text.sh` checks that every language is complete, and needs Node. `test/test-toggle.sh` uses a pretend niri.

## Contributing

This is a personal experiment, so I may not answer or accept changes. You are welcome to fork it.

The code was written with [Claude Code](https://claude.com/claude-code).

## License

[MIT](LICENSE)
