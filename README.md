# 🍺 Gnome Tavern Board

An on-chain notice board for the Gnome Tavern — built solo for the **Gnome
Tavern Hackathon** (Gno.land, on DoraHacks), on the Gno.land **Onyx testnet**.

Anyone can pin a note to the tavern wall — a **quest**, a **shout**, an
**offer of help**, or a **request for help** — and anyone except the author
can like a note once. Authors can take their own notes down. The board is a
single Gno realm: notes, authors (`g1…` addresses), categories and likes
live on-chain, and `Render()` turns them into the Markdown page gnoweb shows.

**No funds are held or moved by this realm.** Posting and liking only cost
gas, so there is nothing here that can lose anyone's money.

- **Live realm (testnet):** `https://onyx.testnets.gno.land/r/g1y4ljdrgaqjtpghjxzd6u0w4ktj3mmkwm9y4mge/tavernboard` — *realm path reserved; goes live on testnet after the faucet + deploy step, see DEPLOY.md*
- **Frontend:** `web/index.html` — a static reader (live board via testnet RPC, with a gnoweb fallback) + how-to-post. No build step.
- **Hackathon:** https://dorahacks.io/hackathon/gnome-tavern/detail — submissions close **18 Dec 2026, 01:00 UTC (06:00 PKT)**.

## Realm API

| Function | What it does |
|---|---|
| `PostNote(text, category) int` | Pin a note (1–280 chars; category `quest` / `shout` / `offer` / `help`); returns the note ID. Max 200 notes. |
| `LikeNote(id)` | Like a note once per address; you cannot like your own note. |
| `DeleteNote(id)` | Remove a note — author only. |
| `GetNote(id) Note` / `ListNotes() []Note` / `NoteCount() int` / `TotalLikes() int` | Free read-only views. |
| `Render(path string) string` | Markdown board, newest first; `…/quest` etc. filters by category. |

Rules enforced on-chain: text length, category whitelist, one like per
address, author-only delete, 200-note cap. Newlines are stripped on post so
one note cannot break the board's layout.

## Try it

**In the browser (Adena wallet):** open the live realm link above →
*Actions* tab → `PostNote` → sign. Get test GNOT at
https://faucet.gno.land first.

**From the terminal:**
```sh
gnokey maketx call \
  -pkgpath "gno.land/r/g1y4ljdrgaqjtpghjxzd6u0w4ktj3mmkwm9y4mge/tavernboard" \
  -func "PostNote" \
  -args "Brave souls wanted for the dragon's cave." -args "quest" \
  -gas-fee 5000ugnot -gas-wanted 5000000 \
  -chainid onyx-1 -remote https://rpc.onyx.testnets.gno.land:443 \
  <your-key-name>
```
Like: `-func "LikeNote" -args "1"`. Delete your own: `-func "DeleteNote" -args "1"`.

## Develop

Prerequisites: Go 1.25+, Gno toolchain built from source (see DEPLOY.md —
the binary installer is broken on some machines because its GNOROOT is
baked to a CI path).

```sh
export PATH="$HOME/gopath/bin:$HOME/go/bin:$PATH" GOPATH=$HOME/gopath GOROOT=$HOME/go
cd realm
gno fmt ./...
gno lint ./...
gno test ./...        # 5 unit tests
gnodev .              # local devnet + gnoweb at http://localhost:8888
```

## Project layout

```
realm/                # the Gno realm (the genuine Gno component)
  tavernboard.gno
  tavernboard_test.gno
  gnomod.toml
web/                  # static frontend reader (no build step)
  index.html
DEPLOY.md             # exact testnet deploy steps
SUBMISSION.md         # DoraHacks submission pack
VIDEO-SCRIPT.md       # demo video script + shot list
```

## Author

Muhammad Hateem Hussain (Eman) — solo build. Original work, no copyrighted
assets, no fake teammates.
