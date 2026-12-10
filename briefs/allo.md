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

## Two states of the consent banner (HQ 12/4) - use these words in every report

- **EXPANDED state**: the explanation sentence (for example 「Google Analytics を使って…」, "We use Google Analytics...") is visible and two LARGE buttons sit one above the other (or below the sentence).
- **FOLDED state**: ONE line of title (for example 「訪問統計の選択」) with two SMALL buttons beside it. It still has two buttons, but it is the folded bar, not the expanded one.
- Do NOT call both of them "the two-button banner". Name the state every time: "expanded" if you can read the explanation sentence, "folded" if it is the one-line bar.
- Rule: expanded is allowed only on the first page of a first visit. On any page you open afterwards the banner must be folded. If the explanation sentence is visible on a page you opened later, that is a defect: report it as a bug, say on which page and screen number, and attach the screenshot number.

## Test-visit marker (HQ 12/6)

- The test app opens the live site with `?internal=1&src=tst` at the end of its first address, so test visits are not counted as visitors. Do not try to remove it. Any address you open yourself (only if a link inside the app leads there) must keep `?internal=1&src=tst` at the end, or `&internal=1&src=tst` if the address already has a `?`. If you see a visitor-count or analytics notice that changes because of this marker, report it.

## Never submit anything

- Do not press these final buttons: ko `주문하기`, `등록`, `신청하기`; zh-TW `送出訂單`, `送出`, `申請`; zh-CN `提交订单`, `提交`, `申请`; en `Place order`, `Post review`, `Apply`; ja `注文する`, `送信`, `申込`; vi `Gửi đơn hàng`, `Đăng`, `Đăng ký`.
- The list is not exhaustive. If a button means send, submit, confirm, pay, log in, or sign up in any language, do not press it. If unsure, do not press it.
- Enter test-only text if a form needs input: name `Test`, memo `ZZ-SIM`. Never enter a real phone number, e-mail address, card, or street address.
- If a Google, Kakao, or LINE login screen opens, close it and go back.
- The shell blocks write requests. If an error such as `Blocked by Allo Shell test guard` appears, that is expected and means a final action was pressed. Do not press it again; report the screen and the button name.

## Stores to cover (start on the store list, then open each store's page)

The first screen is the list of stores open for orders. Visit these four store pages (match by name; names may appear in Korean or in your language): `깃뜰 홍대본점` (Git-tteul Hongdae), `옴쎄` (Omsse), `교촌치킨 신주례점` (Kyochon Sinjurye), `하르당 수영` (Hardang Suyeong). On each store page actually tap, in this order, and report what happens and what you see: **menu viewing** (open the menu, scroll, open an item), **language change** (to another language and back), **map** (`지도에서 보기` / View on map; Google Maps opens inside the app), **share** (any share/copy-link button), **photo save** (long-press a store or menu photo, or any save-photo button). Share and photo save may not work inside this test shell: report exactly what you tried and what the screen did. Spread your actions so that all four stores are visited at least once within your action budget; reach the order form on one or two of them only.

## Mission

As a traveller visiting Busan, find a suitable shop, open its shop page, inspect its menu, and add an item to the cart. Continue through the order flow only until the screen immediately before the final send button, then stop there.

Also complete these checks:

1. On the first screen, decide whether it is clear what the service is for.
2. Find shops using search and/or the list.
3. On a shop page, view the menu and add an item.
4. Reach the order form, but stop immediately before its final send button.
5. Change the screen language to another language, then change it back. Check for mixed or truncated text and whether the current state remains after each switch.
6. Use the shop's `지도에서 보기` (View on map) action to open Google Maps in the WebView. Judge the result by the place card (shop name and address), not by where the map camera points: this emulator has no location, so the Google Maps web camera may sit on a default region (for example the USA) even when the card shows the right shop. If the card is hidden under the sheet, drag it up before reporting a wrong place.

## What the report must include

In addition to every item required by `AGENT_BRIEF.md`, report mixed languages, clipped text, shifted layouts, awkward translations, text left in another language after switching, whether View on map worked, and every dead end. Include the final button name and screenshot when you stop before it.

For every defect, also write which screen it was on (Home list, search results, a store page, order review, Community), the screenshot number, and the time the screenshot was taken (the file time or the device clock). If you cannot tell, write "unknown". Developers could not reproduce two earlier reports because only screenshot numbers were given (12/6).

## Priority checks (11/26, keep even if over budget)
- On the 옴쎄 (Omsse, Daegu) page, scroll to the location section and use its Google Maps action once; just confirm the map opens. 🔴 The place card showing the host building name `한국업사이클센터` (Korea Upcycle Center) is EXPECTED — Omsse is a tenant inside that centre. Do NOT report it as a defect.
- On the 하르당 수영역점 page, scroll to the menu and report whether it loads or stays on a loading state.

## Fix verification (11/29, build #748 — report each as FIXED / NOT FIXED / NOT CHECKED, one line each, in a section named "Fix verification")
Check only the items that fit your persona language and budget; say NOT CHECKED for the rest.
1. Home: below "order now" there is a separate "closed / not yet open" block, and the "order now" block lists only shops that are open now.
2. Order-type store page (Kyochon Sinjurye, Yongho 2): tapping a menu photo or menu name opens the photo large. A menu with no photo does nothing (expected).
3. (ja and en personas) On Seondeok, Seeyard or Git-tteul: the "how to get there" text folds after 4 lines and expands with "もっと見る" / "More".
4. Language list: order and labels are the same on the home and store screens (한국어, 繁體中文, 简体中文, English, Tiếng Việt, 日本語), and "言語 / Language" does not appear twice.
5. (ja persona) Store list: the intro line under each store has no English; a store without a translation has no intro line.
6. (ja persona) Minhwari page (`/ops/guide/minhwari-cheongsapo/o?lang=ja`): tab title and share title contain no English.
7. (ja and en personas) Community news list: no untranslated articles in the list. A Korean word left in one Japanese home-news headline is a known sheet-translation issue being handled separately: do not report it.
8. The route recommendation page (`/ops/route`) is switched off, so a 404 there is expected.

## Expected by design — do NOT report as defects (HQ 11/28)
- The app showing a dark theme on a light-theme device.
- Two Kyochon stores (Sinjurye, Yongho 2) both showing the same number of menu items, when the shop names and addresses differ.
- The Dayripple diary promo card in the home footer.
- The Omsse place card naming `한국업사이클센터`.
- On the first page of a FIRST visit (before scrolling about 80 px or about 6 seconds), the analytics consent banner is in its EXPANDED state and may cover the lower part of a card (for example the menu card). That is expected. It is NOT expected on any page opened afterwards (see "Two states of the consent banner").

## If adding to the cart leaves the store page (11/29)
If tapping an add-to-cart button opens any other screen (role choice, login, another page), write ONE line in the report: store name, the exact text on the button you tapped, the screen number before and after, and the address or page title shown after the tap if it is visible. Then press Back once and try the same button a second time, and say whether the result was the same.

## Fix verification (11/30, build #751) — add these two to the "Fix verification" section, FIXED / NOT FIXED / NOT CHECKED, one line each
9. (vi persona; others say NOT CHECKED) Store page, Share button: write the exact share title and description text shown in the share panel or in the system share sheet preview. Expected: Vietnamese (the shop name may stay Korean in brackets), no English, no leftover Korean sentence. If the system sheet shows no preview text, say so.
10. (all personas) Open any store page from the home list and take a screenshot as early as possible while it is still loading. Write the exact page title / header text shown at that moment. Expected: it is in the screen language you selected, not English (for example not "Korean fried chicken restaurant" in a Vietnamese, Japanese or Chinese UI). If the page has already loaded by the first screenshot, say NOT CHECKED.
11. (vi persona) Extra for item 9: after reading the in-app share panel, tap the share target under the "send to friends" group (NOT the social-network targets such as Threads, which open a login page) that opens the Android system share sheet (not "Copy link") and write the preview title and description text shown at the top of that sheet. If no preview text appears, say so, then press Back.

## Fix verification (11/30, builds #758 and #759) — add to the "Fix verification" section, FIXED / NOT FIXED / NOT CHECKED, one line each
12. (all personas) Home region chips: the chips sit in ONE horizontally scrolling row, and the row stays one row after selecting a region and after returning Home (no wrapping to two rows). Write what you saw at first load and after a region is selected.
13. (all personas) Store page top bar: the city field is shortened with an ellipsis instead of pushing the logo off or clipping the language button. Check on the Omsse (Daegu) page in particular and say whether the logo and the language button are both fully visible.
14. (all personas) Home: the order-now cards and the search bar use the full screen width (no empty strip on the right).
15. (all personas) The floating consult button is a little smaller than before and its label stays on ONE line; say whether it still covers the search field or card text.
16. (vi persona) Bottom tab label is the same on the home and store pages (it was "Đăng nhập" on home and "Tài khoản" on store pages), and the discount chip wording on the store page reads naturally in Vietnamese (for example "1 con gà+ 5%" with a space and no English).
17. (all personas) Hardang Suyeong (하르당 수영역점) menu: if the first load shows an error, a retry or a fallback shows the menu without an unhandled error screen; otherwise say it loaded normally.

## Fix verification (12/1, build #763) — add to the "Fix verification" section, FIXED / NOT FIXED / NOT CHECKED, one line each
18. (en persona only; others say NOT CHECKED) Owner lounge studio strip: the shell cannot open this address from adb (12/1: "unable to resolve Intent"), so do NOT try adb. Only if you can reach https://allthatlocal.kr/ops/lounge?lang=ko by tapping a link inside the app, read the colour of the strip just above the 입점 신청서 쓰기 button (should be DARK) without pressing that button or any 로그인 button. Otherwise write NOT CHECKED and move on.
19. (all personas) Home "benefits" card (the card about offers/discounts): the floating consult button no longer covers the card text. Scroll so the card is fully visible and say whether any word is hidden behind the button.
20. (all personas) Open a store page and take a screenshot right after tapping, while the menu is still loading: a "준비 중" style placeholder (in the screen language, e.g. "Preparing" wording) should be shown in the menu area instead of a blank space. Write the exact text, or NOT CHECKED if the menu had already loaded.
21. (zh-CN persona; others NOT CHECKED) The map button text on the store page reads exactly 「在 Google 地图查看」. Write what the button says.
22. (all personas, share panel) Share description text ends without a trailing " · " (a dot with spaces). If any preview or panel text is visible, say whether it ends with " · "; otherwise NOT CHECKED.

## Fix verification (12/2, builds #767 and #768) — add to the "Fix verification" section, FIXED / NOT FIXED / NOT CHECKED, one line each
23. (all personas) Closed shops on Home (the block of closed / not-yet-open shops): the status chip and the line must not repeat the same word twice (for example "已打烊 已打烊"). Write what a closed shop card shows, or NOT CHECKED if you did not see one.
24. (all personas) Taxi-driver screen (the button on a store page that shows the address to a taxi driver, for example "Cho tài xế taxi xem" / "タクシー運転手に見せる"): the guest-facing notice at the very top of that screen must be in the phone's language (the persona's selected language), not Korean. Write the exact top line. Press only the button that opens the screen, then close it.
25. (all personas) Home "benefits" card (the offers card): its width equals the search field's width (same left and right edges), and no word is hidden behind the floating consult button. Say both.
26. (ja persona only; others NOT CHECKED) Japanese partner sign-up screen (パートナー申請): it must not overflow to the right (no horizontal scrolling, no text cut at the right edge). Only if you can reach it by tapping a link inside the app; do NOT fill in or submit anything.

## Fix verification (12/2, builds #769 and #770) — add to the "Fix verification" section, FIXED / NOT FIXED / NOT CHECKED, one line each
27. (zh-TW persona; others NOT CHECKED) Kyochon store page → Share button → the share panel opens → press Back ONCE. Expected: only the panel closes and the store page stays. FAIL if you land on Home. Say where you landed and whether the cart still holds its item.
28. (all personas) Home: shops whose chip says closed / not yet open / holiday (e.g. "公休", "營業前", "已結束" in the screen language) must appear ONLY in the closed-shops area, never mixed into the open "order now" or "visit now" lists. Look at the Home list with NO region selected. Write what you saw.
29. (ja persona; others NOT CHECKED) Order form of a store, with all fields empty: if a validation message is already visible, switch the language from 日本語 to English and say whether the message text changes to English (it must not stay Japanese). Do NOT press the final send/order button to provoke the message; if no message is visible without pressing it, write NOT CHECKED. Nothing may be sent.
30. (zh-TW persona; others NOT CHECKED) Open a store page and screenshot while the menu is loading: the "準備中" style text must be INSIDE the menu area, not in the shop info card. If the menu had already loaded, NOT CHECKED.
31. (all personas; only if you can reach it from inside the app) The 오늘한국 community posts about 청사포 (Cheongsapo): the photos of the 4 posts are visible (no blank thumbnails). Otherwise NOT CHECKED.
32. (all personas) Analytics consent banner on the first screen at first launch: it first shows two buttons; after scrolling or after about 6 seconds it folds into a one-line bar (about 56 px high) that sits above the bottom tab bar, with no clipped button; one tap on its button closes it (for vi: the first tap on 「Tắt thống kê」 already closes it). Write what you saw at each stage and whether the first tap closed it.

## Fix verification (12/2, build #773 and the 23:00 batch) — add to the "Fix verification" section, FIXED / NOT FIXED / NOT CHECKED, one line each
33. (all personas) Analytics consent banner: the "pill" step is OFF by default now. After scrolling Home or waiting about 6 s the banner must stop at a COMPACT one-line bar about 56 px high (above the bottom tab bar) and must NOT cover menu items, prices, cards or the add/stepper buttons. Check on Home AND on a store page. Say how tall the bar is (roughly) and whether it covers anything. One tap on its button should still close it.
34. (zh-CN and zh-TW personas; others NOT CHECKED) In the Chinese UI there is a space before and after Hangul text inside Chinese sentences: on the Home shop-card names, the store page name (/place), the shop intro and the "getting there" text. Write one example you saw with the exact characters, or NOT CHECKED. (Older bug: "在라발스호텔…" with no space.)
35. (zh-TW persona; others NOT CHECKED; this may only be live after the 23:00 deploy) On a store page, the weekly closed day is shown as one line with the word 「公休」. Write the exact line, or NOT CHECKED.
36. (zh-TW persona; others NOT CHECKED; same note) A visit-type shop (for example Omsse or Git-tteul): the title shown WHILE the page is loading reads 「項目與費用」. If the page had already loaded at your first screenshot, NOT CHECKED.

## Fix verification (12/3, builds #775, #776, #777) — add to the "Fix verification" section, FIXED / NOT FIXED / NOT CHECKED, one line each (items 35 and 36 above also stay in force)
37. (all personas) Analytics consent banner on new pages (#775, HQ rule 12/4): the banner may show in its EXPANDED state only on the very first page of a first visit; every page you open AFTER that (another shop, Home again, Community) must show it FOLDED (or hidden while scrolling). Also scroll Home or a store page down and up: it slides out while you scroll and shows only at the very bottom. Judge it with the two states defined in "Two states of the consent banner" above: if the explanation sentence is visible on a NEW page, say NOT FIXED and attach the screenshot number; a one-line bar with two small buttons is FIXED. Write what you saw on each new page you opened.
38. (all personas) Docked consent banner and the floating consult button (#776): when the banner is visible, do the banner and the consult button overlap each other? Say yes or no and on which screen. Also check that the banner buttons are visible above the bottom tab bar (not hidden under it).
39. (all personas; only if reachable from inside the app) Open a shop guide link of the form /ops/guide/<shop> with NO "/o" at the end: it must open that shop's store page. The shell cannot open addresses from adb or an address bar, so write NOT CHECKED unless a link inside the app leads there.

## Fix verification (12/3, banner tap check) — add to the "Fix verification" section, one line each
40. (ja and zh-TW personas; others NOT CHECKED) Analytics consent banner buttons: when the banner is visible, TAP its close button once (統計をオフ / 關閉統計, the "turn off statistics" button, not the agree button). Write whether the banner closed on that first tap, and on which screen (Home or a store page). Also say whether the button was visible above the bottom tab bar before you tapped.

## Fix verification (12/4, build #808) — add to the "Fix verification" section, FIXED / NOT FIXED / NOT CHECKED, one line each
41. (all personas) Kyochon Sinjurye → Share → the in-app share panel → tap Copy link → WAIT about 2 seconds (the "link copied" toast may still be showing) → press Back ONCE. Expected: only the panel closes (or nothing changes) and you stay on the store page. FAIL if you land on Home. Say where you landed, how long you waited, and whether the cart still held its item. Then repeat once with a wait of about 7 seconds (toast gone).
42. (all personas) Add an item to the cart once, then a second time (tap the item's add button / stepper plus). After EACH add, take a screenshot and say whether the analytics consent bar covers the "+" button, the price or the stepper of any menu item, and whether the bar is expanded (two buttons) or compact (one line).

## Debug box capture (12/4, build #824) - only if a green number box is visible at the very top of the page
The run may have been built with the diagnostic address `...?atl_debug=consent`. Then a small GREEN box with numbers appears at the top of the page and refreshes every 0.5 seconds. You cannot add this to the address yourself. If you see the green box, do these three things and write each into the report with screenshot numbers (the box has no personal data):
43. Vietnamese persona (others NOT CHECKED): scroll to the very bottom of Home until the consent bar's buttons are hidden behind the bottom tab bar (or are fully visible). Take a screenshot IN THAT EXACT MOMENT with the green box in view. If the box scrolls out of view, scroll up a little, but also keep one screenshot where the bar is at the bottom.
44. zh-CN persona (others NOT CHECKED): on Kyochon Sinjurye, add one item. In the moment after the cart bar appears and covers the quantity stepper (- 1 +), take a screenshot with the green box in view.
45. All personas: at the top of Home, in the moment the consent bar covers the floating consult button, take a screenshot with the green box in view.
- If a Back press closes the app or leaves to the launcher, write: on which screen, which Back press it was (1st, 2nd, ...), and whether the share panel was open at that time.
- If there is no green box, write "no debug box" once and carry on; do not report that as a defect.

## Fix verification (12/5, taxi Back, benefit rows, en benefit sentence, vi accent search) — add to the "Fix verification" section, FIXED / NOT FIXED / NOT CHECKED, one line each. These four were NOT reached on earlier rounds, so make time for them even if over budget.
46. (all personas) Taxi-driver screen Back (#827): on Kyochon Sinjurye tap the taxi-driver button (the one that shows the address to a taxi driver), then press Back ONCE. Expected: you return to the store page you came from. FAIL if you land on Home or leave the app. Say where you landed, and whether the cart still held its item. Do not press anything else on that screen.
47. (all personas) Home "benefits" card rows (#831): scroll Home until the benefits card (the offers / discounts card) is fully visible and tap ONE of its rows (for example a shop row such as the bakery row in ja). Expected: the tap opens that shop's store page. Say which row you tapped (exact text), what opened, and whether the first tap worked. Do not press any final button on the page that opens.
48. (en persona; others NOT CHECKED) Benefits wording (#845): on the Kyochon Sinjurye store page, read the coupon / discount line (for example "Order 1+ chickens for 5% off right away") AND the Benefits block, and on the Home benefits card read the same. The test is NOT whether two sentences are letter-for-letter equal: it is whether the same discount is stated twice in different words (for example a coupon line "Order 1+ chickens for 5% off right away" AND a Benefits line "5% off when you order through All.Lo"). If the same 5% discount is said twice in different sentences, write FAIL and quote both sentences exactly. If the discount is stated once, write FIXED. If you reach the order form, also write exactly what its Benefits shows (it may show only "Lo"), and do not press its final button.
49. (vi persona; others NOT CHECKED) Accent-insensitive search (the Latin-accent fix: accents stripped and đ→d, for example "Tiem" must find "Tiệm"): in the Home search field type a word WITHOUT accents that appears WITH accents in a shop name or dish name on the Home list (for example "Tiem" for a name containing "Tiệm"; read the real shop names on the list first and pick one that contains an accented Vietnamese word), then type the accented form if you can enter it. Expected: both forms find the same shop. Do NOT use "ga" for Kyochon: there is no guarantee it matches. Write the exact words you typed, how you entered them (adb cannot type accented letters, so say if you used the clipboard or another way), and what the list showed. If the list has no shop with an accented Vietnamese word, or you cannot enter accented letters at all, write NOT CHECKED and say why.

## Fix verification (12/6 19:40, #866 and #867, HQ request) — add to the "Fix verification" section, FIXED / NOT FIXED / NOT CHECKED, one line each. Make time for these two even if over budget.
50. (all personas) Homepage and Instagram icons in the store's Location box (#867): open the store page of 아포아토 (Apoato) and scroll to the Location box (the box with the address and the map button). Expected: a homepage TEXT link (「Website」/「公式サイト」/「官方网站」/「官方網站」/「Trang web」 — a text link by design, not an icon) AND an Instagram icon are visible there. Then do the same on Omsse (옴쎄): expected an Instagram icon only, NO homepage link. For each store write: which icons you see, a screenshot number, and whether each icon is drawn properly (not a broken image or an empty box). Then tap ONE icon per store (the homepage icon on 아포아토, the Instagram icon on both stores) ONCE: expected the link opens in a NEW window or a new browser page, not inside the store page itself. Say what opened (address if you can see it, or the page name), whether Back brings you back to the store page, and whether the cart still held its item. Do NOT log in, follow, or press anything on the Instagram or homepage page. If a store has no Location box or the shop cannot be found, write NOT CHECKED and say why.
51. (all personas) Back from the order review (#866 follow-up): on Kyochon Sinjurye add one item, press the cart-bar button (it now reads like "Review order" / 「注文内容を見る」 / 「查看订单」 / 「Xem đơn hàng」) to open the order review, then press Back ONCE (system Back, not an app button). Expected: you return to the Kyochon store page. FAIL if you land on Home or leave the app (this was a reported defect on 12/6 19:40). Write where you landed, the screenshot number, and whether the cart still held the item. Also do this once more after switching the language on the order review screen: write where you landed. Do not press the final send button.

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
- Still report, as its own line: Korean text INSIDE a meaning bracket, for example 「피엔스튜디오 부산서면점（부산 서면的摄影工作室）」 or "Photo studio in 부산 서면" (a fix is coming in the 12/9 19:00 and 23:00 batches). Quote it exactly with the screenshot number.

## Trip survey flow (12/8, store-ops #883, HQ request) — from the first run after the Home entry was switched on (12/8 19:00). Add to the "Fix verification" section, FIXED / NOT FIXED / NOT CHECKED, one line each. Make time for these even if over budget.

Route (do it once, in your persona language): Home → the trip entry card (a card with the All·Lo characters in a tilted white photo frame and a button like 「일정 짜 보기」 / "Plan my trip" / 「旅程を作る」; there may also be a smaller survey link under it) → the 5-question survey at `/ops/trip` → the result card (your travel type) → the day-by-day plan (try ONE condition change, for example region or pace, and open ONE place from the plan) → the direct plan page `/ops/trip/plan` if a link inside the app leads there.
- Open these pages only by tapping inside the app. The test-visit marker must stay on: if you can see the address, it must end with `internal=1&src=tst` (see "Test-visit marker"); if it does not, report the screen and the address.
- On the result card you may tap Share, Copy link and Save image once each to see what happens. Do NOT send anything to a friend or post it on any network, and do NOT press any order, reservation or booking send button reached from the plan (the "Never submit anything" rules apply).

52. (all personas) Entry: is the trip entry card visible on Home without searching? Write where it sits (above / below which block), its exact button text, and the screenshot number. If you cannot find it after scrolling Home once to the bottom, write NOT CHECKED (entry not visible) and skip 53–56.
53. (all personas) Survey: do all 5 questions follow one after another until the result card, with no dead end, blank screen, or a question left in another language? Write the exact title of the result card and the screenshot number. Say whether Back from the result returns to the survey or to Home.
54. (all personas) Place-name meanings: on the plan, places show a Korean name with a short meaning in your language. Check them for wrong meanings (for example 「초함」 explained as "wedding gift box" when the place is not that), untranslated Korean sentences, or a meaning in another language. Quote each wrong one exactly with its Korean name and the screenshot number; if all read correctly, write FIXED and how many places you read.
55. (all personas) Region buttons: on the survey or the plan's condition row, the region buttons do not wrap mid-name or overflow off the screen edge (a single horizontally scrolling row is fine). Write what you saw and the screenshot number.
56. (all personas) Plan buttons vs tab bar: scroll the plan to the very bottom. No button (condition change, Share, Copy link, Save image, open place, the map link 「가기 전 지도에서 영업 확인」) may be hidden or cut by the bottom tab bar or the consent bar. Write which button, if any, is covered, and the screenshot number.

## Fix verification (12/9, store-ops #890 reads and #888 share address, HQ request) — add to the "Fix verification" section, FIXED / NOT FIXED / NOT CHECKED, one line each. Make time for these two even if over budget.
57. (all personas) Place guides (#890): from the Home news block (the 「장소 가이드」 / place-guide row) or the Community tab, open the place-guide list, then open ONE guide. Check: (a) the main photo at the top is visible (not blank or broken); (b) under that photo there is a source line naming the licence and the agency (for example 공공누리 and an organisation name); (c) at the end of the guide, the button like 「이 동네로 일정 짜기」 / "Plan a trip around here" opens the trip plan screen set to THAT guide's region (write the region shown). Write the guide title, the screenshot numbers, and what you saw for (a), (b) and (c). Press nothing on the plan beyond opening it.
58. (all personas) Store share address (#888): on any store page, press 「공유」 / Share, then Copy link (or pick a share target only far enough to SEE the address, then cancel). Expected: the address is allthatlocal.com/ops/guide/<store>/o (with or without https:// and query). FAIL if it is retools.kr. Write the exact address you saw and the screenshot number. Do NOT actually send or post anything.

## Fix verification (12/10, store-ops #897 partner form and #898 Hardang, HQ request) — add to the "Fix verification" section, FIXED / NOT FIXED / NOT CHECKED, one line each. Make time for these two even if over budget.
59. (ja persona; others NOT CHECKED) Partner sign-up form in Japanese (#897): from Home, open the AllThatLink tab or the trip card's 「パートナーに申し込む」 to reach the partner sign-up form. Scroll to the consent checkboxes at the bottom. Expected: BOTH checkbox labels and the bullet list under them (what is collected, where it is stored, purpose, how long it is kept) are in Japanese; FAIL if any of them is in English (for example "I have read the personal information notice…"). Quote any English line exactly with the screenshot number. Do NOT tick the boxes and do NOT press the apply button.
60. (all personas) Hardang cards on the Busan list (#898): on Home pick the 부산 / Busan region chip, then scroll the whole list down to the closed-shops heading. Expected: the cards 하르당 수영역점 and 하르당 동래역점 are drawn and open their store page; the store page shows NO discount line (no coupon or % off), only the open/closed status. Write whether each card was visible, its screenshot number, and what the store page showed. If a card is missing on the Busan list: wait 3 seconds, scroll up and down once, and look again (the card photo may load late on the emulator). If it is still missing, save a screenshot of that part of the list, write the scroll position (how many swipes from the top, or the cards just above and below the gap), and say whether it shows on the 「all areas」 list.

## Fix verification (12/10 evening, store-ops #904, HQ request) — add to the "Fix verification" section, FIXED / NOT FIXED / NOT CHECKED, one line each. Make time for these even if over budget.
61. (zh-CN persona; others repeat if time allows) Language kept after the map: on the Kyochon store page switch the language to English, tap 「View map」, choose 「Stay on web」, then press system Back ONCE. Expected: the store page is still in English. Screenshot before the map and after Back. Do it twice.
62. (all personas) Hardang 수영역점 menu brackets: open the store page and read the first five menu rows. Expected: each row is 「meaning in your language（Korean original）」 with ONE bracket, for example 「あん入り米くるみ菓子（팥 쌀호두과자）・10個」. That is the house style for MENU rows (owner rule 11/18) and NOT a defect. Report only a SECOND bracket that repeats the Korean, or a row with Korean and no meaning at all. Quote two rows exactly.
63. (all personas) Store page while loading: open 민화리 (Minhwari) or 하르당 동래역점 and screenshot within 1 second of the tap. Expected: a visible "preparing" line in your language right under the photo, and no tall empty black band between the photo and the info card. Write the rough height of any blank band.
64. (vi persona; others if time allows) Consent bar width: scroll Home to the very bottom (footer) and the Community list to its end, with the folded bar showing. Expected: the bar is as wide as the content column on both. Screenshot both.
65. (en persona) Trip plan pinned header: open a plan, scroll until 「Busan · Day trip / Change options」 sticks at the top, tap 「Change options」 there once. Expected: the change panel opens on the first tap. Also on the Omsse store page read the photo credit under the photos. Expected: the shop name has an English meaning, not 「provided by 옴쎄」 alone. Quote it.
66. (ja AND zh-TW personas FIRST, before anything else; others if time allows. ja runs WebView 113, zh-TW WebView 109; the fix comes in odr/consent-decline-tap-1211, from 12/11 11:00) Consent bar first tap: on the very first screen after launch, take a screenshot, then tap the "turn off analytics" button (ja 「統計をオフ」, zh-TW 「關閉統計」) once and screenshot again. Expected: the bar closes and NO store card under it opens. Do this twice (force-stop, pm clear, relaunch between). Then once more with the agree button (「同意する」 / 「好的」). Write for each tap: bar closed (yes/no), a card or page opened underneath (yes/no), screenshot numbers.
67. (all personas, once) Write the WebView version in the report header: run `adb shell dumpsys package com.google.android.webview | grep versionName` and copy the first line.
