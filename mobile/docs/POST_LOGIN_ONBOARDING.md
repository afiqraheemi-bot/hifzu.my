# Hifzu Post-Login Onboarding

## 1. User Flow

```text
Authenticated Parent
  -> Child Selection
  -> Create Child
     -> Name
     -> Age
     -> Gender
     -> Optional Avatar
  -> Pick Mission
     -> Curated Mission Catalog
     -> Mission Detail
        -> Review goal, duration, benefits and progress
        -> Start Hafazan
  -> Hafazan Session
```

Returning parents skip child creation and select an existing child. A mission detail page always sits between discovery and commitment so starting Hafazan is deliberate.

## 2. Information Architecture

```text
Parent Setup
  Child Profiles
    Create Child
    Select Child

Learning Plan
  Mission Catalog
    Juzuk 30
    Surah Al-Mulk
    Surah Yasin
    Surah Ar-Rahman
    Custom Mission
  Mission Detail
    Scope
    Estimated Duration
    Progress
    Benefits

Learning
  Hafazan Session
```

The mission catalog is intentionally curated. It does not expose the complete Quran structure as a reader or directory.

## 3. Low-Fidelity Wireframes

### Create Child

```text
+----------------------------------+
| <-  ======== 50%         1 / 2   |
|          [family art]            |
| Siapa yang akan memulakan        |
| perjalanan hafazan?              |
| Cipta profil anak...             |
|                                  |
| +------------------------------+ |
| | Nama anak                    | |
| | [Umur]          [Jantina]    | |
| | Pilih avatar (pilihan)       | |
| |  O   O   O   O   O           | |
| | [        Teruskan          ] | |
| +------------------------------+ |
+----------------------------------+
```

### Pick Mission

```text
+----------------------------------+
| <-  ===============      2 / 2   |
| LANGKAH SETERUSNYA               |
| Apakah misi hafazan anda?        |
| Pilih satu misi dan fokus...     |
|                                  |
| [icon] Juzuk 30              >   |
|        description               |
|        12 minggu  [progress]     |
|                                  |
| [icon] Surah Al-Mulk         >   |
| [icon] Surah Yasin           >   |
| [icon] Surah Ar-Rahman       >   |
| [icon] Misi Pilihan Saya     >   |
+----------------------------------+
```

### Mission Detail

```text
+----------------------------------+
| <-                               |
| +------------------------------+ |
| | MISI HAFAZAN                 | |
| | Surah Al-Mulk          [moon]| |
| | Surah pelindung...           | |
| +------------------------------+ |
| [30 ayat] [30 hari] [0%]         |
|                                  |
| Mengapa misi ini istimewa?       |
|  heart  Benefit                  |
|  route  Small learning steps     |
|  chart  Visible progress         |
|                                  |
| [       Mulakan Hafazan        ] |
+----------------------------------+
```

## 4. High-Fidelity UI Concept

- Soft lavender gradient canvas with white elevated cards.
- Poppins typography for a friendly, modern SaaS voice.
- Purple is used for commitment and progression; supporting mission colors improve scanning.
- Large rounded icon illustrations give each mission a memorable identity without resembling a Quran index.
- Progress is visible on every mission card, including the zero state.
- The detail hero creates a moment of commitment before starting a learning plan.
- Malay-first copy speaks directly to Malaysian parents while remaining simple enough for children.

## 5. Flutter Widget Hierarchy

```text
CreateChildPage
  Scaffold
    AuthBackground
      SafeArea
        SingleChildScrollView
          ProgressHeader
          AuthIllustration
          Headline / Subheadline
          AuthCard
            Form
              TextFormField
              DropdownButtonFormField (Age)
              DropdownButtonFormField (Gender)
              AvatarOption Row
              FilledButton

MissionPage
  Scaffold
    AuthBackground
      SafeArea
        AsyncValueView<List<Mission>>
          CustomScrollView
            Progress Header
            Mission Promise
            SliverList
              MissionCard

MissionDetailPage
  Scaffold
    AuthBackground
      SafeArea
        AsyncValueView<List<Surah>>
          CustomScrollView
            MissionHero
            StatCard Row
            AuthCard
              BenefitRow
            Optional Surah Dropdown
            FilledButton
```

## 6. UX Notes and Rationale

1. Child setup asks only for information required to personalize the experience. Avatar remains optional.
2. Age is constrained to the target audience of 5-15 years, reducing input errors.
3. The mission screen promotes five understandable goals instead of showing 114 Surahs.
4. Mission detail communicates effort and benefit before asking for commitment.
5. Upcoming missions are visible for product comprehension but cannot produce a broken start flow.
6. Juzuk 30 and custom missions use the Quran content currently available in Sprint 1.
7. The repeated language of mission, progress, duration, and Hafazan clearly positions Hifzu as a memorization platform rather than a Quran reader.
