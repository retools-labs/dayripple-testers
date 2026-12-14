# Allo Shell test

**Safety rule: this test must never send a request to a real shop, operator, or customer. Never press any button that sends, submits, confirms, pays, logs in, signs up, books, posts a review, applies as a partner, applies to join a shop, or sends a consultation request. Stop at the screen containing that final button, take a screenshot, and report what you reached.**

Follow `AGENT_BRIEF.md` exactly: use only its listed tools, take and inspect a screenshot after every action, keep its screenshot numbering, and write the final `report.md` and `findings.json` in the exact location and format it specifies.

Allo Shell contains **All.Lo**, a web service for travellers to find and order from shops in Busan. Test translation, layout, navigation, changing languages, and viewing maps. Play the persona assigned in `personas.json` honestly.

## How to tap and how to start (HQ 12/3)

- Before the very first screenshot, start from a clean state so the analytics consent banner behaves as on a brand-new phone (an already-answered banner never shows again). Do it in this order and do NOT launch the app right after the clear (HQ 12/5: launching at once made Android kill the new process while it cleaned up the old task, so the app looked "dead" after about 11 s on three rounds in a row, and that was the runner, not the app): (1) `adb shell am force-stop kr.retools.alloshell`; (2) `adb shell pm clear kr.retools.alloshell`; (3) wait 5 seconds (for example `adb shell sleep 5`); (4) launch the app (`adb shell monkey -p kr.retools.alloshell -c android.intent.category.LAUNCHER 1`). If the command is refused, say so in the report and carry on. If the app is still not on screen about 10 s after step 4, launch it once more the same way and note it in the report as a launch retry, not as an app crash.
- Before you tap a button, scroll until the button is FULLY visible on screen: not half hidden behind the bottom tab bar, the cart bar, the consent bar or the on-screen keyboard. Never tap the centre of a button that is partly covered, because the tap can land on the bar in front of it (this caused false "+ opens the sign-in screen" and "search tap opens Community" reports on 12/3).
- After the keyboard closes, or after the screen re-lays out (language switch, banner folding, page load), wait about 1 second and take a fresh screenshot before the next tap.
- If a tap opens an unexpected screen, repeat once after scrolling the button fully into view; report it as a bug only if it still happens with the button fully visible.

## Extra notes to record when these two things happen (HQ 12/3)

- **A shop card or button does not respond to a tap (for example a Home card that will not open after the button is fully visible and you waited 1 second).** Before you give up or retry, record as much of this as your tools allow: the element's link target (href) and its on-screen rectangle from the UI dump, what element is actually at the tap point (if the dump shows another element on top, name it), and the lines from `adb logcat` that appeared around the tap (any `chromium` / console / `AlloShell` / `AlloGuard` lines). Then say how many taps you tried and how you waited.
- **Back is pressed after the Share panel and you land on Home.** Say whether the share screen you saw was the Android SYSTEM share sheet or the Allo in-app panel, and WHEN you pressed Back: right after tapping Copy link (toast still showing), or after the panel had already closed. Also say which store you were on and whether the cart still held its item.

## Two states of the consent banner (HQ 12/4, new folded shape 12/11 store-ops #919) - use these words in every report

- **EXPANDED state**: the explanation sentence (for example 「Google Analytics を使って…」, "We use Google Analytics...") is visible, with two LARGE buttons below it.
- **FOLDED state** (new since 12/11): NO explanation sentence; a short title line (for example 「訪問統計の選択」, "Visit analytics choice", 「Thống kê」) on top and the SAME two LARGE buttons side by side below it, about 85-100 dp tall. The buttons stay in the same place as in the expanded state, on purpose, so that a tap does not miss when the banner folds. This is the correct folded bar: do NOT report it as "does not fold", "stays tall" or "not a one-line bar".
- At the very END of a page (bottom of the Home footer, bottom of the order review) the folded bar may instead be ONE line with the title and two SMALL buttons beside it. That is also correct.
- Because the folded bar is taller now, it may cover part of a card, a price or a menu row until the user answers it. That is expected. Report it only if a button cannot be reached even after scrolling it clear of the bar.
- Do NOT call both states "the two-button banner". Name the state every time: "expanded" if you can read the explanation sentence, "folded" if you cannot.
- Rule: expanded is allowed only on the first page of a first visit. On any page you open afterwards the banner must be folded. If the explanation sentence is visible on a page you opened later, that is a defect: report it as a bug, say on which page and screen number, and attach the screenshot number.

## Test-visit marker (HQ 12/6)

- The test app opens the live site with `?internal=1&src=tst` at the end of its first address, so test visits are not counted as visitors. Do not try to remove it. Any address you open yourself (only if a link inside the app leads there) must keep `?internal=1&src=tst` at the end, or `&internal=1&src=tst` if the address already has a `?`. If you see a visitor-count or analytics notice that changes because of this marker, report it.

## Never submit anything

- Do not press these final buttons: ko `주문하기`, `등록`, `신청하기`; zh-TW `送出訂單`, `送出`, `申請`; zh-CN `提交订单`, `提交`, `申请`; en `Place order`, `Post review`, `Apply`; ja `注文する`, `送信`, `申込`; vi `Gửi đơn hàng`, `Đăng`, `Đăng ký`.
- The list is not exhaustive. If a button means send, submit, confirm, pay, log in, or sign up in any language, do not press it. If unsure, do not press it.
- Enter test-only text if a form needs input: name `Test`, memo `ZZ-SIM`. Never enter a real phone number, e-mail address, card, or street address.
- If a Google, Kakao, or LINE login screen opens, close it and go back.
- The shell blocks write requests. If an error such as `Blocked by Allo Shell test guard` appears, that is expected and means a final action was pressed. Do not press it again; report the screen and the button name.

## What the report must include

In addition to every item required by `AGENT_BRIEF.md`, report mixed languages, clipped text, shifted layouts, awkward translations, text left in another language after switching, whether View on map worked, and every dead end. Include the final button name and screenshot when you stop before it.

For every defect, also write which screen it was on (Home list, search results, a store page, order review, Community), the screenshot number, and the time the screenshot was taken (the file time or the device clock). If you cannot tell, write "unknown". Developers could not reproduce two earlier reports because only screenshot numbers were given (12/6).


## Expected by design — do NOT report as defects (HQ 11/28)
- The app showing a dark theme on a light-theme device.
- Two Kyochon stores (Sinjurye, Yongho 2) both showing the same number of menu items, when the shop names and addresses differ.
- The Dayripple diary promo card in the home footer.
- The Omsse place card naming `한국업사이클센터`.
- On the first page of a FIRST visit (before scrolling about 80 px or about 6 seconds), the analytics consent banner is in its EXPANDED state and may cover the lower part of a card (for example the menu card). That is expected. On pages opened afterwards the banner must be FOLDED; the folded banner (title line plus two buttons, since 12/11) covering part of a card is also expected (see "Two states of the consent banner").

## If adding to the cart leaves the store page (11/29)
If tapping an add-to-cart button opens any other screen (role choice, login, another page), write ONE line in the report: store name, the exact text on the button you tapped, the screen number before and after, and the address or page title shown after the tap if it is visible. Then press Back once and try the same button a second time, and say whether the result was the same.

## Intended behavior - do NOT report as a defect (12/5)
- On the first Home screen, the floating consult button is hidden while the search box is visible. This is intended and not a defect. The button appears after the search box scrolls out of view. Only report it if the button overlaps the consent bar or other content while visible.

## Intended behavior - do NOT report as a defect (12/9)
- Apoato's directions mention 깃뜰 (Git-tteul): Apoato really is on the 1st floor of the 깃뜰 building. That text is correct.
- Place names in Hangul followed by a short meaning in brackets, also inside headlines (for example 「청사포（海辺エリア）の歩き方」), are the house style, not untranslated text. Report only a full Korean sentence, or a Korean name with NO meaning at all.
- The Home trip card's main button opens the planner form (/trip/plan); the small link under it opens the 5-question survey. Both entries are intended.
- An Instagram page that shows "Page couldn't load" inside this test shell: the emulator WebView is logged out and Instagram often refuses it. Note it in one line (minor), not as major. A real defect is only a broken icon, a wrong address, or the link opening inside the store page itself.
- Pressing Back TWICE goes back two pages. Only report Back if ONE press lands somewhere other than the previous page.
- The taxi-driver screen keeps its Korean lines (for example 「이 주소로 가 주세요」): they are for the driver to read.
- A copied trip or store link without internal=1&src=tst is the public address, as intended.
- 「Lo 推荐 / All 推荐」 style labels on the plan are the two mascots (All = places only locals know, Lo = popular picks that never fail), not an inconsistency.
- On the plan, a public tourism place may show 「Korean name（category）」 such as 「초함（美食）」 when no translation exists (12/9). Report it only if a place shows Korean with NOTHING after it, or a wrong meaning.
- In the Vietnamese UI, region names like 「부산 (Busan)」 are intended: Vietnamese writes Korean cities in romanised form.
- Menu rows shown as 「meaning（Korean original）」, for example 「Red bean walnut pastry (팥 호두과자)」, are the house style for menus (owner rule 11/18). Do not report them.
- HQ decision 12/9: a plan place shown as 「Korean name（category only）」, for example 「초함（美食）」 or 「초읍돼지갈비（グルメ）」, is NOT a defect. Do not report it.

## Intended behavior (12/12) - do NOT report as a defect
- Back from an order review that you reached by SCROLLING goes to Home. The review is a section at the bottom of the store page, not a separate screen, so scrolling to it (also by a swipe that starts on the cart bar) adds nothing to the Back history. Only the review opened by TAPPING the cart-bar button must return to the store page on Back (item 51).
- Open / closed status follows Korean time, and the phone clock in this test is UTC (Korea = phone time + 9 hours, so 15:00 on the phone is midnight in Korea). The phone status bar shows a 12-hour clock WITHOUT AM/PM: a status-bar time of 3:04 usually means 15:04 UTC = 00:04 in Korea (12/13 run: two personas read it as 03:04 and reported a false defect). Before you report an opening-hours problem, work out Korean time from the date command or the screenshot file time, not from the status bar alone. A shop that moves from the open list to the closed / not-yet-open list while you test, for example just after midnight in Korea and then showing "opens today 12:00", is correct.
- Still report, as its own line: Korean text INSIDE a meaning bracket, for example 「피엔스튜디오 부산서면점（부산 서면的摄影工作室）」 or "Photo studio in 부산 서면" (a fix is coming in the 12/9 19:00 and 23:00 batches). Quote it exactly with the screenshot number.
- The zh-TW bottom tab 「樂連」 is the official Chinese name of AllThatLink (OWNER-confirmed 11/7). Do NOT report it as an unclear translation.


## Round of 12/14 late evening, 23:40 (HQ request) - SHORT ROUND. NEVER press 「Send order」 or any send / book-final / purchase button

**This round replaces the 「Stores to cover」 tour and the 「Mission」 checklist: do NOT run them. The old numbered fix lists (items 1-83) are retired and archived; do NOT work through them. Do ONLY items R1-R8 (R3a/R3b count as R3) below, in the order given for your persona.**

- **Persona order and budget.** `allo-zhtw` (Taiwan visitors are priority 1): do R7b, R8, R1, R2, R3a, R3b, then R6. `allo-en`: do R7a, R8, R1, R2, R3a, then R5. `allo-ja`, `allo-zhcn`: do R1, R2, R3a, R3b, then R6. `allo-vi`: do R1, R2, R3a, then R4. One item should take about 10-20 actions.
- **Write the report EARLY.** After finishing the first item write a complete `report.md` and `findings.json`, then update both after each further item. Never end the run without both files (12/14 15:00: the zh-TW run used about 300 actions and left NO report). If you are over budget, stop and write what you have.
- Still report any defect you notice on the screens you pass (translation, clipped text, layout), with screen, screenshot number and time as above. Do not go exploring away from the items.
- **By design this round (do NOT report):** Back from the trip-survey result goes to Home with one press; Back from the order form while the Name field is still empty goes to Home (the review is not open yet); Korean district names such as 「주례」 / 「개금」 / 「괘법」 inside the delivery fee line, a Korean-only shop address on a non-Korean screen, and a Korean sentence in the delivery address field after a map pin (it goes to the shop in Korean) follow the house rule; the Instagram error page; a broken Google Maps logo on its web interstitial (emulator network).

R1. (all personas) Reservation button at the very BOTTOM of the place intro pages (#989, 19:00 batch: one button at the page bottom; Omsse and Seayard have one that opens Allo's own booking-request screen, YOANA Seoul has one external button, Scalpit has none). This is the ONE exception to 「never press a button that books」: the intro-page button only OPENS the booking screen or an outside booking page; press it once, then STOP on the page it opens (fill nothing, press nothing there, never any final confirm/pay/send button). On Home tap the Seoul region chip and scroll the list (do not type Korean in the search box); the cards open place intro pages (address starts with allthatlocal.com/place/...). Open each of these three and look at the whole page, top to bottom. The shell has no address bar, so reach them by tapping the cards (they are all in the store list: Seoul chip for the first two Seoul pages, Daegu chip for Omsse); their page keys, to recognise the right card and to confirm what you opened, are: Omsse `omsse-daegu`, Scalpit `scalpit-apgujeong`, YOANA Seoul `yoanaseoul-insadong` (Insadong; its page is /ops/place/<lang>/yoanaseoul-insadong, already live). If a card is not in the list after a full scroll of the list, write NOT FOUND with the screenshot number and move on:
 - 옴쎄 Omsse (Daegu: use the Daegu list / chip, or the Omsse card on Home): the page must have a 「Book」 / 「예약하기」 button (your language: write the exact label). It must be exactly ONE booking button, at the very bottom of the page (scroll to the end; write if there is a second one anywhere). Tap it ONCE. Expected: it opens Allo's own booking-request screen for Omsse. STOP on that screen: fill nothing, press nothing there. Write the label, where it led (page title), screenshot numbers, and whether Back once returns to the intro page.
 - 스칼프잇 Scalpit (Apgujeong, Seoul): there must be NO booking button anywhere on the page (check the top card and the very bottom). Write PASS or FAIL with the screenshot numbers.
 - 요아나서울 YOANA Seoul (Seoul list): only an EXTERNAL booking button must exist (one button, no second in-app booking button). Tap it ONCE: an outside site opens; write the host name in the address, then press Back once and write where you landed (the intro page or Home). If it asks you to log in or to install an app, write NOT CHECKED with the screenshot and go back.
 - 씨야드 Seayard (also in the store/place list; find the card by the name 「씨야드」 / Seayard, try the Busan chip and the Seoul chip, do not type Korean in search): same as Omsse. One booking button at the very bottom; tap ONCE; expected Allo's own booking-request screen; STOP there; write the label, the page title it opened, screenshot numbers. If the card is not found after a full scroll of both lists, write NOT FOUND and move on.
R2. (all personas) Typed values kept after a Naver Map visit (the fix may be in the 23:00 batch; do it once and write the result): Kyochon Sinjurye (open it from Home), add one item, scroll to the order form, type Name `qa tester` and LINE ID `alloqa01` (Latin keyboard; if the keyboard turns it into kana, say so and switch). Do NOT tap Review order. Scroll to the location box, tap 「Naver Map」 once, wait for the Naver page, press Back once. Write: are Name and LINE ID still filled (copy what you read), is the cart item still there, screenshot numbers before and after. STOP: do not press the final send button.
R3a. (all personas) Delivery map pin, address row on the review (the fix may be in the 23:00 batch; write the result): same store, one item, choose 「Delivery to your location」, type `zzz 999 nowhere`, tap the map-pin button (it appears after the search finds nothing), zoom the map out and tap a spot where a road address is unlikely (a park, the sea side), tap 「Use this location」. Write exactly what the address field holds. Then fill Name `qa tester`, LINE ID `alloqa01`, a payment choice, tap 「Review order」 once and write the delivery address row text of the review panel exactly (expected after the fix: the row reads in your language, e.g. en 「Map pin near [Korean district]」, WITHOUT the Korean sentence and WITHOUT coordinates; before the fix both were shown: write which one you see). Also copy the 「Estimated delivery fee」 line. STOP there, never press the send button. (Pickup orders have no address row.)
R3b. (ja, zh-CN and zh-TW only, once) Git-tteul consent bar at the end of the page: open 깃뜰 홍대본점 (Seoul list), scroll to the very bottom, write PASS if both consent buttons are fully visible above the tab bar, with screenshot number.
R4. (vi persona; others only if budget is left) Back from Google Maps: open 하르당 수영 (Hardang Suyeong) from Home, scroll to the location box, tap the Google Maps button (it opens inside the app). Press Back ONCE and write the screen you are on (still the map, or the store page, or Home). If you are still on the map, press Back again and write the landing. Then repeat the whole thing once more from a fresh Home and write whether both runs gave the same sequence. Write the exact number of Back presses and the screen after each.
R5. (en persona; others only if budget is left) Arayeon card tap: on Home tap the Seoul chip, scroll until the 어라연 (Arayeon) card is fully visible and not behind a bar, wait 1 second, tap the CENTER of the card once. Write what opened (the store page or a Chat panel). Press Back if needed and repeat the tap once more from the same position. Write both results and the screenshot numbers.
R7. (zh-TW and en only; reproduction of an app-close seen once each on 12/14 19:40) Write the screen after EVERY single Back press or tap, and screenshot each. Do the whole sequence TWICE (second time from a fresh Home; if the app closed to the Android launcher, reopen the app from the launcher and write that it closed). Never type or send anything.
 - R7a (en): on Home tap the Daegu chip, open the Omsse intro page, tap 「Book」 once (opens the booking form), press Back ONCE (expected: Omsse intro page), tap the bottom 「Home」 tab (write whether anything changed), press Back once more (write the screen: still the intro page, Home, or the app closed).
 - R7b (zh-TW): on Home open the trip planner card 「All.Lo 為你推薦的一天」, press Back ONCE and write the screen (still the planner, or Home), press Back a second time and write the screen (Home, or the app closed). Do not answer any question in the planner.
R8. (zh-TW and en only; seen once on 12/14 19:40 in zh-TW) Pressing Enter in the delivery address search changed the time field to 20:40. Open Kyochon Sinjurye, add one item, scroll to the order form, choose 「Delivery to your location」. Copy the Time field value exactly (and the emulator clock in the status bar; it is UTC, 12-hour, no AM/PM). Tap the address search field, type `zzz 999 nowhere`, press the keyboard Enter ONCE. Copy the Time field value again and write whether it changed (screenshots before and after). Repeat once with a different Time value chosen first by tapping the field (write what you chose). Do NOT tap Review order.
R6. (anyone with budget left) Arayeon Naver Map: from Home Seoul chip open 어라연 전각 아카데미&체험관, tap 「Naver Map」 once, write whether a place card shows (or copy an error text exactly), press Back once and write where you landed. Skip this if the Naver page asks for a login or an app install (NOT CHECKED).

