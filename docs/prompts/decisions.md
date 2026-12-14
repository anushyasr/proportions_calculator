# Product decisions

These hold for every prompt. Only the owner changes them.

| Topic | Decision |
|-------|----------|
| App name | **Stock & Finance Calculator**, kept for Play Store continuity. The app started as "Proportions Calculator" and grew. In code, the name lives in exactly one constant, so a rename is a one-line change. The short launcher label is decided in the brand prompt. |
| Package / applicationId | `com.anushyasr.proportions_calculator`. This can never change: Play identifies the app by it. |
| Audience | **Global.** No country is the default. The currency symbol, number grouping (1,234,567 vs 12,34,567 vs 1.234.567) and decimal separator follow the device locale automatically, and the user can override each in Settings. Use neutral wording: "loan instalment (EMI)", not just "EMI"; "recurring investment (SIP)", not just "SIP". |
| Languages | English at launch. Every user-facing string goes through ARB-based localisation (`flutter gen-l10n`) so translations can be added later without code changes. |
| Platforms | Android phones and tablets are the release target. iOS must still compile but is not tested in this revamp. |
| Scope | The 4 existing tools are redesigned, **and new tools are added** (prompts 07 and 09). The app shell must scale to about 10–15 tools. |
| Versioning | Play currently has **versionCode 10 / versionName 1.2.0** (released Aug 4, 2026). The revamp ships as **2.0.0+11** or higher. `pubspec.yaml` still says `1.1.0+1`, so the version must be set correctly before any release build (prompt 12). |
| Visual style | **"Soft · Berry"** (chosen Dec 12, 2026 from mockups): light grey page, borderless white cards, one berry accent (`#A0185E` light, `#FF8CC6` dark), a solid berry result card, pastel tool tiles tinted by category, Plus Jakarta Sans. Light and dark are both first-class. Tokens live only in `lib/core/theme` (prompt 06). Brand assets (prompt 10) use the same palette. |
| Brand mark & label | **"Rising chart"** mark (three rising bars and a trend arrow, Berry palette), chosen Dec 14, 2026 from the design canvas. The launcher label is **"Finance Calc"** ("Stock & Finance" was cut off on the Pixel launcher; changed Dec 14, 2026); the store and in-app name stays "Stock & Finance Calculator". Masters live in `assets/brand/` (prompt 10). |
| Orientation | No orientation lock. Phone portrait, phone landscape, tablet portrait and tablet landscape are all supported. |
