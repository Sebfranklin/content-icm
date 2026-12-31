# 09-deliver — one page, one button, one message

## READS
`runs/<id>/07-assemble/out/` · `runs/<id>/08-check/checks.json` · `runs/<id>/00-brief/brief.json`
`platforms/<account>.md` (caption rules) · `platforms/<platform>.md`

## DO
1. Caption first: the line that survives the fold, then body, then the ask, three hashtags on a
   second line. Save it before building anything.
2. Build the page **with the media inside it** — `here-now.mjs` only walks the folder it is given,
   so a download button pointing outside `page/` is a 404:
   `mkdir -p runs/<id>/09-deliver/page` then copy `main.mp4` and the pack zip into it, and write
   `page/index.html` with a direct download button for each.
3. Pack and publish, keeping the URL the publisher prints:
       (cd runs/<id>/09-deliver && zip -qr pack.zip page caption.md message.md)
       node /data/home/your-setup/scripts/deploy/here-now.mjs runs/<id>/09-deliver/page --name "<title>" \
         | tee runs/<id>/09-deliver/page-url.txt
4. Verify all three with `curl -sI` and note the 24 h expiry; a new visible revision gets a new
   folder and a new link, never an overwritten page.
5. Deliver with the message: page link, the site link where relevant, and copy-paste text.

## WRITES
`runs/<id>/09-deliver/caption.md` · `page/index.html` · `page/main.mp4` · `page-url.txt` ·
`pack.zip` · `message.md`

## DONE WHEN
- [ ] page, MP4 and zip all return 200
- [ ] `page/main.mp4` exists inside the published folder
- [ ] the message carries the link and is ready to send unchanged

## NEXT
none — post the run. Append the topic to `library/topics-log.md`, and if he changed anything,
open `learning/corrections.md`.

## Skills
`content-playbook` ticket 11 · `ig-caption` or the platform caption skill.
