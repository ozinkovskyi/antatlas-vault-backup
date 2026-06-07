---
name: AntAtlas Frontend (antatlas-app) Reference
description: Complete map of React SPA — pages, components, hooks, API endpoints, routing, types, state management
type: reference
---

# AntAtlas Frontend Reference

## Stack
- React 18, TypeScript, Vite (port 8080)
- React Router DOM v6
- TanStack React Query v5 (server state)
- TanStack React Table v8
- Clerk auth (`@clerk/clerk-react` + `@clerk/react`)
- Tailwind CSS + Radix UI + shadcn/ui
- Framer Motion, Zod, React Hook Form, Sonner toasts

## Directory Layout
```
src/
├── components/
│   ├── ui/               # 45 shadcn/radix components
│   ├── dashboard/        # AppSidebar, TopBar, SummaryBar, FreshnessTable, DetailPanel, IntegrationGate
│   ├── auth/             # CosmicBackground, AntConstellation
│   ├── brand/            # AntAtlasHeroLogo, AntAtlasLogoMark, TriumphIncMark
│   ├── canvas/colony/    # AntColonyHero (Architecture page viz)
│   ├── NavLink.tsx
│   └── ThemeToggle.tsx
├── pages/                # Index, Login, Signup, Onboarding, GitHubCallback, Freshness, Settings, Placeholders, NotFound
├── hooks/                # useApi, useRepos, useSyncStatus, useFreshness, useSettings, useDensity
├── layouts/              # AuthLayout, OnboardingLayout, DashboardLayout
├── lib/                  # api.ts, freshness.ts, reviewState.ts, utils.ts
├── data/                 # types.ts, mockData.ts, teamOwners.ts
├── App.tsx               # Router + QueryClient setup
└── main.tsx              # ClerkProvider entry
```

## Routes
| Path | Page | Auth |
|------|------|------|
| `/` | Index → redirect | public |
| `/auth/login` | LoginPage | public |
| `/auth/signup` | SignupPage | public |
| `/github/callback` | GitHubCallbackPage | protected |
| `/onboarding` | OnboardingPage | protected |
| `/dashboard` | FreshnessPage | protected |
| `/dashboard/architecture` | ArchitecturePage (placeholder) | protected |
| `/dashboard/trails` | FeatureTrailsPage (placeholder) | protected |
| `/dashboard/settings` | SettingsPage | protected |

## API Client (src/lib/api.ts)
Base: `VITE_API_URL ?? "http://localhost:3001"`

Factory: `makeApiClient(getToken)` → `{ get, post, put, del }`

### All Endpoints
| Endpoint | Method | Hook/Page |
|----------|--------|-----------|
| `/api/v1/repos` | GET | `useRepos()` |
| `/api/v1/repos/{id}` | DELETE | `useDeleteRepo()` |
| `/api/v1/repos/{id}/sync` | POST | `useSyncRepo()` |
| `/api/v1/freshness/pages` | GET | `useFreshnessPages()` |
| `/api/v1/freshness/summary` | GET | `useFreshnessSummary()` |
| `/api/v1/github/sync-status` | GET | `useSyncStatus()` (polls 3s) |
| `/api/v1/github/status` | GET | Onboarding, IntegrationGate |
| `/api/v1/github/callback` | POST | GitHubCallbackPage |
| `/api/v1/github/install-url` | GET | Onboarding, Settings |
| `/api/v1/github/manage-url` | GET | Settings |
| `/api/v1/github/sync-repos` | POST | Settings |
| `/api/v1/confluence/status` | GET | Onboarding, IntegrationGate |
| `/api/v1/confluence/auth-url` | GET | Onboarding, IntegrationGate |
| `/api/v1/settings` | GET | `useSettings()` |
| `/api/v1/orgs` | POST | Onboarding, Signup |
| `/api/v1/sync` | POST | Settings (full sync) |

Error: `ApiError { status: number, code: string, message: string }`

## Hooks
| Hook | Returns |
|------|---------|
| `useApi()` | memoized ApiClient with Clerk JWT |
| `useRepos(opts?)` | `useQuery<Repo[]>` |
| `useDeleteRepo()` | `useMutation` |
| `useSyncRepo()` | `useMutation` |
| `useFreshnessPages(score?)` | `useQuery<FreshnessItem[]>` |
| `useFreshnessSummary()` | `useQuery<{fresh,drifting,stale,dead}>` |
| `useSyncStatus()` | query + `hasActiveOrgSync`, `getRepoSync(id)`, `getLatestCompleted()` |
| `useSettings()` | `useQuery<SettingsResponse>` |
| `useDensity()` | `{density, setDensity}` — persists to localStorage |

## Key Types (src/data/types.ts)
```typescript
interface FreshnessItem {
  id: string; status: "red"|"yellow"|"green";
  pageTitle: string; space: string; repo: string;
  staleDays: number; lastCodeChange: string; lastDocUpdate: string;
  confluenceUrl: string; commits: CommitDetail[];
}
interface CommitDetail { sha, message, author, date, filesChanged, url }
interface Repo {
  id, name, fullName, defaultBranch, language, fileCount, lastSyncedAt, updatedAt
}
interface SyncJob { id, scope:"org"|"repo", repoId, status:"active"|"done"|"failed", progress, error, startedAt, completedAt }
interface SettingsResponse {
  github: { connected, accountLogin?, accountType?, createdAt?, installationId? }
  confluence: { connected, siteUrl?, lastSyncedAt? }
  slack: { connected, channelName? }
  champions: { id, clerkUserId, displayName, email?, serviceName }[]
}
type ReviewState = "needs_review"|"reviewed"|"dismissed"
```

## State Management
- **TanStack React Query** — all server state
- **useState** — UI-only state (filters, selections, modals)
- **localStorage** — theme, density (`antatlas:review-state` for review states)
- **Clerk** — auth context + JWT

## Key Behaviors
- **Sync polling**: `useSyncStatus` refetches every 3s when any job `status==="active"`, stops otherwise
- **Integration gate**: modal blocks dashboard until GitHub + Confluence both connected; checks via `/api/v1/github/status` and `/api/v1/confluence/status`
- **Freshness priority**: score = `staleDays × Σ(commitTypeWeights)`; critical≥120, high≥40, medium≥15, low<15
- **Review state**: cycles needs_review→reviewed→dismissed, persisted per item in localStorage
- **Density**: compact/default/comfortable applied as CSS classes on `<html>`, CSS vars `--density-card-py`, `--density-nav-py`
- **Theme**: dark/light via next-themes, toggle in TopBar
