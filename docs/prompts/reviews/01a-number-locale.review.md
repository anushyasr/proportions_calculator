# Review 01a – Number formatting for non-Latin-digit locales

**Verdict:** Accepted.

| Check | Result |
|-------|--------|
| `flutter analyze` | No issues |
| `flutter test` | 81/81 pass |
| Resolver: Latin-digit locales kept, native-digit locales → `en_<COUNTRY>` / `en`, junk tags → `en`, never throws | ✅ (code + table tests) |
| Sign decided from the rounded value, not the formatted text | ✅ |
| Manual check | Done by the coder with a per-app locale `mr-IN` instead of the system language. This is equivalent for Flutter's locale, so accepted. |

## Notes for prompt 02
- `_roundsToZero` is fixed at 2 decimals. When `AppNumberFormat` gets the decimals setting, the sign check must use the same digits that are shown.
- `Intl.defaultLocale` is set once at startup, so it doesn't follow a locale change while the app is running. Prompt 02 replaces this with `AppNumberFormat` built from settings plus the current device locale, and that version must react to locale changes.
