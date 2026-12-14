# Release checklist (2.0.0, versionCode 11)

Work through these in order. **(owner only)** marks steps that need the signing secrets, Play Console or the owner's contact details.

## Before building

1. **(owner only)** *Play Console › your app › Setup › App integrity*: check whether Play App Signing is on. The next steps depend on it.
2. **(owner only)** *Terminal*: change the keystore password with `keytool -storepasswd -keystore <path to keystore>`. The old passwords are in public git history, so treat them as known.
3. **(owner only)** *Terminal*: change the key password with `keytool -keypasswd -alias <alias> -keystore <path to keystore>`. (A PKCS12 keystore refuses this command: there the key shares the store password, and step 2 has already changed it.)
4. **(owner only)** *If Play App Signing is on, in a terminal*: create a new upload key with `keytool -genkeypair -v -keystore upload-2026.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`, keep it outside the repository, and export its certificate with `keytool -export -rfc -keystore upload-2026.jks -alias upload -file upload_certificate.pem`. Changing passwords alone does not help if a copy of the old keystore leaked.
5. **(owner only)** *Play Console › Setup › App integrity*, if Play App Signing is on: request an **upload key reset** with that certificate, and wait until Google says the new key is active.
6. **(owner only)** *Play Console and [Google's Play App Signing help](https://support.google.com/googleplay/android-developer/answer/9842756)*, if Play App Signing is off: the app signing key itself is exposed. Read Google's guidance on lost or compromised keys and opt in to Play App Signing.
7. **(owner only)** *Editor*: update `android/key.properties` on your machine with the new passwords (and the new keystore and alias, if you made one). Check `storeFile` too: it must point to a keystore that exists (a relative path starts at `android/app`). On 14 December 2026 it pointed to a missing file, so release builds stopped. Never commit it.
8. **(owner only)** *Editor*: replace `[OWNER CONTACT EMAIL]` in `docs/privacy-policy.md` **and** in `privacyContactBody` in `lib/l10n/app_en.arb`, run `flutter gen-l10n`, and commit. Do this before building, or the app ships with the placeholder.

## Merge

9. *GitHub*: open a pull request from `revamp/v2` to `develop` (the default branch) and merge it.
10. *GitHub › Actions*: check that CI is green on `develop`.
11. *Browser, signed out*: check that <https://github.com/anushyasr/proportions_calculator/blob/develop/docs/privacy-policy.md> opens. It works only after the merge, and only while the repository is public.

## Build

12. **(owner only)** *Terminal, on the merged `develop`*: `flutter build appbundle --release`. It must **not** warn "key.properties not found".
13. *Terminal*: check the version with `bundletool dump manifest --bundle build/app/outputs/bundle/release/app-release.aab`: `versionCode="11"`, `versionName="2.0.0"`.

## Play Console (owner only)

14. *Testing › Internal testing*: create a release and upload `app-release.aab`. Paste the "What's new" text from `docs/store/listing.md`.
15. *Grow › Store presence › Main store listing*: enter the title and descriptions from `docs/store/listing.md`.
16. *Same page*: upload the graphics from `assets/brand/` (icon, feature graphic) and the screenshots from `assets/store/phone/` and `assets/store/tablet/`.
17. *Policy › App content › Data safety*: enter the draft from `docs/store/listing.md` ("no data collected or shared").
18. *Policy › App content › Privacy policy*: paste the URL from step 11.
19. *Policy › App content › Content rating*: fill in the questionnaire.
20. *Policy › App content › Target audience*: choose adult age groups; the app is not for children.
21. *Policy › App content › Financial features*: declare that the app provides no financial services (it is only a calculator). Confirm the right option in the Console's wording.
22. *Policy › App content › Ads*: "No, my app does not contain ads".

## Release

23. **(owner only)** *A real phone*: install the internal testing build from the opt-in link. Check that it updates over 1.2.0, opens, calculates, saves and shares.
24. **(owner only)** *Play Console › Production*: promote that release with a staged rollout (for example 20%), watch *Android vitals*, then raise it to 100%.
25. *Terminal*: tag the merged commit with `git tag v2.0.0`, then `git push origin v2.0.0`.
