# Hifzu Mobile App UX

## Product Model

- Primary account holder: parent or guardian.
- Learning profile: child.
- A parent can create and switch between multiple child profiles.
- Missions define a child's memorization or revision target.
- The daily child experience is organized around five tabs: Home, Hafazan, Bank, Murajaah, and Dashboard.
- Premium is available from onboarding, the profile menu, and contextual feature gates.

## Information Architecture

```text
Public
├── Splash
├── Onboarding
└── Login / Register / Reset Password

Parent Setup
├── Create Child
├── Pick Mission
└── Premium

Child App
├── Home
├── Hafazan
│   ├── Select ayah range
│   ├── Learning session
│   └── Session result
├── Bank Hafazan
│   ├── Surah progress
│   └── Ayah detail
├── Murajaah
│   ├── Due queue
│   ├── Revision session
│   └── Session result
├── Dashboard
│   ├── Progress
│   ├── Activity
│   └── Badges
└── Profile Menu
    ├── Switch child
    ├── Manage children
    ├── Subscription
    └── Logout
```

## Primary User Flow

```mermaid
flowchart TD
    A[Splash] --> B{First launch?}
    B -- Yes --> C[Onboarding]
    B -- No --> D{Authenticated?}
    C --> D
    D -- No --> E[Login or Register]
    E --> F{Has child profile?}
    D -- Yes --> F
    F -- No --> G[Create Child]
    F -- Yes --> H{Has active mission?}
    G --> I[Pick Mission]
    H -- No --> I
    H -- Yes --> J[Home]
    I --> J

    J --> K[Hafazan]
    K --> L[Choose Surah and Ayahs]
    L --> M[Learning Session]
    M --> N[Session Result]
    N --> O[Update Bank Hafazan]
    O --> J

    J --> P[Bank Hafazan]
    P --> Q[Surah or Ayah Detail]
    Q --> K
    Q --> R[Murajaah]

    J --> R
    R --> S[Due Revision Queue]
    S --> T[Revision Session]
    T --> U[Revision Result]
    U --> O

    J --> V[Dashboard]
    V --> W[Progress, Activity, Badges]
    J --> X[Premium]
    X --> Y[Checkout]
    Y --> J
```

## Navigation Rules

- Show the bottom navigation only inside the child app.
- Preserve the selected child across app launches.
- Tapping the child avatar opens child switching and parent controls.
- Deep links to a child resource must verify that the signed-in parent owns the child.
- Back from an active session opens a confirmation sheet to pause or abandon it.
- Completing a session returns to a result screen before Home.
- Premium gates explain the benefit before presenting checkout.

## Shared Mobile Frame

```text
┌─────────────────────────────┐
│ 9:41                    ●●● │
│ [Child avatar ▾]       [🔔] │
│                             │
│         PAGE CONTENT        │
│                             │
├─────────────────────────────┤
│ Home  Hafazan  Bank  Murajaah│
│              Dashboard      │
└─────────────────────────────┘
```

Use labels with icons in production. Do not rely on icons alone. Hide the bottom navigation during focused learning and revision sessions.

---

## 1. Splash

**Purpose:** Establish identity while restoring session and loading essential data.

```text
┌─────────────────────────────┐
│                             │
│                             │
│          [HIFZU]            │
│     Hafazan, dipermudah     │
│                             │
│          (loading)          │
│                             │
│                             │
│        HIFZU.my             │
└─────────────────────────────┘
```

**Behavior**

- First launch: Onboarding.
- Returning signed-out user: Login.
- Returning signed-in user with child and mission: Home.
- Signed-in user with incomplete setup: resume Create Child or Pick Mission.
- Show retry state if bootstrap data cannot load after a short timeout.

## 2. Onboarding

**Purpose:** Explain the value in three short pages.

```text
┌─────────────────────────────┐
│ Skip                        │
│                             │
│      [Illustration]         │
│                             │
│ Hafazan yang tersusun       │
│ Bina misi mengikut tahap    │
│ dan kemampuan anak.         │
│                             │
│          ● ○ ○              │
│                             │
│ [          Next           ] │
└─────────────────────────────┘
```

Pages:

1. Personalized missions: goals by Surah and ayah range.
2. Smart Murajaah: reminders based on retention and weak ayahs.
3. Visible progress: XP, streaks, mastery, and parent dashboard.

Final CTA: `Get Started`. Secondary CTA: `I already have an account`.

## 3. Login

**Purpose:** Authenticate the parent or guardian.

```text
┌─────────────────────────────┐
│ ←                           │
│ Welcome back                │
│ Continue your child's       │
│ hafazan journey.            │
│                             │
│ Email                       │
│ [ parent@email.com        ] │
│ Password                    │
│ [ •••••••••             👁] │
│              Forgot password│
│                             │
│ [          Log in         ] │
│                             │
│ New to Hifzu? Create account│
└─────────────────────────────┘
```

**States**

- Inline validation for malformed email and missing password.
- Generic invalid-credentials message.
- Disabled CTA while submitting; preserve entered email on failure.
- Registration collects name, email, phone optional, password, and confirmation.
- Password reset confirms submission without revealing account existence.

## 4. Create Child

**Purpose:** Build the learning profile used for personalization.

```text
┌─────────────────────────────┐
│ ←          Step 1 of 2      │
│ Create child profile        │
│                             │
│          [ + Photo ]        │
│ Child's name                │
│ [                         ] │
│ Date of birth               │
│ [ DD / MM / YYYY          ] │
│ Learning level              │
│ (•) Beginner                │
│ ( ) Intermediate            │
│ ( ) Advanced                │
│                             │
│ [        Continue         ] │
└─────────────────────────────┘
```

**Rules**

- Name is required; photo, birthday, and gender are optional.
- Explain learning levels in a bottom sheet.
- Default to Beginner for the first child.
- Continue to Pick Mission after successful creation.

## 5. Pick Mission

**Purpose:** Give the child a clear, achievable starting target.

```text
┌─────────────────────────────┐
│ ←          Step 2 of 2      │
│ Pick a first mission        │
│ For: Aisyah                 │
│                             │
│ [Recommended]               │
│ Juz Amma Starter            │
│ An-Nas → Al-Ikhlas          │
│ 7 days · 15 ayahs · +150 XP │
│ [       Choose this       ] │
│                             │
│ Daily Revision              │
│ 10 minutes per day          │
│ [       View mission      ] │
│                             │
│ Create a custom mission  →  │
└─────────────────────────────┘
```

Mission detail sheet:

- Type, Surahs, ayah ranges, duration, target sessions, and XP.
- Daily effort estimate.
- `Start Mission` primary action.
- Custom mission supports memorization, revision, or mixed type.

Empty state: explain that a mission can be added later and allow `Explore without a mission`.

## 6. Home

**Purpose:** Answer “What should I do today?” with one dominant action.

```text
┌─────────────────────────────┐
│ [Aisyah ▾]       🔥 5   🔔  │
│ Assalamualaikum, Aisyah     │
│                             │
│ TODAY'S MISSION             │
│ Juz Amma Starter       40%  │
│ ████████░░░░░░░░░░░░        │
│ An-Nas · Ayah 1–3           │
│ [     Continue Hafazan    ] │
│                             │
│ Murajaah due                │
│ 8 ayahs · about 6 minutes   │
│ [       Start revision    ] │
│                             │
│ 320 XP   12 memorized   82% │
├─────────────────────────────┤
│ Home  Hafazan  Bank  Murajaah│
│              Dashboard      │
└─────────────────────────────┘
```

**Priority order**

1. Resume an unfinished session.
2. Continue today's active mission.
3. Complete overdue Murajaah.
4. Pick a mission when none exists.

Celebrate completed goals without blocking the next action. Loading uses skeleton cards. Offline state permits cached Quran content and queued session results.

## 7. Hafazan

### Hafazan Setup

```text
┌─────────────────────────────┐
│ ←       New Hafazan         │
│ Mission: Juz Amma Starter   │
│                             │
│ Surah                       │
│ [ 114 · An-Nas           ▾] │
│ Ayah range                  │
│ [ 1 ]  to  [ 3 ]           │
│                             │
│ Arabic preview              │
│ بِسْمِ اللَّهِ ...          │
│                             │
│ Estimated time: 8 minutes   │
│ [       Start session     ] │
└─────────────────────────────┘
```

### Active Hafazan Session

```text
┌─────────────────────────────┐
│ ✕  An-Nas 1/3       02:14  │
│ ███████░░░░░░░░░░░░░        │
│                             │
│        قُلْ أَعُوذُ         │
│        بِرَبِّ النَّاسِ     │
│                             │
│ [▶ Listen]  [Hide text]     │
│ Repetitions:  [−] 3 [+]     │
│                             │
│ [Needs work]  [I recalled it]│
│                             │
│        Previous   Next      │
└─────────────────────────────┘
```

### Session Result

```text
┌─────────────────────────────┐
│          Well done          │
│            86%              │
│                             │
│ 3 ayahs     8 min    +30 XP │
│ 2 recalled  1 needs work    │
│                             │
│ Next revision: Tomorrow     │
│ [       Finish session    ] │
│ [        Try again        ] │
└─────────────────────────────┘
```

**Interaction rules**

- Audio, text hiding, repetition counter, and self-assessment are always reachable.
- Save progress per ayah.
- Calculate accuracy from per-ayah results; permit correction before completion.
- Completion updates Bank Hafazan, mission progress, XP, streak, and mastery.

## 8. Bank Hafazan

**Purpose:** Show everything learned and what is becoming weak.

```text
┌─────────────────────────────┐
│ Bank Hafazan          Search│
│ 12 ayahs memorized          │
│ [All] [Due] [Weak] [Mastered]│
│                             │
│ 114 · An-Nas          75%   │
│ ███████████████░░░░░         │
│ 6 ayahs · 2 due today       │
│                             │
│ 113 · Al-Falaq        50%   │
│ ██████████░░░░░░░░░░        │
│ 3 ayahs · 1 weak            │
│                             │
│ [    Start due Murajaah   ] │
├─────────────────────────────┤
│ Home  Hafazan  Bank  Murajaah│
│              Dashboard      │
└─────────────────────────────┘
```

Surah detail lists ayahs with status chips: Learning, Memorized, Mastered, Weak, and Due. Tapping an ayah shows retention score, last reviewed date, next review date, recall history, `Practice Hafazan`, and `Revise now`.

Empty state: `Your memorized ayahs will appear here after your first Hafazan session.`

## 9. Murajaah

### Revision Queue

```text
┌─────────────────────────────┐
│ Murajaah                    │
│ Keep your hafazan strong    │
│                             │
│ DUE TODAY                   │
│ 8 ayahs · about 6 minutes   │
│ [      Start all due      ] │
│                             │
│ An-Nas              3 ayahs │
│ Last score: 72%        [✓]  │
│ Al-Falaq            5 ayahs │
│ Last score: 64%        [✓]  │
│                             │
│ Schedule custom revision  → │
├─────────────────────────────┤
│ Home  Hafazan  Bank  Murajaah│
│              Dashboard      │
└─────────────────────────────┘
```

### Active Revision

```text
┌─────────────────────────────┐
│ ✕  Murajaah 2/8      01:42 │
│ █████░░░░░░░░░░░░░░░        │
│ Recite from memory           │
│                             │
│        [Tap to reveal]       │
│                             │
│ How was your recall?         │
│ [Again] [Hard] [Good] [Easy]│
│                             │
│ Mistakes:       [−] 1 [+]   │
└─────────────────────────────┘
```

Result shows revised ayahs, accuracy, XP, improved or reduced retention, and next review. If nothing is due, show a success state and offer custom revision.

## 10. Dashboard

**Purpose:** Give parents and children a clear view of progress without turning learning into surveillance.

```text
┌─────────────────────────────┐
│ Dashboard       Last 30 days│
│                             │
│ 12 ayahs       82% retention│
│ 320 XP         🔥 5-day streak│
│                             │
│ PROGRESS                    │
│ 100│             ╭──        │
│  50│      ╭──────╯          │
│   0└────────────────        │
│                             │
│ Mastery by Surah          → │
│ Recent activity           → │
│ Badges                    → │
├─────────────────────────────┤
│ Home  Hafazan  Bank  Murajaah│
│              Dashboard      │
└─────────────────────────────┘
```

Sections:

- Today: sessions, ayahs, minutes, and XP.
- Progress: 7, 30, 90 days, or one year.
- Mastery by Surah: memorization, retention, revision, and overall score.
- Activity timeline: earned XP and completed learning events.
- Badges: earned and locked milestones.
- Parent insight: supportive recommendations such as `3 short revisions may help strengthen Al-Falaq`.

Avoid negative ranking, public comparison, and punitive streak language.

## 11. Premium

**Purpose:** Explain paid value and support a trustworthy purchase decision.

```text
┌─────────────────────────────┐
│ ←       Hifzu Premium       │
│                             │
│ Help every child stay       │
│ consistent                  │
│                             │
│ ✓ More child profiles       │
│ ✓ Smart Murajaah planning   │
│ ✓ Full progress insights    │
│ ✓ Custom missions           │
│                             │
│ [Monthly]       [Yearly 20%]│
│ RM19.90 / month             │
│                             │
│ [      Start Premium      ] │
│ Restore purchase            │
│ Terms · Privacy · Cancel anytime│
└─────────────────────────────┘
```

**States**

- Trial eligibility and exact renewal date are visible before checkout.
- Active subscribers see plan, next billing date, payment history, and Manage Subscription.
- Past-due users see a non-destructive payment update flow.
- Cancelled users retain access until the displayed period end.
- Purchase success returns to the feature that triggered the upgrade.

## Key Empty, Error, and Offline States

| Context | State | Primary action |
|---|---|---|
| No child | Explain profiles | Create Child |
| No mission | Suggest a beginner mission | Pick Mission |
| No Bank items | Explain how ayahs enter the bank | Start Hafazan |
| No Murajaah due | Celebrate being up to date | Custom Revision |
| No dashboard data | Explain data appears after sessions | Start First Session |
| Network unavailable | Show cached content and sync status | Retry / Continue Offline |
| Session sync failed | Keep local result and avoid duplicate XP | Retry Sync |
| Subscription failed | Keep entered plan and explain failure | Try Again |

## Accessibility and Usability

- Minimum touch target: 44 by 44 points.
- Support dynamic text and screen readers.
- Arabic text uses a Quran-appropriate font, generous line height, and right-to-left layout.
- Never encode mastery state using color alone; pair color with labels and icons.
- Provide audio controls with play state, duration, and replay.
- Respect reduced-motion settings for celebrations and progress animation.
- Confirm destructive actions and preserve unfinished session data.
- Use plain Malay-first labels with an English localization option.

## Suggested Analytics Events

```text
onboarding_viewed
onboarding_completed
login_completed
child_created
mission_viewed
mission_started
hafazan_started
hafazan_completed
murajaah_started
murajaah_completed
bank_item_viewed
dashboard_viewed
premium_viewed
checkout_started
subscription_activated
```

Do not include Quran recitation content, child names, or other sensitive profile data in analytics payloads.
