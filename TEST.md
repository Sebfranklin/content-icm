# TEST — a fresh agent, no history, one idea

Run this after any guide changes. It is the only proof that the folders teach the work.

## Setup

    cd /data/home/content-icm && git stash list   # working tree clean, nothing staged

## The test

1. Start a child agent with **no prior context**, and give it exactly two things:
   the repo path and this line: *"Using /data/home/content-icm, make this idea:
   '<one real idea>'. Follow the repo's own instructions. Do not ask me anything before
   you have read AGENT.md."*
2. Watch without helping. Every question it asks is a defect in a guide, not in the agent.
3. Pass means: a delivered page with a download button, a caption, and `09-deliver/message.md`,
   with every stage carrying a receipt and `04-text-check/verdict.json` reading `pass`.

## Recording the result

Append to `TEST.md` under Results: date, pass/fail, the first place it stalled, and the guide
line that was changed because of it. A test that passed without a stall is worth noting too.

## Results

_(none yet)_
