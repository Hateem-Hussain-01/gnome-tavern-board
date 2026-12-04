# DEPLOY.md — Gnome Tavern Board on the Onyx testnet

Target network: **Onyx testnet**, chain-id `onyx-1`,
RPC `https://rpc.onyx.testnets.gno.land:443`
(latest endpoint: `https://rpc.latest.testnets.gno.land:443`).
Live realm after deploy:
`https://onyx.testnets.gno.land/r/g1y4ljdrgaqjtpghjxzd6u0w4ktj3mmkwm9y4mge/tavernboard`

## 0. Toolchain (one time, already done on the build VM)

```sh
# Go 1.25.4 (gno needs >= 1.25; the repo's go.mod may pull a newer toolchain)
curl -fsSL -o /tmp/go1.25.4.linux-amd64.tar.gz https://go.dev/dl/go1.25.4.linux-amd64.tar.gz
tar -C $HOME -xzf /tmp/go1.25.4.linux-amd64.tar.gz
export PATH=$HOME/go/bin:$PATH GOPATH=$HOME/gopath GOROOT=$HOME/go
# NOTE: GOPATH must NOT be $HOME/go — that is GOROOT and Go warns/refuses.

# Gno from source — do NOT use the binary install.sh here: its GNOROOT is
# baked to the CI path /__w/gno/gno, so gno fmt/test/gnodev fail with
# `unable to load "/__w/gno/gno/gnovm/stdlibs"`.
git clone --depth 1 https://github.com/gnolang/gno.git ~/.gno/src
cd ~/.gno/src && make install
export PATH="$HOME/gopath/bin:$PATH"
gno version && gnokey version && gnodev --help
```

## 1. Test + local devnet (before any testnet spend)

```sh
export PATH="$HOME/.gno/bin:$HOME/go/bin:$PATH" GOPATH=$HOME/gopath GOROOT=$HOME/go
cd realm
gno fmt ./...
gno lint ./...
gno test ./...          # expect: 5 tests passing
gnodev .                # http://localhost:8888 — click the realm, check Render
```

## 2. Deploy key (testnet only)

```sh
gnokey add tavern        # set a password; SAVE the 24-word mnemonic offline
gnokey list              # note the g1… address -> DEPLOYER-ADDRESS below
```

**Never reuse this mnemonic for real funds. Never commit it, and never put
it in the repo.**

## 3. Fund it

Go to https://faucet.gno.land, paste the `g1…` address, pick the Onyx
testnet, submit. Then confirm:

```sh
gnokey query bank/balances/<g1-address> -remote https://rpc.latest.testnets.gno.land:443
```

A deploy costs roughly: gas fee (a few thousand ugnot at the 1 ugnot /
1000 gas floor) + a storage deposit of 100 ugnot per byte of code/state
(a few KB of realm ≈ a few hundred thousand ugnot). Have at least
~50 GNOT in the key before deploying, with margin.

## 4. Deploy the realm

```sh
cd realm
gnokey maketx addpkg \
  -pkgpath "gno.land/r/g1y4ljdrgaqjtpghjxzd6u0w4ktj3mmkwm9y4mge/tavernboard" \
  -pkgdir . \
  -gas-fee 5000ugnot -gas-wanted 5000000 \
  -chainid onyx-1 -remote https://rpc.latest.testnets.gno.land:443 \
  tavern
```

On success you get `OK!`, a TX HASH and `PKGPATH:
gno.land/r/g1y4ljdrgaqjtpghjxzd6u0w4ktj3mmkwm9y4mge/tavernboard`. The testnet enables a new
package a few seconds after `addpkg`; if a call fails right after the
deploy, wait and retry. If the package was refused, check
https://gpas.latest.testnets.gno.land by exact package path.

**Realms are immutable.** A bug fix cannot be redeployed over the same
path — it becomes a new realm (e.g. `tavernboard2`). That is why step 1
(test + gnodev) comes first.

## 5. Verify on testnet

```sh
# 1. Open in a browser:
#    https://onyx.testnets.gno.land/r/g1y4ljdrgaqjtpghjxzd6u0w4ktj3mmkwm9y4mge/tavernboard
#    Content tab should show the empty board; Source tab shows tavernboard.gno.

# 2. Post the first note (from the deploy key):
gnokey maketx call \
  -pkgpath "gno.land/r/g1y4ljdrgaqjtpghjxzd6u0w4ktj3mmkwm9y4mge/tavernboard" \
  -func "PostNote" \
  -args "First note on the tavern wall — the board is open!" -args "shout" \
  -gas-fee 5000ugnot -gas-wanted 5000000 \
  -chainid onyx-1 -remote https://rpc.onyx.testnets.gno.land:443 \
  tavern

# 3. Read it back (free query):
gnokey query vm/qeval "gno.land/r/g1y4ljdrgaqjtpghjxzd6u0w4ktj3mmkwm9y4mge/tavernboard.NoteCount()" \
  -remote https://rpc.latest.testnets.gno.land:443
#    -> expect (1 int). Reload the gnoweb page: the note must be visible.
```

## 6. Fill in the live links

After a successful deploy, replace `g1y4ljdrgaqjtpghjxzd6u0w4ktj3mmkwm9y4mge` / the
`g1y4ljdrgaqjtpghjxzd6u0w4ktj3mmkwm9y4mge` placeholder in:
- `README.md` (live realm link)
- `web/index.html` (`REALM_PATH` — enables the live board reader)
- `SUBMISSION.md` (demo + repo links)

Then commit + push, and record the tx hash + height in SUBMISSION.md.

## 7. Frontend

`web/index.html` is static (no build step). Host it anywhere static —
GitHub Pages from this repo, or Vercel. It reads the board live via the
testnet RPC (`vm/qeval` on `Render()`); if the browser cannot reach the
RPC (CORS), it falls back to a link to the live gnoweb page.

## Deploy record (fill in after deploy)

- Deployer address: `g1y4ljdrgaqjtpghjxzd6u0w4ktj3mmkwm9y4mge` (key `tavern`)
- Realm path: `gno.land/r/g1y4ljdrgaqjtpghjxzd6u0w4ktj3mmkwm9y4mge/tavernboard`
- Live URL: _
- Deploy tx hash: _
- Deploy height: _
- Faucet amount received: _
- First note tx hash: _
- Date/time (UTC): _

## Verification log (4 Dec 2026, build VM)

- `gno test ./...`: **5/5 tests pass** (`TestPostNoteAndList`,
  `TestGetNote`, `TestPostNoteCleansText`, `TestDeleteNote`, `TestRender`);
  `gno lint` clean. Tests run from a copy inside the Gno checkout
  (`examples/gno.land/r/<addr>/tavernboard`) — running `gno test` directly
  in the project dir cannot resolve the `std`/stdlib imports.
- `gnodev .`: local devnet serves the realm, HTTP 200, Render shows
  "Gnome Tavern Board".
- Local end-to-end tx (devnet, chain-id `dev`): `PostNote("Local devnet
  proof note — the tavern is open!", "shout")` succeeded, tx hash
  `Avn5YdtiZTWUBMV+blRZoabNVhcywjocfwoSzmvnAvc=`, and the note appeared
  in the gnoweb Render output. Gas used ~2.86M — **use
  `-gas-wanted 5000000 -gas-fee 5000ugnot` for calls** (2M runs out of
  gas). One PostNote cost 149,400 ugnot total (144,400 ugnot storage fee
  for 1,444 bytes + 5,000 gas fee).
- Caller identity uses `cur.Previous().Address()` (current Gno API);
  `std.GetOrigCaller()` does not exist in this Gno version. Render
  sanitizes user text once with `sanitize.InlineText` from
  `gno.land/p/nt/markdown/sanitize/v0` (verified live on Onyx testnet).

## ⚠️ BLOCKER — testnet faucet needs a human captcha (4 Dec 2026)

The deploy key holds **0 test GNOT**. The Onyx faucet endpoint
(`https://faucet.onyx.testnets.gno.land/`) answers a direct JSON-RPC
`drip` call with `{"error":{"message":"invalid captcha","code":-32602}}`
— a captcha token is mandatory, and only a browser session can produce
one. **This subagent cannot claim faucet funds.** Next step (main
agent / Eman, in the live browser): open https://faucet.gno.land →
Onyx faucet → paste `g1y4ljdrgaqjtpghjxzd6u0w4ktj3mmkwm9y4mge` →
solve the captcha → claim. Then confirm the balance with the query in
step 3 and run the step-4 `addpkg` deploy (the `tavern` key lives in this
VM's gnokey keybase; its mnemonic backup is at
`~/workspace/starfield-hackathons/other-platforms/dorahacks-gnome/.deploy-key-backup.txt`,
chmod 600, NOT in the repo). After the deploy, fill in the record above,
update `SUBMISSION.md`, and record the demo video per `VIDEO-SCRIPT.md`.
