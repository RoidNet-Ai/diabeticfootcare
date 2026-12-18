# diabeticfootcare

Daily diabetic foot check: what to look for, how to check, footwear and nail rules, and the signs that need same-day care, in English and Arabic.

- Package: `com.roidnet.diabeticfootcare`
- Name: Diabetic Foot Check / فحص قدم السكري
- Content: 43 guide entries in English and Arabic, 7 sections, 0 programme weeks, 4 log fields.
- Languages: English and Arabic, full RTL, Latin digits.
- Storage: on device only (shared_preferences). No account, no network calls, no analytics, no ads.

## Checks

```
flutter pub get
flutter analyze
flutter test
```

`test/owner_rules_guard_test.dart` is the fleet guard. `test/content_test.dart` fails when a section or entry is thin, when Arabic is missing, or when the sources and disclaimer are not there.

## Sources

- NICE NG19: Diabetic foot problems, prevention and management: https://www.nice.org.uk/guidance/ng19
- NHS: Type 2 diabetes, foot care: https://www.nhs.uk/conditions/type-2-diabetes/
- NHS: Peripheral arterial disease: https://www.nhs.uk/conditions/peripheral-arterial-disease-pad/
- NHS: Athlete's foot: https://www.nhs.uk/conditions/athletes-foot/

## Status

Built, analysed and tested locally. Not uploaded to Google Play or the App Store, not signed with his keys, not published. Store copy is in `docs/store-copy.md`.
