---
name: feedback-optimistic-watcher-delay
description: "When closing a UI surface based on a watcher tied to optimistic cache state, add a small visible delay (~700ms) so the user registers the state transition before the close"
metadata: 
  node_type: memory
  type: feedback
  last_validated: 2026-06-08
  originSessionId: 398379dd-bc08-44e2-bdc8-4ca75e89dc95
---

When a UI element auto-closes/dismisses because some watched state flipped to a "done" value, and that state is set OPTIMISTICALLY (TanStack Query `onMutate` setQueriesData, etc.), the watcher fires in the same render cycle as the optimistic write. The user perceives "panel closed first, status changed second" — opposite of intent — because the close animation is more visually prominent than the chip transition.

**Why:** AntAtlas Win #32. Original implementation closed the freshness sidebar as soon as `selectedItem.status === "green"` after Approve. But `useMarkPageUpdated.onMutate` (`antatlas-app/src/hooks/useFreshness.ts:280-294`) writes the optimistic green into the cache the moment Approve is clicked → watcher fires in the same commit → user sees panel disappear before they register the chip change. User reported the exact symptom: "first sidebar closes, then I see the status jump".

**How to apply:**
- Default to a 600-800ms `setTimeout`-based delay between the watcher condition becoming true and the actual close/dismiss action. Cleanup the timer in the useEffect return so flickers (e.g. optimistic → server-confirmed → optimistic-restored) cancel the close.
- Use primitive values in the effect's dep array (e.g. `selectedItem?.id`, `selectedItem?.status`) — NOT the parent object — so plain refetches with unchanged status don't restart the timer.
- Pattern lives at `antatlas-app/src/pages/FreshnessPage.tsx` — the Win #32 watcher useEffect.
- Related memory: [[feedback_restart_both_on_commit]] for backend deploy, [[feedback_post_task_protocol]] for verification gates.

This applies broadly to any "do X, then auto-close" UX: notifications that auto-dismiss after success, modals that close on a watched value, toasts. If the success state is set optimistically, the close must lag the state change by ≥600ms to feel right.
