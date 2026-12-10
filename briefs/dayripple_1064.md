# Mission: test Dayripple 1.0.64 (test build) as a real user, and verify fixes

Read `AGENT_BRIEF.md` first: its tools, rules, budget and report format all apply.
This file adds the checks for this round. Do the numbered checks FIRST (in order), then
the persona's goal from `personas.json` with the remaining budget (about 40 actions in all).

This build has code shrinking (R8) turned on for the first time. R8 can silently remove code
that is only reached by reflection, so a button may look normal and do NOTHING. Treat any
"tap had no effect", white screen, or app closing to the launcher as MAJOR, and write which
button and which screen.

## Checks (write a line for each in the report, with screenshot numbers)

1. **Third to-do, first tap.** Add 3 to-dos (any test text). Tap the completion circle of the
   first two. Take a screenshot: is anything (a hint bubble, a chip) covering the third row?
   Then tap the third circle ONCE. Expected: it is checked on that first tap. Write:
   covered (yes/no), checked on first tap (yes/no). If a hint bubble shows, write its text and
   where it sits.
2. **Save with the keyboard open.** Open "할 일 더하기" (or the add button in your language),
   type a test word, and WITHOUT closing the keyboard tap the save button ("남기기" or its
   translation). Expected: the to-do is saved, the sheet closes, you stay in the app. Do it
   twice. Write for each: saved (yes/no), still in app (yes/no).
3. **Sheet with the keyboard open.** While typing in that sheet, can you see or scroll to the
   repeat options (once / every day / pick days)? Write yes/no with the screenshot.
4. **Every tab works.** Tap each bottom tab once (5 tabs). On each, tap one main button.
   Write any tab or button that did nothing.
5. **Settings (틀짜기 / settings tab).** Open the language setting, switch to another language,
   go back to the main screen, check the text changed, then switch back to your persona's
   language. Open the lifetime-pass sheet if you find it and close it: NEVER press buy,
   restore or any payment button. Open the privacy policy and come back.
6. **Share.** If a share button exists (diary card, yesterday card), open the share sheet and
   cancel it. Expected: the system share sheet appears; nothing crashes.
7. **Relaunch.** At the end: `adb shell am force-stop <package>` then
   `adb shell monkey -p <package> -c android.intent.category.LAUNCHER 1`. Expected: your
   to-dos and diary are still there.
8. **Language leftovers** (non-Korean personas only): any Korean text on a screen in your
   language? Quote it exactly with the screenshot number.

## Not defects (do not report)
- The app stays in a light paper look even when the phone is in dark mode (product decision).
- No ads are shown (ads are switched off remotely).
- Payment cannot complete on an emulator.
