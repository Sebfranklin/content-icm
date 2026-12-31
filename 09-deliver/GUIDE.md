# 09-deliver — one page, one button, one message

## READS
`runs/<id>/07-assemble/out/` (video formats) · `runs/<id>/08-check/checks.json`
`runs/<id>/00-brief/brief.json` · `platforms/<account>.md` · `platforms/<platform>.md`

## DO
1. Caption first: the line that survives the fold, then body, then the ask, three hashtags on a
   second line. `runs/<id>/09-deliver/caption.md`.
2. Message second, because it goes into the pack: page link, the site link where relevant, and
   copy-paste text ready to send. `runs/<id>/09-deliver/message.md`.
3. Build the page **with the media inside it** — the publisher walks only the folder it is given:
   `mkdir -p runs/<id>/09-deliver/page`
   copy `main.mp4` (video) or the frame set (stills) into `page/`; for `x_post`/`x_thread` the page
   holds the caption as a card plus `index.html`. Then write
   `page/index.html` with a direct download button for each file.
4. Pack inside the published folder, after everything it must contain exists:
   `(cd runs/<id>/09-deliver && zip -qr page/pack.zip page caption.md message.md)`
5. Publish and keep the URL:
   `node /data/home/your-setup/scripts/deploy/here-now.mjs runs/<id>/09-deliver/page --name "<title>" | tee runs/<id>/09-deliver/page-url.txt`
6. Verify all three with `curl -sI` — page, `page/main.mp4`, `page/pack.zip` — and note the 24 h
   expiry. A new visible revision gets a new folder and a new link, never an overwritten page.
7. Hand over the message unchanged, with the link in it.

## WRITES
`runs/<id>/09-deliver/caption.md` · `message.md` · `page/index.html` · `page/main.mp4` ·
`page/pack.zip` · `page-url.txt`

## DONE WHEN
- [ ] `hooks/guard.sh verify runs/<id>` passes: page, MP4 (video formats) and `page/pack.zip` all return 200
- [ ] the media sits inside `page/`, and `page-url.txt` holds the printed URL
- [ ] the message carries that URL and is ready to send unchanged

## NEXT
none — post the run. Append the topic to `library/topics-log.md`; if he changed anything during it,
open `learning/corrections.md`.

## Skills
`content-playbook` ticket 11 · `ig-caption` or the platform caption skill.
