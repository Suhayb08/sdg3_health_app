# Validation and remaining checks

Validated against the updated source on 15 December 2026 using Flutter 3.50.3 and Dart 3.14.3 in a Linux execution environment. The original project declares Dart >=3.13.4 within the 3.x series. This is not a claim that Windows or Android builds were executed.

## Completed

- `dart analyze lib test`: no errors and no warnings. Nine informational notices flag Flutter Material imports deprecated in the newer validation SDK. The existing imports are retained for compatibility with the project's earlier Flutter version.
- `flutter test --no-pub --reporter expanded`: **all 5 tests passed**.
- Database test: a real file-backed SQLite database retained a registered account and its password hash after close/reopen. Correct credentials verified, incorrect credentials failed. Activity creation, edit and deletion survived subsequent closes/reopens.
- Database test: one user's records could not be read, edited or deleted through another user's scoped methods. An activity name containing an apostrophe and SQL-like text remained an ordinary stored value. Duplicate email insertion was rejected.
- Widget tests: loading, empty, error and data views rendered, and Retry recovered from a failed read to a successful result. The onboarding smoke test and empty initial store test passed.
- The SQLite runtime used for native tests was checked against the dependency's published SHA-256 before use.

- `flutter build web --no-pub --no-web-resources-cdn`: release web build completed successfully. This verifies web compilation; it does not prove the original Windows F5 lifecycle.

## Browser restart correction

The previous project already inserted accounts into SQLite. The uploaded code did not reveal which browser origin/profile the earlier failed session used, so the original cause cannot be proved from the archive alone.

The corrected VS Code configuration and Windows script consistently use `http://localhost:7357` and the dedicated `.healthtrack-chrome` profile. This addresses changing origins and temporary Chrome profiles, either of which can hide earlier saved records from a later run.

Use START_HERE.md for the exact Windows F5 restart check. Keep the same extracted folder and launch configuration. Register once in the corrected environment, then reuse that account. Earlier temporary-profile accounts cannot be recovered from this source archive. This change saves the account record; it does not add automatic login or prefill the password.

## Limits

The automated database reopen test is not the same as exercising the complete Windows VS Code/Chrome F5 lifecycle. That exact workflow still needs confirmation on the original computer. No screenshots or results from that unexecuted workflow are fabricated. Android, iOS and desktop application builds were not tested. Calories are illustrative estimates, not measured fitness data.

The report is Souheb's Question 3 section, intended for merging into the group report. The group's cover sheet, GitHub link, other members' sections and required CRUD screenshots are not replaced by this section.
