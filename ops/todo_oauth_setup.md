---
name: OAuth setup TODO
description: GitHub App and Confluence OAuth callback URLs need to be configured
type: project
---

## TODO: Configure OAuth Callback URLs

These are mocked in OnboardingPage for now. To go live:

1. **GitHub App callback URL** — in GitHub App settings set:
   - `http://localhost:5173/github/callback` (dev)
   - `https://<prod-domain>/github/callback` (prod)

2. **Confluence OAuth App callback URL** — in Atlassian developer console set:
   - `http://localhost:3001/api/v1/confluence/callback` (dev)
   - `https://<prod-api-domain>/api/v1/confluence/callback` (prod)

**Why:** These redirect URLs must match exactly what the OAuth providers send the user back to after authorization. Currently the onboarding buttons are mocked (set connected=true locally without real OAuth redirect).

**How to apply:** When unblocking OAuth flows, remove the mock handlers in OnboardingPage and restore the real API calls (`handleInstallGitHub` / `handleConnectConfluence`).
