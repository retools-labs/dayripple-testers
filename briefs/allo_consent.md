# Consent bar "turn off analytics" tap check (DEV-ATL, 12/11)

This is NOT an exploratory test. Run exactly these four commands, one at a time, and do
nothing else on the phone. Type each command EXACTLY as written, with nothing in front of it (no `APP_ID=...` prefix, no `cd`): anything else is refused. Never tap anything yourself, and never press an order button.

1. `python3 scripts/android/consent_tap.py results/<persona> 1 0`
2. `python3 scripts/android/consent_tap.py results/<persona> 2 0`
3. `python3 scripts/android/consent_tap.py results/<persona> 3 0`
4. `python3 scripts/android/consent_tap.py results/<persona> 4 12`

`<persona>` is your PERSONA id. Each command takes about one minute: set the Bash timeout to
240000 ms. After each, Read the `_before.png` and `_after4s.png` screenshots it saved.

Expected on every round: the consent bar closes and the page stays the same (no shop card,
such as the Kyochon card under the bar, opens).

Then write `results/<persona>/report.md`: the WebView version
(`adb shell dumpsys package com.google.android.webview | grep versionName`), then for each
round the script's printed lines copied exactly, plus one sentence on what the two
screenshots show. Also write `results/<persona>/findings.json` as
`{"score": 10, "issues": []}`, adding one issue per round where a page or card opened or the
bar stayed.
