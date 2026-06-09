---
name: feedback-radix-tabs-mousedown
description: "Radix Tabs activates on onMouseDown — tab-switching tests MUST use fireEvent.mouseDown, not fireEvent.click"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 413e17be-856c-4825-a2b1-c9f55c77c390
---

When testing a Radix Tabs surface (`@radix-ui/react-tabs` — used by `antatlas-app/src/components/ui/tabs.tsx`), tab activation fires on `onMouseDown`, NOT on `onClick`. Use `fireEvent.mouseDown(screen.getByRole("tab", { name: "..." }))` to switch tabs in tests. `fireEvent.click(...)` will mount the tab trigger but leave the underlying state unchanged, and inactive `TabsContent` panels stay hidden via the `hidden` attribute — so any `screen.getByText` query into the not-yet-active tab fails with the error "found multiple elements" (matches both the hidden panel and the visible one) or "not found" depending on how the test queries.

**Why:** Radix's source (`@radix-ui/react-tabs` `Tab.tsx`) explicitly wires `Primitive.button onMouseDown={...if (event.button === 0 && !event.ctrlKey) context.onValueChange(value)}`. The `onClick` handler is a no-op for state — it only handles activation when the trigger is reached via keyboard. The docs don't surface this; it's a source-only finding. Discovered in ATL-066 Session 8 `TokenCreatedDialog` tab-switching tests (commit `f8cd4b1`) after 3 different test approaches failed and a throwaway DOM-debug test surfaced the cause.

**How to apply:**

- For Radix-Tabs `tab` role triggers: `fireEvent.mouseDown(...)`, not `fireEvent.click(...)`.
- After triggering the tab switch, queries into the new tab's content may need `await waitFor(...)` or `await screen.findByText(...)` because the DOM update is async (Radix toggles the `hidden` attribute via React state).
- The default tab (set via `<Tabs defaultValue="...">`) IS visible synchronously — no `mouseDown` needed to test default-tab content.
- The same gotcha applies to ANY Radix component built on the `Primitive` base with `onMouseDown`-driven state — be alert if a click-driven test on a Radix surface mysteriously fails.

This is library behaviour, NOT an AntAtlas-specific bug — but the lesson is durable. Future Radix-Tabs tests will trip on this every time unless the rule is internalised.

Linked: [[architecture/ref_frontend]] (mentions Radix UI as the primitives library).
