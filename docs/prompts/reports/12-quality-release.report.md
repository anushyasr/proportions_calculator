# Report 12 – Quality & release

## Summary
Version is 2.0.0+11, release signing falls back to the debug key without `key.properties`, CI and a privacy policy (repo and app) are added, and large-text layouts are fixed. **Blocker for the owner:** signing with the real key fails, because `storeFile` in `key.properties` is an absolute path to a file that does not exist on this machine. I did not change the secrets.

## Checklist
| Item | Status | Note |
|------|--------|------|
| A1 version 2.0.0+11 | ✅ | `pubspec.yaml` |
| A2 versions in APK and AAB | ✅ | Checked on the debug-signed builds (lines below) |
| A3 About shows 2.0.0 (11) | ⚠️ | Comes from `package_info_plus`, no code change; not looked at on a device |
| B1 sign with the real key | ❌ | Fails: the keystore file is missing. Not tested with a working key |
| B2 debug fallback and warning | ✅ | Built without the file; certificate is `CN=Android Debug`. Flutter shows the warning only with `-v` |
| B3 clear errors | ✅ | Tried with a fake file: missing properties, missing keystore |
| B4 release APK and AAB | ⚠️ | Built in a clean worktree without `key.properties`, not with it |
| C1–C3 CI and badge | ✅ | Actions pinned to commit SHAs, `contents: read` |
| C4 not pushed | ✅ | |
| D1 registry sweep | ✅ | 11 tools × 2 sizes × 2 themes × 2 scales × fresh/valid |
| D2 Home, History, Settings, save sheet | ✅ | Plus the privacy screen |
| D3 semantics | ✅ | Split has no hero: its donut and legend are checked instead |
| D4 release-only checks | ✅ | Source test: no `print`, gallery behind `kDebugMode`. The five `debugPrint`s are all corrupt-data paths |
| E privacy policy | ✅ | Contact is `[OWNER CONTACT EMAIL]` in the doc **and** the ARB |
| F release checklist | ✅ | Secret rotation first |
| G checks | ✅ | See Verification |

## Release builds (debug-signed)
- APK: 55.1 MB (55,139,538 bytes). A copy for the review is at `build/review/app-release-debugsigned.apk` (ignored by git).
- AAB: 54.4 MB (54,388,601 bytes).
- APK: `package: name='com.anushyasr.proportions_calculator' versionCode='11' versionName='2.0.0' ... compileSdkVersion='37'`, `targetSdkVersion:'37'`, `application-label:'Finance Calc'`
- AAB: `android:versionCode="11" android:versionName="2.0.0" package="com.anushyasr.proportions_calculator"`
- Neither manifest has `INTERNET`.
- To rebuild while the key problem stands, use a clean worktree (`git worktree add --detach <dir>`), which has no `key.properties`.

## Fixes from the sweep
The overflow sweep passed on its first run. Rendering the screens at 2.0× showed problems that raise no error, and the semantics check found one more:

1. Segmented controls clipped labels or broke words ("By perce/ntage"): they now stack above 1.3× when a label does not fit.
2. The "Auto" decimals chip broke into two lines: compact segments shrink instead.
3. Long tool titles shrank to tiny text: above 1.3× they move under the toolbar, up to two lines.
4. The first floating label under "More options" was cut: more room above it.
5. Field helper and error text was truncated: up to 4 lines.
6. The Home heading lost its last words: all lines are laid out, scale capped at 1.5. The collapsed app name shrinks instead of truncating.
7. Home tiles broke names mid-word: one column fewer above 1.3×.
8. The app-wide "tap to close the keyboard" detector was an unlabelled tappable node over the whole screen: removed from semantics.
9. Split legend rows are now one screen-reader node each.

## CI on first run
Not run. I expect it to pass. The slow steps are the first `flutter build apk --debug` (Gradle 9.5, Android platform 37 and the NDK download, probably 10–15 minutes) and the Flutter download before the cache exists. Risks: platform 37 must be installable on the runner, and `gradle.properties` asks for up to 8 GB of heap, which a small private-repo runner may not have.

## Commits
```
eb80bd5 [12] Note the missing keystore path in the release checklist
31e6df4 [12] Only let key.properties problems stop release builds
9fa2a6e [12] Add CI workflow and release checklist
6fd5e41 [12] Add the privacy policy, in the repo and in Settings
6aa5734 [12] Fix large-text layouts and semantics; add registry-wide sweeps
94ec78d [12] Set version 2.0.0+11; fall back to debug signing without key.properties
```

## Verification
- flutter analyze: no issues
- flutter test: 1034 passed, 0 failed
- flutter build apk --debug: ok
- Manual run: none (no emulator, as the prompt allows). I checked layouts from test renders at 2.0×.

## Decisions & deviations
- Key problems stop only release builds, so a broken `key.properties` does not block debug builds.
- The tool title, Home grid and segment changes apply only above 1.3× text, so normal layouts are unchanged.
- The privacy policy also covers Copy (clipboard), and says a backup copy is managed in the user's Google account.
- The checklist notes that the policy URL works only while the repository is public.

## Known issues / follow-ups
- **Owner:** fix `storeFile` (or restore the keystore) before any Play build. If the keystore is lost, this becomes an upload key reset (checklist steps 4–5).
- **Owner:** replace the contact placeholder before building; it is visible in the app.
- At 2.0×, long labels in empty fields, the "D (solved)" label and tile descriptions still end in "…".
