# 09-deliver — one page, one button, one message

## READS
`07-assemble/out/` · `08-check/checks.json` · `03-script/` (caption/hashtags)

## DO
1. Caption first (the picture is already made): the line that survives the fold, then body, then
   the ask, then three hashtags on a second line.
2. Build the page: direct download button for the main MP4, second for the full pack, preview grid.
3. New folder per visible revision, so every version gets its own link — never overwrite a page
   he already looked at.
4. Publish with `node /data/home/your-setup/scripts/deploy/here-now.mjs runs/<id>/09-deliver/page --name "<title>"`, then
   verify the page and the file both return 200 (`curl -sI`), and note the 24 h expiry.
5. Deliver with the message, not a bare link: page link, live-site link where relevant, and
   copy-paste text ready to send.

## WRITES
`runs/<id>/09-deliver/caption.md` · `page/index.html` · `page-url.txt` · `pack.zip` · `message.md`

## DONE WHEN
- [ ] page returns 200 on all three: page, MP4, zip
- [ ] the message contains the link and is ready to send unchanged
- [ ] expiry stated in the reply

## NEXT
none — post the run.
Append the topic to `library/topics-log.md`. Open `learning/` if he changed anything.

## Skills
`content-playbook` ticket 11 · `ig-caption` / platform caption skill.
