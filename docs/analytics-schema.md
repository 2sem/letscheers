# Analytics Event Schema (v1)

Minimal, privacy-safe Firebase Analytics taxonomy for **letscheers (술마셔 건배사)**.

## Principles

- **No sensitive content or PII**: Never log toast title/body text, raw search queries, or user identifiers. Use numeric `toast_no`, closed enum strings, counts, and booleans (`1`/`0`).
- **One event per user action**: Fire from explicit user-action handlers (or debounced search completion), never from SwiftUI `body` evaluation.
- **Centralized logging**: Every call site goes through `AppAnalytics` (`Projects/App/Sources/Managers/AnalyticsManager.swift`).

## Core Funnel Events

| Event | Owner Screen / Flow | Parameters | Product Question |
| --- | --- | --- | --- |
| `category_open` | `HomeScreen` | `category_name` (String), `toast_count` (Int) | Which drinking situations do users browse most? |
| `search_performed` | `HomeScreen`, `ToastListScreen` | `screen` (`home` \| `category_list`), `has_results` (Int: `1`/`0`), `result_count` (Int) | How often is search used, and how often does it hit zero results? |
| `toast_detail_open` | `HomeScreen`, `ToastListScreen`, `FavoritesScreen`, `RandomToastSheet` | `source` (`today_card` \| `home_search` \| `category_list` \| `favorites` \| `random_sheet`), `toast_no` (Int), `category_name` (String) | Which discovery surfaces convert into 낭독 모드? |
| `random_toast_start` | `RandomToastCoordinator` | `pool` (`all` \| `category`), `source` (`home_hero` \| `search_empty` \| `category_toolbar` \| `home_capsule`) | How frequently do users trigger random draws, and from where? |
| `random_ad_prompt_action` | `RandomToastCoordinator` | `action` (`accept` \| `decline`), `pool` (`all` \| `category`) | What is the opt-in rate on the interstitial prompt before revealing a random toast? |
| `random_toast_reroll` | `RandomToastCoordinator` | `pool` (`all` \| `category`) | How often do users reroll after seeing a random toast? |
| `favorite_toggle` | `ToastCardRow`, `ToastDetailScreen`, `RandomToastSheet`, `FavoritesScreen` | `action` (`add` \| `remove`), `source` (`category_list` \| `home_search` \| `detail` \| `random_sheet` \| `favorites`), `toast_no` (Int), `category_name` (String) | Which surfaces drive saves and removals? |
| `toast_copy` | `ToastDetailScreen`, `ToastCardRow` | `source` (`detail` \| `category_list` \| `home_search`), `toast_no` (Int), `category_name` (String) | How often do users copy toasts to clipboard? |
| `toast_share` | `ToastShareButton`, `ToastSharePresenter`, `ToastDetailScreen`, `HomeScreen` | `format` (`card` \| `text` \| `app_link`), `source` (`detail` \| `random_sheet` \| `category_list` \| `home_search` \| `favorites` \| `home_toolbar`), `toast_no` (Int, optional) | Which share format and surface drives external sharing? |
| `review_prompt_requested` | `AppDelegate` | `launch_count` (Int) | How often is `AppStore.requestReview` requested? |

## Explicitly Deferred (Future Iterations)

- Native ad impression/click custom events (already tracked in AdMob).
- Swipe-depth inside `ToastDetailScreen` pager.
- Scroll depth in category lists.
