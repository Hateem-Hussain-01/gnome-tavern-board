# VIDEO SCRIPT — Gnome Tavern Board demo (target: under 3 minutes)

Record AFTER the testnet deploy works and the first note is live. Record
the screen (no facecam needed); narrate in clear English. One continuous
take per shot; edit out pauses.

## Shot list

| # | Time | What is on screen | Narration (say this) |
|---|---|---|---|
| 1 | 0:00–0:20 | `web/index.html` open in the browser, board visible with 2–3 live notes | "This is Tavern Board — an on-chain notice board for the Gnome Tavern, built for the Gnome Tavern Hackathon on Gno.land. Anyone can pin a quest, a shout, an offer, or a request for help — and the whole board lives on the Onyx testnet." |
| 2 | 0:20–0:50 | The gnoweb realm page: Content tab showing the board; scroll through notes | "The board is a single Gno realm. There is no backend server — the notes, authors and likes are on-chain state, and this page is rendered by the realm's own Render function." |
| 3 | 0:50–1:20 | gnoweb Source tab: `tavernboard.gno` (PostNote / LikeNote / DeleteNote); then the repo on GitHub, README visible | "The code is one realm file plus tests — PostNote, LikeNote, DeleteNote — with rules enforced on-chain: 280 characters, four categories, one like per address, only the author can delete. All public on GitHub." |
| 4 | 1:20–2:10 | **Live demo — the proof shot.** gnoweb Actions tab → PostNote → type a fresh note ("Demo note: the tavern is open — 4 Dec 2026") + category `shout` → sign with Adena (testnet) → wait for confirmation → reload Content tab → the new note is on the board, newest first | "And it works live. I will pin a note right now from the browser… and there it is — on the board, on testnet, newest first." |
| 5 | 2:10–2:35 | Terminal: `gno test ./...` passing (5 tests); quick scroll of `tavernboard_test.gno` | "Five unit tests cover posting, reading, cleaning, deleting and rendering, and they pass before every deploy." |
| 6 | 2:35–2:55 | Back to the web frontend; filter buttons (Quests / Shouts) working; end card with repo + realm links on screen | "A static page reads the live board too, and filters by category. Tavern Board — a small, working piece of the tavern, on-chain. Links are in the description. Thank you." |

## Recording checklist

- [ ] Deploy done, first note already live (so shot 1 is not empty)
- [ ] Adena wallet on Onyx testnet, funded with test GNOT, ready before recording
- [ ] A second note idea ready for the live post (shot 4) — do not improvise the text
- [ ] Browser zoom 110–125% so code and the board are readable on video
- [ ] No mnemonics, passwords or private keys visible at any point — check the terminal history before shot 5
- [ ] Export ≤ 3 min, 1080p; upload as unlisted/public YouTube; paste the link in SUBMISSION.md
- [ ] Do NOT upload or submit anything to DoraHacks from this recording session — submission is the main agent's step
