# Hifzu.my Mobile-First UX

> **Setiap Anak Mampu Menjadi Hafiz**

## Product Direction

Hifzu turns Quran memorization into one clear, encouraging loop:

```mermaid
flowchart LR
    A[Pick Surah] --> B[Hafazan]
    B --> C[Bank Hafazan]
    C --> D[Murajaah]
    D --> E[Mastery]
    E -->|Needs practice| D
    E -->|Strong| F[Strong Memorization]
```

The experience should feel as simple as Duolingo:

- One primary action on each screen.
- Short sessions with immediate feedback.
- Progress shown visually before numerically.
- Encouragement without guilt or punitive streaks.
- Child mode for learning; parent mode for setup and insight.
- Malay-first copy, with English localization available.

## Users and Modes

### Parent, age 25-45

Needs to create profiles, choose suitable goals, understand progress, manage subscription, and support the child without planning every session manually.

### Child, age 5-15

Needs to know what to do now, complete a short session independently, understand simple feedback, and feel progress.

### Shared-device model

- Parent authenticates and owns the account.
- Each child has a separate profile, mission, Bank Hafazan, XP, and mastery record.
- Entering parent-only areas requires a simple parent gate, such as a PIN or hold gesture.
- The active child remains selected between launches.

---

# 1. Information Architecture

```text
Hifzu.my
│
├── Entry
│   ├── Splash
│   ├── Onboarding
│   ├── Login
│   ├── Register
│   └── Reset Password
│
├── Parent Setup
│   ├── Create Child
│   ├── Select Child Level
│   ├── Pick Surah
│   └── Create First Mission
│
├── Child Learning
│   ├── Home
│   ├── Learn
│   │   ├── Pick Surah
│   │   ├── Hafazan Setup
│   │   ├── Hafazan Session
│   │   └── Session Result
│   ├── Bank Hafazan
│   │   ├── Surah List
│   │   ├── Surah Detail
│   │   └── Ayah Detail
│   ├── Murajaah
│   │   ├── Due Queue
│   │   ├── Murajaah Session
│   │   └── Revision Result
│   └── Mastery
│       ├── Overall Progress
│       ├── Surah Mastery
│       └── Achievement
│
└── Parent Area
    ├── Parent Dashboard
    ├── Child Switcher
    ├── Manage Children
    ├── Missions
    ├── Premium
    ├── Notifications
    └── Settings / Logout
```

## Content Hierarchy

1. **Today:** the single best next action.
2. **Learn:** select and memorize an ayah range.
3. **Bank:** see what has been memorized and what is weakening.
4. **Review:** revise ayahs selected automatically by Hifzu.
5. **Mastery:** understand long-term strength and celebrate progress.

---

# 2. Navigation Structure

## Child Navigation

Use four bottom tabs. Mastery is surfaced inside Home and Bank to avoid a crowded five-tab bar.

```text
┌────────────────────────────────┐
│ Home      Learn      Bank      │
│              Review            │
└────────────────────────────────┘
```

| Tab | Purpose | Default action |
|---|---|---|
| Home | Daily direction and progress | Continue today's task |
| Learn | Pick Surah and start Hafazan | Start or resume Hafazan |
| Bank | Memorized content and mastery | Inspect Surah progress |
| Review | Due Murajaah queue | Start due review |

## Parent Navigation

Parent tools open from the child avatar in the Home header.

```text
Child avatar
├── Switch Child
├── Parent Dashboard
├── Manage Missions
├── Manage Children
├── Premium
└── Settings
```

## Navigation Rules

- Hide bottom navigation during Hafazan and Murajaah sessions.
- Keep the next action in the lower thumb zone.
- Back from an active session opens `Pause session?`; never discard silently.
- Return from a completed session to its result, then Home.
- Tapping a due Bank item opens Murajaah, not Hafazan.
- Tapping a new or weak unmemorized item opens Hafazan.
- Parent-only financial and profile controls require the parent gate.

---

# 3. Screen List

## Entry and Setup

| ID | Screen | Primary action |
|---|---|---|
| E01 | Splash | Route automatically |
| E02 | Onboarding | Get Started |
| E03 | Login | Log In |
| E04 | Register | Create Account |
| E05 | Reset Password | Send Reset Link |
| S01 | Create Child | Continue |
| S02 | Select Level | Choose Level |
| S03 | Pick Surah | Select Surah |
| S04 | Mission Preview | Start Mission |

## Child Learning

| ID | Screen | Primary action |
|---|---|---|
| C01 | Home | Continue Today's Task |
| C02 | Pick Surah | Select Surah |
| C03 | Hafazan Setup | Start Hafazan |
| C04 | Hafazan Session | Check Recall |
| C05 | Hafazan Result | Finish |
| C06 | Bank Hafazan | Open Surah |
| C07 | Bank Surah Detail | Practice or Review |
| C08 | Ayah Detail | Start Recommended Action |
| C09 | Murajaah Queue | Start Review |
| C10 | Murajaah Session | Rate Recall |
| C11 | Murajaah Result | Finish |
| C12 | Mastery Detail | Continue Strengthening |
| C13 | Achievement | Continue |

## Parent and Commercial

| ID | Screen | Primary action |
|---|---|---|
| P01 | Parent Gate | Unlock |
| P02 | Parent Dashboard | View Child Detail |
| P03 | Mission Manager | Add or Edit Mission |
| P04 | Child Manager | Add or Edit Child |
| P05 | Premium | Start Premium |
| P06 | Subscription | Manage Plan |
| P07 | Notifications | Open Relevant Activity |
| P08 | Settings | Save Changes |

---

# 4. User Flow

## First-Time Parent

```mermaid
flowchart TD
    A[Splash] --> B[Onboarding]
    B --> C[Register or Login]
    C --> D[Create Child]
    D --> E[Select Level]
    E --> F[Pick Surah]
    F --> G[Mission Preview]
    G --> H[Home]
    H --> I[Start Hafazan]
```

## Daily Child Loop

```mermaid
flowchart TD
    A[Open Home] --> B{Unfinished session?}
    B -->|Yes| C[Resume Session]
    B -->|No| D{Murajaah due?}
    D -->|Yes| E[Start Murajaah]
    D -->|No| F[Continue Hafazan Mission]
    C --> G[Session Result]
    E --> G
    F --> G
    G --> H[Update Bank and Mastery]
    H --> I[Return Home]
```

## Core Learning Loop

```mermaid
flowchart TD
    A[Pick Surah] --> B[Choose Ayah Range]
    B --> C[Listen and Repeat]
    C --> D[Recall Without Text]
    D --> E[Save to Bank Hafazan]
    E --> F[Schedule Murajaah]
    F --> G[Review From Memory]
    G --> H[Calculate Mastery Score]
    H --> I{Mastery level}
    I -->|Learning or Weak| F
    I -->|Memorized| J[Longer Review Interval]
    I -->|Mastered| K[Strong Memorization]
    J --> F
    K --> L[Maintenance Review]
    L --> H
```

## Parent Progress Check

```mermaid
flowchart TD
    A[Child Home] --> B[Open Avatar]
    B --> C[Parent Gate]
    C --> D[Parent Dashboard]
    D --> E[Select Child]
    E --> F[View Weekly Progress]
    F --> G{Support needed?}
    G -->|Yes| H[Adjust Mission]
    G -->|No| I[Send Encouragement]
    H --> J[Child Home Updated]
    I --> J
```

## Premium Conversion

```mermaid
flowchart TD
    A[Premium Feature Gate] --> B[Benefit Preview]
    B --> C[Premium Plans]
    C --> D[Monthly or Yearly]
    D --> E[Checkout]
    E -->|Success| F[Return to Requested Feature]
    E -->|Failure| G[Explain and Retry]
```

---

# 5. Low-Fidelity Wireframes

The wireframes use a narrow mobile viewport. Bracketed rows represent buttons or fields.

## E01. Splash

```text
┌─────────────────────────────┐
│                             │
│                             │
│           HIFZU.my          │
│                             │
│ Setiap Anak Mampu Menjadi   │
│            Hafiz            │
│                             │
│             ○               │
│                             │
└─────────────────────────────┘
```

Route based on first launch, authentication, child profile, and active mission.

## E02. Onboarding

```text
┌─────────────────────────────┐
│ Skip                        │
│                             │
│       [Friendly visual]     │
│                             │
│ Hafazan langkah demi langkah│
│                             │
│ Pilih Surah, hafaz sedikit, │
│ dan ulang pada masa terbaik.│
│                             │
│           ● ○ ○             │
│ [          Next           ] │
│ I already have an account   │
└─────────────────────────────┘
```

Three pages: Easy Hafazan, Smart Murajaah, Visible Mastery.

## E03. Login

```text
┌─────────────────────────────┐
│ ←                           │
│ Welcome back                │
│                             │
│ Email                       │
│ [ name@email.com          ] │
│ Password                    │
│ [ •••••••••             ◉ ] │
│                             │
│ Forgot password?            │
│ [          Log In         ] │
│                             │
│ New here? Create account    │
└─────────────────────────────┘
```

Use inline validation and a generic invalid-credentials message.

## S01. Create Child

```text
┌─────────────────────────────┐
│ ←              Step 1 of 3  │
│ Siapa yang akan menghafaz?  │
│                             │
│          [ + Photo ]        │
│                             │
│ Child's name                │
│ [ Aisyah                  ] │
│ Date of birth               │
│ [ DD / MM / YYYY          ] │
│                             │
│ [         Continue        ] │
└─────────────────────────────┘
```

Only the name is required. Explain why age helps personalize the mission.

## S02. Select Level

```text
┌─────────────────────────────┐
│ ←              Step 2 of 3  │
│ Pilih tahap Aisyah          │
│                             │
│ ┌─────────────────────────┐ │
│ │ New Learner             │ │
│ │ Needs guided repetition │ │
│ └─────────────────────────┘ │
│ ┌─────────────────────────┐ │
│ │ Some Experience         │ │
│ │ Knows several Surahs    │ │
│ └─────────────────────────┘ │
│ ┌─────────────────────────┐ │
│ │ Confident Memorizer     │ │
│ │ Ready for longer ranges │ │
│ └─────────────────────────┘ │
└─────────────────────────────┘
```

Use behavioral descriptions instead of abstract Beginner/Advanced labels.

## S03 / C02. Pick Surah

```text
┌─────────────────────────────┐
│ ←              Step 3 of 3  │
│ Pilih Surah pertama         │
│ [ Search Surah...         ] │
│                             │
│ RECOMMENDED                 │
│ ┌─────────────────────────┐ │
│ │ 114  An-Nas            │ │
│ │ 6 ayahs · Easy start  ✓ │ │
│ └─────────────────────────┘ │
│                             │
│ 113  Al-Falaq       5 ayahs │
│ 112  Al-Ikhlas      4 ayahs │
│ 111  Al-Masad       5 ayahs │
│                             │
│ [       Select An-Nas     ] │
└─────────────────────────────┘
```

Show Arabic name, transliteration, ayah count, existing mastery, and recommendation reason. Search by number, Arabic, Malay, or transliteration.

## S04. Mission Preview

```text
┌─────────────────────────────┐
│ ←                           │
│ Your first mission          │
│                             │
│          An-Nas             │
│         Ayah 1-6            │
│                             │
│ 7 days       5 min/day      │
│ 6 ayahs      +150 XP        │
│                             │
│ Day 1   Listen + Ayah 1     │
│ Day 2   Ayah 2              │
│ Day 3   Review 1-2          │
│ ...                         │
│                             │
│ [       Start Mission     ] │
│ Adjust mission              │
└─────────────────────────────┘
```

Keep the plan understandable; do not expose scheduling algorithms.

## C01. Home

```text
┌─────────────────────────────┐
│ [Aisyah ▾]         🔥 5  🔔 │
│ Assalamualaikum, Aisyah     │
│                             │
│ ┌─────────────────────────┐ │
│ │ TODAY'S NEXT STEP       │ │
│ │ An-Nas · Ayah 3        │ │
│ │ About 5 minutes         │ │
│ │ ███████░░░  3/6 ayahs  │ │
│ │ [ Continue Hafazan ]    │ │
│ └─────────────────────────┘ │
│                             │
│ Murajaah: 4 ayahs due       │
│ Mastery: An-Nas  62%        │
│                             │
├─────────────────────────────┤
│ Home    Learn    Bank  Review│
└─────────────────────────────┘
```

Home chooses one primary card using this order: resume session, overdue Murajaah, today's mission, pick a mission.

## C03. Hafazan Setup

```text
┌─────────────────────────────┐
│ ←         Hafazan           │
│                             │
│ An-Nas                      │
│ Ayah 3 of 6                 │
│                             │
│ Today's method              │
│ 1. Listen                   │
│ 2. Repeat 5 times           │
│ 3. Recite without text      │
│                             │
│ Audio downloaded       ✓    │
│ About 5 minutes             │
│                             │
│ [       Start Hafazan     ] │
└─────────────────────────────┘
```

Defaults come from the mission. Advanced range controls remain under `Change ayah`.

## C04. Hafazan Session

```text
┌─────────────────────────────┐
│ ✕     An-Nas 3/6      02:14│
│ ████████░░░░░░░░░░░░        │
│                             │
│       مَلِكِ النَّاسِ       │
│                             │
│          [ ▶ Listen ]       │
│                             │
│ Repetitions                 │
│       [−]    3 / 5    [+]   │
│                             │
│ [       Hide and Recite   ] │
└─────────────────────────────┘
```

Recall state:

```text
┌─────────────────────────────┐
│ ✕     Recite from memory    │
│                             │
│          [ Reveal ]         │
│                             │
│ How did it feel?            │
│                             │
│ [ Try Again ] [ I Got It ]  │
│                             │
│ Need help? Play first words │
└─────────────────────────────┘
```

Use two child-friendly choices. Detailed mistake and accuracy controls can be parent-assisted or inferred from future recitation technology.

## C05. Hafazan Result

```text
┌─────────────────────────────┐
│                             │
│          Great work!        │
│             ★               │
│                             │
│ Ayah 3 added to your Bank   │
│                             │
│ +20 XP       🔥 6-day streak│
│ 5 repeats    4 minutes      │
│                             │
│ Review again tomorrow       │
│                             │
│ [            Done         ] │
│ Practice once more          │
└─────────────────────────────┘
```

Show what changed, reward, and next review. Celebration lasts briefly and respects reduced motion.

## C06. Bank Hafazan

```text
┌─────────────────────────────┐
│ Bank Hafazan                │
│ 18 ayahs saved              │
│                             │
│ [All] [Due] [Weak] [Strong] │
│                             │
│ ┌─────────────────────────┐ │
│ │ An-Nas             62%  │ │
│ │ ██████░░░░             │ │
│ │ 3/6 ayahs · 2 due      │ │
│ └─────────────────────────┘ │
│ ┌─────────────────────────┐ │
│ │ Al-Falaq           88%  │ │
│ │ █████████░             │ │
│ │ 5/5 ayahs · Strong     │ │
│ └─────────────────────────┘ │
├─────────────────────────────┤
│ Home    Learn    Bank  Review│
└─────────────────────────────┘
```

Bank Hafazan is a living memory map, not a historical list. Sort urgent items first.

## C07. Bank Surah Detail

```text
┌─────────────────────────────┐
│ ←          An-Nas           │
│ Mastery 62%                 │
│ ██████░░░░                  │
│                             │
│ 1  قُلْ أَعُوذُ...   Strong │
│ 2  مَلِكِ النَّاسِ     Due  │
│ 3  إِلَٰهِ النَّاسِ Learning│
│ 4  مِن شَرِّ...       Locked│
│ 5  الَّذِي...         Locked│
│ 6  مِنَ الْجِنَّةِ... Locked│
│                             │
│ [       Review 2 ayahs    ] │
└─────────────────────────────┘
```

Never use color alone. Every ayah has a text status and recommended action.

## C09. Murajaah Queue

```text
┌─────────────────────────────┐
│ Murajaah                    │
│ Kuatkan apa yang dihafaz    │
│                             │
│ ┌─────────────────────────┐ │
│ │ 4 ayahs due today       │ │
│ │ About 6 minutes         │ │
│ │ An-Nas 2 · Al-Falaq 2  │ │
│ │ [ Start Murajaah ]      │ │
│ └─────────────────────────┘ │
│                             │
│ Coming tomorrow: 3 ayahs    │
│ All caught up? Review any → │
│                             │
├─────────────────────────────┤
│ Home    Learn    Bank  Review│
└─────────────────────────────┘
```

The queue is automatic. Avoid asking children to understand spaced repetition.

## C10. Murajaah Session

```text
┌─────────────────────────────┐
│ ✕     Murajaah 1/4    01:08│
│ █████░░░░░░░░░░░░░░░        │
│                             │
│ Recite An-Nas, Ayah 2       │
│                             │
│          [ Reveal ]         │
│          [ ▶ Hint ]         │
│                             │
│ How was your recall?        │
│ [ Again ] [ Hard ] [ Good ] │
└─────────────────────────────┘
```

Use three review choices. `Again` returns the item within the same session; `Hard` schedules sooner; `Good` schedules later.

## C11. Murajaah Result

```text
┌─────────────────────────────┐
│         Bank stronger!      │
│             ✓               │
│                             │
│ 4 ayahs reviewed            │
│ 3 strong · 1 needs practice │
│ +35 XP · 6 minutes          │
│                             │
│ An-Nas mastery              │
│ 62%  →  68%                 │
│                             │
│ [            Done         ] │
└─────────────────────────────┘
```

Frame weaker recall as the next useful step, not failure.

## C12. Mastery Detail

```text
┌─────────────────────────────┐
│ ←       An-Nas Mastery      │
│                             │
│            68%              │
│       ███████░░░            │
│        Memorized            │
│                             │
│ Hafazan strength       80%  │
│ Recall strength        65%  │
│ Review consistency     60%  │
│                             │
│ Next milestone: Strong      │
│ Review 2 due ayahs           │
│                             │
│ [       Continue Review   ] │
└─────────────────────────────┘
```

Recommended child-facing levels:

```text
Learning → Growing → Memorized → Strong → Mastered
```

Parents may see the numerical score breakdown. Children primarily see the level, progress ring, and next action.

## P01. Parent Gate

```text
┌─────────────────────────────┐
│                             │
│       Parent Area           │
│                             │
│ Hold the button for 3 sec   │
│                             │
│ [      Hold to Unlock     ] │
│                             │
│ Use Parent PIN instead      │
└─────────────────────────────┘
```

The gate prevents accidental child access without creating heavy friction for parents.

## P02. Parent Dashboard

```text
┌─────────────────────────────┐
│ ←  Parent Dashboard         │
│ [Aisyah ▾]     Last 7 days  │
│                             │
│ 4 sessions      28 minutes  │
│ 6 ayahs added   78% recall  │
│                             │
│ CONSISTENCY                 │
│ M  T  W  T  F  S  S        │
│ ●  ●  ○  ●  ●  ○  ○        │
│                             │
│ Needs support               │
│ Review An-Nas ayah 2 twice  │
│ [       View Details      ] │
│                             │
│ Manage Mission              │
└─────────────────────────────┘
```

Give parents one supportive recommendation, not a dense report card.

## P05. Premium

```text
┌─────────────────────────────┐
│ ←       Hifzu Premium       │
│                             │
│ Bantu anak kekal konsisten  │
│                             │
│ ✓ More child profiles       │
│ ✓ Smart Murajaah planning   │
│ ✓ Full parent insights      │
│ ✓ Flexible custom missions  │
│                             │
│ [ Monthly ] [ Yearly -20% ] │
│ RM19.90 / month             │
│                             │
│ [       Start Premium     ] │
│ Restore purchase            │
│ Cancel anytime · Terms      │
└─────────────────────────────┘
```

Show price, renewal date, trial terms, and cancellation policy before checkout.

---

# 6. UX Notes

## Simplicity Principles

1. **One screen, one decision.** Secondary actions use text links or overflow menus.
2. **One daily recommendation.** Home decides whether Hafazan or Murajaah matters most.
3. **Progressive disclosure.** Children see simple levels; parents can inspect detailed scores.
4. **Recognition over recall.** Surah cards, status labels, and familiar icons reduce memory load.
5. **Short loops.** A standard session should take 3-7 minutes.
6. **Immediate consequence.** Every completed session visibly updates Bank, XP, or Mastery.

## Tone and Microcopy

- Warm, respectful, and specific: `Ayah 3 added to your Bank.`
- Avoid exaggerated praise after every tap.
- Avoid shame: replace `You missed your streak` with `Start again today.`
- Use `Needs practice` rather than `Failed`.
- Use Islamic greetings naturally, not as decoration on every screen.
- Address the child by first name where it improves warmth.

## Gamification

- XP rewards effort and completion, not Quran knowledge itself.
- Streaks represent consistency but can recover gracefully.
- Badges mark meaningful milestones: first Surah, seven reviews, first Strong Surah.
- Never rank children publicly or compare siblings.
- Do not make religious achievement feel purchasable through Premium.

## Mastery Model

The UI may combine these factors into one Mastery Score:

| Factor | Meaning | Suggested weight |
|---|---|---:|
| Hafazan accuracy | Initial successful recall | 35% |
| Retention | Recall after time has passed | 35% |
| Murajaah consistency | Reviews completed near due dates | 20% |
| Error trend | Mistakes reducing over time | 10% |

Recommended levels:

| Score | Level | UI action |
|---:|---|---|
| 0-24 | Learning | Continue Hafazan |
| 25-49 | Growing | Hafazan plus short review |
| 50-69 | Memorized | Continue scheduled Murajaah |
| 70-89 | Strong | Use longer review intervals |
| 90-100 | Mastered | Maintenance Murajaah |

Mastery must remain reversible. If retention decreases, the item returns to a shorter Murajaah interval without taking away earned achievements.

## Child Age Adaptation

### Ages 5-8

- Larger controls and less text.
- Audio-led instructions.
- One ayah at a time.
- Parent-assisted self-assessment.

### Ages 9-12

- Standard learning loop.
- Visible XP, streak, and simple Mastery levels.
- Two to three ayahs per session where appropriate.

### Ages 13-15

- Faster navigation and optional detailed stats.
- Flexible ayah ranges and custom sessions.
- Less playful visual treatment while retaining the same architecture.

## Accessibility

- Minimum 44 by 44 point touch targets; aim for 48 points on child screens.
- Support dynamic type without truncating Arabic text.
- Use a Quran-appropriate Arabic font with generous line height and RTL alignment.
- Pair every status color with text and shape.
- Add screen-reader labels for Arabic audio, progress, and status controls.
- Respect reduced motion and device audio settings.
- Provide downloadable audio and a clear offline/sync indicator.

## Loading, Empty, Error, and Offline States

| Context | Message | Primary action |
|---|---|---|
| No child | `Create a profile to begin.` | Create Child |
| No mission | `Choose a Surah for the next journey.` | Pick Surah |
| Empty Bank | `Completed ayahs will grow here.` | Start Hafazan |
| No review due | `All caught up for today.` | Review Any Surah |
| Offline | `You can continue with downloaded lessons.` | Continue Offline |
| Sync failed | `Your session is saved on this device.` | Retry Sync |
| Audio missing | `Download audio before starting.` | Download Audio |
| Subscription failure | `Payment was not completed. Nothing was charged.` | Try Again |

Never award duplicate XP when a locally saved session retries synchronization.

## Notifications

- Parent chooses reminder time and frequency.
- Default to one gentle daily reminder, not multiple alerts.
- Examples:
  - `Aisyah has 4 ayahs ready for Murajaah.`
  - `A 5-minute Hafazan session is ready.`
  - `An-Nas is now Strong. View the progress together.`
- Avoid guilt, urgency tricks, and notifications during configured school or sleep hours.

## Privacy and Safety

- Collect the minimum child data needed for personalization.
- Child name, recitation, and learning history are sensitive data.
- Do not include child identifiers or Quran recitation content in analytics.
- Parent controls deletion, export, audio retention, and notification preferences.
- Clearly distinguish automated estimates from teacher assessment.

## Suggested Product Metrics

- Setup completion rate.
- Time to first Hafazan session.
- Hafazan session completion rate.
- Percentage returning for first scheduled Murajaah.
- Weekly active children and parents.
- Ayahs moving from Learning to Strong.
- Review completion near due date.
- Four-week retention without relying solely on streak length.

## Core Analytics Events

```text
onboarding_completed
child_created
surah_selected
mission_started
hafazan_started
hafazan_completed
bank_surah_viewed
murajaah_started
murajaah_completed
mastery_level_changed
parent_dashboard_viewed
premium_viewed
checkout_started
subscription_activated
```

Analytics properties should use internal UUIDs and aggregate learning data, never child names or recitation content.
