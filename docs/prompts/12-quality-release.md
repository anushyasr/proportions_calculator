# Prompt 12 – Quality & release

> **To the coder:** you implement this prompt. Write the code, run the checks, and write the report.

Read first:
- `docs/prompts/README.md`
- `docs/prompts/decisions.md`
- `docs/prompts/reviews/11-store-listing.review.md`

Work on `revamp/v2`, with commits prefixed `[12]`.

**Never print, copy, log or commit** anything from `android/key.properties` or a keystore. Don't change the signing secrets: rotating them is the owner's job (section F).

Emulators: none needed. If you do run one, run one at a time, with its window visible.

## Goal

Make the app ready for Play:
- the right version;
- release builds that work with or without the signing file;
- CI on GitHub;
- a sweep for large text and layout problems across all tools;
- a privacy policy;
- a release checklist the owner can follow.

The reviewer then does the final device review **on the release build**.

## A. Version

1. Set `version: 2.0.0+11` in `pubspec.yaml`. Play has versionCode 10 / 1.2.0.
2. Check that both the release APK and the AAB carry versionCode 11 and versionName 2.0.0 (`aapt2 dump badging` for the APK, `bundletool dump manifest` or equivalent for the AAB). Paste the lines into the report.
3. Settings › About then shows "Version 2.0.0 (11)". This comes from `package_info_plus`, so no code change should be needed: confirm it.

## B. Release signing

1. **With `android/key.properties` present:** sign the release with it, as today.
2. **Without it** (CI, other machines): the release build type falls back to the **debug** signing config, and Gradle logs a clear warning: "key.properties not found: release build is signed with the DEBUG key and cannot be uploaded to Play".
   - Play rejects debug-signed bundles, so this can't ship by accident. It lets the reviewer install a release APK on the emulator.
3. Keep reading the four properties as today. Fail with a clear message if the file exists but a property is missing or `storeFile` doesn't exist, instead of an obscure Gradle error.
4. Release keeps Flutter's defaults for code shrinking. Build both:
   - `flutter build apk --release` (for the reviewer);
   - `flutter build appbundle --release`.

   Report each size. Run them on this machine with `key.properties` present, but **don't commit or upload** the outputs. If signing with the real key fails because of the file's contents, stop and report it. Don't try to fix the secrets.

## C. CI (GitHub Actions)

1. Add `.github/workflows/ci.yml`:
   - runs on pushes and pull requests to `develop` and `revamp/v2`;
   - `ubuntu-latest`, Java 17;
   - Flutter **3.50.1** pinned (e.g. `subosito/flutter-action` with `flutter-version: 3.50.1`, `channel: stable`, cache on);
   - steps: `flutter pub get`, `flutter analyze`, `flutter test`, `flutter build apk --debug`.
   - No secrets, and no release builds in CI.
2. Pin every action to a full commit SHA, with the version in a comment. Set the workflow's `permissions:` to `contents: read`.
3. Add a CI status badge to `README.md`.
4. Don't push: the reviewer pushes. In the report, say what you expect CI to do on first run (for example, any step that is slow on Linux).

## D. Quality sweep

1. **Every tool at every size, by registry.** Add one widget test that loops over `toolRegistry`. For each tool, at:
   - 360 × 800 and 1280 × 800;
   - light and dark;
   - text scale 1.0 and **2.0** (`MediaQuery` `textScaler`);
   - a fresh form and a form with valid example inputs (reuse the summary tests' `valid` map);

   it pumps the tool page through the shell and checks there are no exceptions and no overflow (`tester.takeException()` is null).

   Fix what it finds. Common fixes:
   - labels that need `maxLines` or `Flexible`;
   - segmented controls that need to wrap or scale down at 2.0;
   - stat rows that should go to one column at large text.

   List every fix in the report.
2. **Home, History, Settings and the save sheet** get the same check at 360 × 800, text scale 2.0, light and dark.
3. **Semantics spot check.** In a test with `SemanticsTester` or `tester.getSemantics`, check that each tool's hero exposes its label and value as one readable node, and that icon-only buttons (copy, save, share, overflow, favourite, settings, history) have labels. Add any labels that are missing.
4. **Release-only checks:**
   - the component gallery stays debug-only (it is behind `kDebugMode` today; keep it so, and add a test if practical);
   - no `print` calls in `lib/`. `debugPrint` still prints in release builds, so keep it only for rare error paths (such as corrupt stored data), never on every frame or keystroke.

## E. Privacy policy

Play requires a privacy policy URL for every app.

1. Write `docs/privacy-policy.md`, in plain English, short and true to the app:
   - no account, no ads, no analytics, no network access;
   - inputs, history, favourites and settings are stored on the device;
   - Android Auto Backup may copy them to the user's Google account;
   - sharing happens only when the user taps Share, through the system sheet;
   - how to delete everything (Settings › Your data › Delete all app data, or uninstall);
   - a contact line with the placeholder `[OWNER CONTACT EMAIL]`. **Don't invent or look up an email address.** The owner fills it in;
   - an effective date (the day you write it).
2. **In-app:** Settings › About gets a "Privacy policy" row that opens an in-app screen showing the same text.
   - The text comes from ARB strings (or one long ARB string per paragraph) so it can be translated later.
   - No network and no `url_launcher`: the app has no INTERNET permission, and adding a browser-launch dependency isn't needed for this.
   - Keep the in-app text and `docs/privacy-policy.md` the same in substance. Add a test that the screen opens.
3. **The URL for Play** is the GitHub page of `docs/privacy-policy.md` on the default branch, once merged. Put the expected URL in the checklist (section F), noting it only works after the merge to `develop` (or whichever branch is the default).

## F. Release checklist (`docs/release-checklist.md`)

A numbered list for the **owner**. Each step is one action, with where to do it. It must include:
1. **Rotate the signing secrets first.** The old `key.properties` passwords are in public git history.
   - Change the keystore and key passwords with `keytool -storepasswd` / `-keypasswd`, then update `key.properties` locally.
   - If Play App Signing is on, request an **upload key reset** in Play Console (Setup › App integrity) and use a new upload key.
   - If Play App Signing is off, the key itself is exposed: read Google's guidance on lost or compromised keys and opt in to Play App Signing.
2. Merge `revamp/v2` into `develop` (and into the default branch if different), check CI is green, and confirm the privacy policy URL opens.
3. Build: `flutter build appbundle --release`, then check versionCode 11 / 2.0.0.
4. Play Console:
   - upload to **Internal testing** first;
   - store listing: texts and graphics from `docs/store/listing.md` and `assets/store/`, `assets/brand/`;
   - Data safety from the draft;
   - privacy policy URL;
   - content rating questionnaire;
   - target audience (not children);
   - the financial features declaration (the app is a calculator and provides no financial services; confirm the right option in the Console);
   - ads: none.
5. Test the internal build on a real phone, then promote to production with a staged rollout (e.g. 20%).
6. Tag the release: `git tag v2.0.0` on the merged commit.

Mark which steps only the owner can do: secrets, Play Console, the contact email.

## G. Checks

- `flutter analyze` clean, all tests pass, `flutter build apk --debug` OK.
- The release APK and AAB build (B4). Report sizes and the version lines (A2).
- CI file added, not run (C4).

## Acceptance criteria

- Version 2.0.0+11 everywhere it shows.
- The release build signs with `key.properties` when present, and falls back to debug signing with a loud warning when not.
- The CI workflow uses pinned actions and read-only permissions, and its badge is in the README.
- The registry-wide test at 360 / 1280 × light / dark × text 1.0 / 2.0 × fresh / valid passes, and fixes are listed.
- The privacy policy is in the repo and in the app, with the owner's contact as a placeholder.
- `docs/release-checklist.md` exists, with the secret rotation first.
- No secrets in any output, file or commit.
