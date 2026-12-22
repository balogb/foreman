---
name: verify
description: Run this app from a fresh clone and prove a change works the way a user would see it. Use after changing behavior and before opening a pull request.
---

# Verify a change

## Start it

```bash
bash scripts/check.sh
npm install --no-save
npm run dev
```

Open `http://localhost:3000/demo` in headless Chromium. Agent pages need `DATABASE_URL`: use a scratch Neon branch, then `npm run db:migrate` and `npm run db:seed` against it (both ask first). Real runs also need `ANTHROPIC_API_KEY` and spend money, so keep them to one short run.

For route changes, call the route with and without the operator key and show both replies.

## For each change

1. Exercise the part that changed, the way a user would.
2. Try one thing that should fail, such as bad input or a missing key, and confirm it fails safely.
3. Report what you ran and what you saw, with a screenshot for anything visual. If a step could not run, say which one and why. Do not call it verified.

Never point this at production, and never open or print a `.env` file.
