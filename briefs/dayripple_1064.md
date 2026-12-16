# Mission: test Dayripple 1.0.64 (test build) as a real user, and verify fixes

Read `AGENT_BRIEF.md` first: its tools, rules, budget and report format all apply.
This file adds the checks for this round. Do the numbered checks FIRST (in order), then
the persona's goal from `personas.json` with the remaining budget (about 40 actions in all; STOP at 45 and write the report: this run is paid per action).

This build is the first one with ALL FOUR app languages switched on (Korean, English, Traditional
Chinese, Japanese). The app should follow the phone's language on first launch. Treat any Korean
text on a screen of a non-Korean persona, a white/error screen (especially on the settings tab),
"tap had no effect", or the app closing to the launcher as MAJOR, and write which button and screen.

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
8. **First launch language and flash.** On the very first launch after install, take a screenshot
   as early as you can (right after the app opens) and another 3 seconds later. Expected: the
   screens are in the phone's language from the first visible frame. Write the language of each
   screenshot; if the FIRST one shows Korean text on a non-Korean persona, quote it (this is the
   known "Korean flash").
9. **Language list.** In settings the language choice should list: automatic, 한국어, English,
   繁體中文, 日本語. Write the list as you see it. Choose a DIFFERENT language, check the settings
   and the home tab change, force-stop and relaunch (check 7): the chosen language must still be
   active. Then set it back to automatic.
10. **Language leftovers** (non-Korean personas only, all 5 tabs): any Korean text on a screen in your
   language? Quote it exactly with the screenshot number.

11. **Third to-do draw chip (regression check).** Add 3 to-dos. Check the first two. The third row shows a
   small draw chip. Tap the third CIRCLE once: expected = the row is checked AND the draw screen
   appears exactly once. Close it. Un-check the third row, check it again: expected = NO second draw.
   (If you prefer, test the chip on a second day: tap the CHIP once: same result, and the row's edit/
   delete sheet must NOT open.) Write: draws on first tap (yes/no), count of draw screens, second draw (yes/no).
12. **Empty-day flash.** Right after relaunch (check 7) take a screenshot at once and again 3 s later.
   Expected: no text like "still an empty day" (ko 「아직 비어 있는 하루예요」, ja 「まだ何もない一日です」,
   en/zh equivalents) while your saved to-dos exist: only a light placeholder, then the list.
13. **Privacy link.** In settings tap the privacy policy link: expected it opens the page directly.
   (An emulator Chrome that shows its first-run screen is NOT an app defect: write it as "Chrome first run".)
14. **Japanese book view** (ja persona only): from the diary/book view, open 「本として見る」: expected a book
   page, not a blank white screen.
15. **Add sheet vs tab bar.** Open the add-to-do sheet: its buttons must not be hidden behind the bottom tab bar.

## Not defects (do not report)
- The app stays in a light paper look even when the phone is in dark mode (product decision).
- No ads are shown (ads are switched off in this build).
- Payment cannot complete on an emulator.
