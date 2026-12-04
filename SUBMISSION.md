# SUBMISSION PACK — Gnome Tavern Hackathon (DoraHacks)

**Do NOT submit from a subagent.** Browser sign-in / submission on
DoraHacks is the main agent's step, after Eman confirms. Pakistan
eligibility is UNCONFIRMED — the rules say "worldwide except sanctioned /
restricted jurisdictions" and Pakistan is not named either way; confirm
with the organiser if the form asks.

## Title

**Gnome Tavern Board — an on-chain notice board for the Gnome Tavern**

(48 characters.)

## Short description (for the DoraHacks form)

> An on-chain notice board for the Gnome Tavern: pin a quest, a shout, an
> offer of help, or a request for help, and like the notes the tavern
> values. One Gno realm on the Onyx testnet — notes, authors and likes live
> on-chain, the board renders natively in gnoweb, and a static web page
> reads it live. No funds are held or moved, so there is nothing to lose.
> Built solo in Gno.

(≈ 330 characters — trim to the form's limit if needed.)

## Long description (if the form asks)

The Gnome Tavern needed a wall. Tavern Board is a single Gno realm deployed
on the Onyx testnet that gives it one: anyone can pin a note — quest,
shout, offer, or help wanted — and anyone except the author can like a note
once. Authors can take their own notes down. Every note, author (`g1…`
address), category and like is on-chain state, persisted after each
transaction, and the realm's `Render()` function turns the board into the
Markdown page that gnoweb displays — so judges can read it and post to it
from the gnoweb Actions tab with an Adena wallet, with no other frontend
needed. A small static page (`web/index.html`) also reads the live board
from the testnet RPC and shows the `gnokey` commands for posting.

Why a board, not something bigger: a solo builder in 14 days, in a new
language, ships best by keeping the on-chain surface small and correct.
The realm holds no funds and moves no money, so it cannot lose anyone's
money; its rules (280-character limit, category whitelist, one like per
address, author-only delete, 200-note cap) are enforced on-chain and
covered by 5 unit tests run with `gno test`, plus a local `gnodev` run
before the testnet deploy. It is a real shared-state dApp, not a demo
counter: the board is only interesting because many people can write to it.

Built solo by Muhammad Hateem Hussain (Pakistan) with the Gno toolchain
built from source. Original work; no copyrighted assets.

## Links (fill in after deploy)

- Live realm (gnoweb, Onyx testnet): https://onyx.testnets.gno.land/r/g1y4ljdrgaqjtpghjxzd6u0w4ktj3mmkwm9y4mge/tavernboard
- Frontend: <GitHub Pages / Vercel URL for web/index.html>
- Public repo: https://github.com/Hateem-Hussain-01/gnome-tavern-board
- Demo video: <YouTube link — see VIDEO-SCRIPT.md>
- Deploy tx hash: <from DEPLOY.md>

## What to attach / paste in the form

- Live deployment link: the gnoweb URL above (testnet).
- Public code repo: the GitHub URL above (README has setup, test, deploy).
- Genuine Gno component: `realm/tavernboard.gno` (+ tests).
- Demo video: per VIDEO-SCRIPT.md (show the testnet deployment working).
- Short description: above.
- No PDF deck is required for this hackathon.

## Prize note (for Eman, not for the form)

Upfront pool is $10,000 across 16 projects on every source (1st $2,000,
2nd $1,000, 14 × $500 Builder Awards). Total-pool figures conflict:
$40,000 (DoraHacks/Facebook) vs $20,000 (aggregators) — the official page
could not be fetched (HTTP 405), so neither total is verified. Retention
money is not counted on. Realistic target: a $500 Builder Award.
