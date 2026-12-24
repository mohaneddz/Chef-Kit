# Baseline

- Version: git tag `hci-baseline` (commit `6b22c6a`).
- APKs (not committed, kept in `docs/hci/apk/`): `chefkit_baseline.apk` (original server address) and `chefkit_baseline_demo.apk` (same code, pointed at the test server).

## State found

| Check | Result |
|---|---|
| Backend `/health` | 200 |
| Backend recipes and ingredients | 500, the database host no longer resolves |
| `flutter analyze` | 0 errors, 188 infos |
| `flutter test` | 66 passed, 12 failed |
| `flutter pub get --enforce-lockfile` | failed, lockfile out of date |

With the server down the original app cannot show recipes, sign in or load chefs.

## Test conditions

Both demo APKs talk to `tool/demo_server.py` through `adb reverse tcp:5000 tcp:5000`. It serves 97 recipes taken from the project's CSV, without photos. Chefs and notifications are made-up fixtures.

## Evidence

Emulator screenshots are in `evidence/before` and `evidence/after`. `evidence/after` shows the first pass. `evidence/screens` shows the current version, drawn by a test from the real app code instead of a device. The baseline cook sheet, results, loading and favourites screens were not captured.

After the baseline screenshots the test data grew (more recipes, ingredients and 20 invented chefs). Use the same test server for both builds when comparing them.
