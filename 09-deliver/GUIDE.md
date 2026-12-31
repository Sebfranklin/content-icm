# 09-deliver — one page, one button, one message

## READS
`runs/<id>/07-assemble/out/` (video formats) · `runs/<id>/08-check/checks.json` (formats with a rendered picture)
`runs/<id>/00-brief/brief.json` · `platforms/<account>.md` · `platforms/<platform>.md`

## DO
0. A film with no music, no motion and no transitions is not ready to deliver — see `07-assemble`.
1. Caption first: the line that survives the fold, then the body, then the ask. Hashtags and their
   count come from `platforms/<platform>.md` (Instagram three on the second line, X none) — never
   restated here. `runs/<id>/09-deliver/caption.md`.
2. The message is written **after** the page exists, because it must carry the URL — step 6.
3. Build the page **with the media inside it** — the publisher walks only the folder it is given:
   `mkdir -p runs/<id>/09-deliver/page`
   copy `main.mp4` (video) or the frame set (stills) into `page/`; for `x_post`/`x_thread` the page
   holds the caption as a card plus `index.html`. Then write
   `page/index.html` with a real link (`<a href="main.mp4" download>`) for **each** file the page
   will hold, including `pack.zip` — write the anchor before the zip exists, the name is enough.
4. Pack inside the published folder, now that the page and its links exist. `message.md` cannot be
   in it: the message carries the URL that publishing creates, so it is written after the pack:
   `(cd runs/<id>/09-deliver && zip -qr page/pack.zip page caption.md)`
5. Publish and keep the URL:
   `node /data/home/your-setup/scripts/deploy/here-now.mjs runs/<id>/09-deliver/page --name "<title>" | tee runs/<id>/09-deliver/page-url.txt`
6. Write the message with that URL in it — `runs/<id>/09-deliver/message.md` — because the message
   is part of what is delivered.
   `page: <url>` · one line of what it is · `video: <url>/main.mp4`
7. Verify last, and do the two halves separately: `hooks/guard.sh verify runs/<id>` proves every
   stage left its file; then `curl -sI` the page, `page/main.mp4` (or `page/scene_01.jpg`) and
   `page/pack.zip`, and `unzip -l page/pack.zip` to see it holds what it claims. The gate does no
   network checks. A new visible revision gets a new folder and a new link, never an overwritten page.
8. Hand the message over unchanged.

## WRITES
`runs/<id>/09-deliver/caption.md` · `message.md` · `page/index.html` · `page/main.mp4` ·
`page/pack.zip` · `page-url.txt`

## DONE WHEN
- [ ] `hooks/guard.sh verify runs/<id>` passes: page, MP4 (video formats) and `page/pack.zip` all return 200
- [ ] the media sits inside `page/`, and `page-url.txt` holds the printed URL
- [ ] the message carries that URL and is ready to send unchanged
- [ ] every file in `page/` has a real `<a href="…">` in `page/index.html`, and the copy of
  `main.mp4` (or the set of slides) is byte-identical to the one 08-check looked at
- [ ] `pack.zip` holds the page and the caption, and what it holds is byte-identical to what the
  page serves

## NEXT
none — post the run. Append the topic to `library/topics-log.md`; if he changed anything during it,
open `learning/corrections.md`.

## Skills
`content-playbook` ticket 11 · `ig-caption` or the platform caption skill.
