# Handoff: Khutwa (خِطوة) — Patient app, Therapist app, Admin dashboard

## Overview
Khutwa is a home physiotherapy platform in Jordan (Amman first). A patient books a licensed physiotherapist who visits their home (or runs an online session). The therapist runs the session in the app and collects the fee **in cash**; Khutwa takes a commission from the therapist.

Three products share one visual identity:
1. **Patient app**: Flutter, iOS + Android.
2. **Therapist app**: the same Flutter app. The user chooses a role at sign-up, and each role gets its own interface. The role is fixed per account.
3. **Admin dashboard**: web, desktop-first (1280px and up), and usable on a tablet.

**Arabic (RTL) is the primary language, with full English (LTR).** Every screen must work in both directions.

## About the design files
The `.dc.html` files in `designs/` are **design references built in HTML**. They show the intended look, copy and behaviour. They are not production code. Rebuild them in the target stack:
- Mobile: **Flutter**, with Material 3 `ThemeData` built from the tokens below. Use `Directionality` and locale-based RTL, and `EdgeInsetsDirectional` / `AlignmentDirectional` everywhere.
- Admin: use the existing web stack if there is one. Otherwise React + Vite, with CSS logical properties (`margin-inline-start`, etc.) and `dir="rtl"` on `<html>`.

To view the designs, open any `.dc.html` file in a browser with `support.js` next to it. Each file is a pan-and-zoom canvas of phone or desktop frames. In most frames the buttons are `<a href="#id">` links, so you can click through the flows.

## Fidelity
**High fidelity.** Colours, type, spacing, radii, copy and states are final. Match them exactly. The only placeholders are:
- the striped rectangles, which stand in for photos and map tiles;
- the sample names and numbers.

---

## Design tokens
The same values are in `tokens.json` (machine-readable) and `khutwa_theme.dart` (Flutter starter).

### Colour: light / dark
| Token | Light | Dark | Use |
|---|---|---|---|
| bg | #F6F4EF | #121412 | App background (warm limestone) |
| surface | #FFFFFF | #1A1D1A | Cards, sheets, tab bar, inputs |
| surfaceSunken | #EFECE5 | #232723 | Skeletons, info blocks, neutral chips |
| line | #E4DFD5 | #2E332E | Dividers, card borders |
| lineStrong | #CFC8BB | #3D433D | Field and secondary-button borders |
| ink | #1C1B18 | #ECEAE4 | Primary text and icons |
| ink2 | #57534A | #B2AEA4 | Secondary text and labels |
| ink3 | #767166 | #8C887E | Placeholders, meta, inactive tabs |
| accent | #2F5B45 | #8CC0A2 | Primary action, active tab, success |
| accentStrong | #244736 | #A8D1B8 | Pressed state; text on accentSoft |
| accentSoft | #E3EBE5 | #1D3328 | Confirmed chip, tinted buttons, focus ring |
| onAccent | #FFFFFF | #0E1E16 | Text on an accent fill |
| clay | #B4613D | #E0906F | Secondary: logo dot, stars, unread dots/badges ONLY |
| info / infoSoft | #2A5A86 / #E2EAF3 | #8FB6DE / #1C2A38 | On the way, arrived, live location |
| warning / warningSoft | #7D5300 / #F5EBD3 | #E2B55E / #33290F | Pending, request countdown, fees owed |
| warningInk (text on warningSoft) | #5E3E00 | — | Alert text |
| error / errorSoft | #B0281F / #F8E2DF | #EF8C82 / #3A1E1B | Cancelled, failed, destructive actions |
| errorLine | #E9C4BF | — | Border of destructive outline buttons |
| scrim | rgba(28,27,24,.45) | same | Behind sheets and dialogs |

Colour rules:
- Neutrals carry about 90% of every screen.
- Use one filled accent button per screen.
- Never give cards or icons random colours. Icons are `ink` or `ink2`. Specialty tiles use `accent` icons.
- Status colour always comes with an icon or text, never colour alone.
- All text pairs meet WCAG AA.

### Typography
Use **Readex Pro** (Google Fonts, weights 300–700) for both Arabic and English. It replaces IBM Plex Sans Arabic + Inter. Use **JetBrains Mono** only for reference numbers (such as KH-20417) in admin tables.

**Numerals:** use Western digits (0–9) in both languages. Use tabular figures for money and times.

| Style | Size / weight | Arabic line-height | English line-height | Letter-spacing (EN) |
|---|---|---|---|---|
| display | 32 / 600 | 48 | 40 | -0.02em |
| titleL | 24 / 600 | 36 | 32 | -0.01em |
| title | 20 / 600 | 30 | 28 | -0.01em |
| headline | 17 / 600 | 26 | 24 | 0 |
| bodyL (patient default) | 17 / 400 | 28 | 26 | 0 |
| body (therapist/admin) | 15 / 400 | 24 | 22 | 0 |
| label (buttons) | 15–16 / 500–600 | 22 | 20 | 0 |
| caption | 13 / 400 | 20 | 18 | 0 |
| micro (tab labels, chart axes only) | 12 / 400–600 | 18 | 16 | 0 |

- The patient app uses larger text (17px body), because many patients are elderly.
- The therapist and admin UIs step down to 15px for density.
- Nothing is smaller than 12px. Tab labels use 12px; everything else uses 13px or more.

### Spacing (4-point base)
- Scale: 2, 4, 8, 12, 16, 20, 24, 32, 48.
- Screen side margin 20. Card padding 16 (14 in dense therapist cards).
- Gap between sections 20–32. Gap between list rows: a 1px divider plus 12–14px vertical padding.
- **Touch targets:** at least 44×44. Primary buttons are **52px** tall; secondary buttons 44–48px.

### Corner radius
| Token | Value | Use |
|---|---|---|
| rSm | 6 | Chips, tags, small segmented items |
| rMd | 10 | Buttons, fields, tiles (8 for admin controls) |
| rLg | 14 | Cards (12 in admin) |
| rSheet | 20 | Bottom sheets, top corners only |
| pill | 999 | Status chips, quick-reply chips, toggles, map price pins |
| phone | 44 | Device frame only; not part of the UI |

### Elevation (borders first)
| Level | Value | Use |
|---|---|---|
| e0 | 1px `line` border, no shadow | Cards and lists (the default) |
| e1 | `0 1px 2px rgba(28,27,24,.06), 0 4px 12px rgba(28,27,24,.08)` | Floating map cards, toasts, map buttons |
| e2 | `0 -8px 24px rgba(28,27,24,.10)` | Bottom sheets, always over the scrim |

No glows, no glassmorphism, no gradients. Map and photo placeholders only look striped in the mocks.

### Motion
- State changes: 160ms ease-out. Sheets and dialogs: 240ms ease-out, sliding up.
- No bounce, no parallax, no confetti.
- The live-location dot pulses: an 8px halo in `info` at 15% opacity.

### Icons
- **Tabler Icons**, outline only, 1.75px stroke on a 24px grid. Flutter: the `tabler_icons` package or exported SVGs.
- Sizes: 24 in tab bars and header actions, 20–22 inline, 15–18 inside chips.
- **Directional icons mirror in RTL:** chevrons, arrows, send, logout. A back button uses `chevron-right` in RTL and `chevron-left` in LTR.
- **The logo never mirrors.**

---

## Logo
The logo is called "the step".
- **Shape:** two blocks form one step up. The lower block is on the left and the taller one on the right. A clay dot sits above the lower block: it reads as a person about to climb, and as the dot of the letter خ.
- **Geometry, as a fraction of the mark's box:**

  | Part | left | top | width | height | Corners |
  |---|---|---|---|---|---|
  | Lower block | 10% | 56% | 38% | 34% | rounded on the outer side only |
  | Upper block | 48% | 24% | 42% | 66% | rounded on the outer side only |
  | Dot | 16% | 18% | 22% | 22% | circle |

- **Colours:**
  - On light: blocks `#2F5B45`, dot `#B4613D`.
  - On dark: blocks `#8CC0A2`, dot `#E0906F`.
  - App icon: tile `#2F5B45`, blocks `#F6F4EF`, dot `#E0906F`, corner radius 22.5% (iOS squircle).
- **Wordmark:** "خِطوة" or "Khutwa" in Readex Pro 600, placed next to the mark.
- **Please export it as a proper vector (SVG) before use.** The HTML builds the mark from positioned boxes.

---

## Core components
All specs are for light mode in RTL. Mirror them in LTR.

- **Primary button:**
  - Size: height 52, radius 10.
  - Colours: bg `accent`, text `onAccent`, 16/600. Pressed: `accentStrong`.
  - Disabled: bg `surfaceSunken`, text `ink3`.
  - Loading: a spinner icon plus a "…جارٍ" label, at 85% opacity.
- **Secondary button:** height 44–52, bg `surface`, 1px `lineStrong` border, text `ink` 15–16/500.
- **Tinted button** (chat, "book for them"): bg `accentSoft`, text `accentStrong`.
- **Destructive outline:** transparent, 1px `errorLine` border, text `error`.
- **Icon button:** 44×44, radius 10, 1px `line` border.
- **Text field:**
  - Size: height 48–56, radius 10, 1px `lineStrong`, bg `surface`, 16–18px text.
  - Label above: 14–15/500.
  - Focus: 1.5px `accent` border plus a 3px `accentSoft` ring.
  - Error: 1.5px `error` border, with a message below in 13–14px `error` and an `alert-circle` icon.
- **Phone field:**
  - Always LTR, even inside RTL.
  - The `+962` prefix sits in its own segment with a divider.
  - Digits are grouped as `79 555 0142`.
  - Validation: Jordanian mobile numbers, 9 digits starting with 7.
- **OTP:**
  - 6 equal boxes, height 52–60, radius 10, laid out LTR.
  - Error state: every box turns `error`.
  - Resend countdown: "إعادة الإرسال بعد 0:42".
- **Status chips:** height 26–28, pill, 13/500, icon plus text.

  | Status | Colours | Icon |
  |---|---|---|
  | Pending | warningSoft / warning | clock |
  | Confirmed | accentSoft / accentStrong | check |
  | On the way | infoSoft / info | car |
  | Arrived | infoSoft / info | map-pin |
  | In session | **filled** accent / onAccent | white dot |
  | Completed | surfaceSunken / ink | circle-check |
  | Cancelled | errorSoft / error | x |
  | Declined / Expired | transparent with lineStrong border / ink2 | — |
  | Unfilled (admin) | surface with errorLine border / error | alert-triangle |

- **Selection chip:**
  - Height 40, radius 8.
  - Selected: bg `ink`, text white.
  - Unselected: bg `surface`, 1px `lineStrong`.
- **Segmented control:** a container with a 1px `lineStrong` border, radius 10, padding 3. The selected segment is an `ink` fill with white text, radius 7.
- **Switch:** 51×31 on mobile (44×26 in admin). On: `accent`. Off: `lineStrong`. White knob. In RTL the "on" knob sits on the left.
- **Radio:** 22–24 circle. Selected: 7px `accent` ring. Unselected: 2px `lineStrong`.
- **Checkbox:** 26–28 square, radius 7. Checked: `accent` fill with a white check. Unchecked: 2px `lineStrong`.
- **Card:** bg `surface`, 1px `line`, radius 14, padding 16. A selected card has a 2px `accent` border.
- **Therapist row:**
  - Avatar 48–52, round. Shows initials on `surfaceSunken` (or `accentSoft` for your own therapist), 17/600. Use a photo once verified.
  - Name 16/600, followed by a `rosette-discount-check` icon in `accent` when verified.
  - Specialty 14 `ink2`.
  - Meta line 13: a clay star with the rating and count, then the distance.
  - "Next available" line: 13/500 `accentStrong`.
  - Price at the trailing end: 17/600, with a "د.أ" caption.
- **List / settings row:** height 52–56, a 22px icon in `ink2`, label 15–16, meta 14 `ink3`, trailing chevron. Group rows in a `surface` card with 1px `line` and inner dividers.
- **Bottom sheet:**
  - bg `surface`, top radius 20, padding 10/20/34.
  - A 36×4 grab handle in `lineStrong`.
  - Title 20/600 with a 44px close button.
  - Buttons: a 1:2 grid of secondary and primary.
  - Sits over the scrim.
- **Dialog:** centred, radius 16, padding 24/20/20. Title 20/600, body 16 `ink2`. A primary button that keeps the booking, plus a destructive text button.
- **Tab bar:**
  - Height 84, including the safe area. bg `surface`, 1px top `line`, 4 equal columns.
  - Icon 24 over a 12px label.
  - Active: `accent` icon with a bold label, and no pill background. Inactive: `ink3`.
  - A clay dot marks badges.
- **Top bar:** height 52, a 44px back button, title 17/600, optional meta at the trailing end (for example "الخطوة 1 من 2").
- **Sticky bottom action bar:** bg `surface`, 1px top `line`, padding 12/20/30. A summary (label 13 `ink2`, value 18/600) sits beside a flex-1 primary button.
- **Empty state:**
  - A centred 48–52 circle in `surfaceSunken` with a 24–26 `ink2` icon.
  - Title 17–18/600, then one helpful sentence in 14–15 `ink2`, then a next-action button.
  - No illustrations.
- **Loading:** skeleton blocks in `surfaceSunken` or #E8E4DC, radius 4 (circles for avatars). No spinners, except inside buttons.
- **Error block:** bg `errorSoft`, radius 12, padding 16. Icon `alert-triangle` in `error`. Title and body in #7E1C16, plus a white "حاول مرة أخرى" button with a refresh icon.
- **Offline banner:** height 44, bg `ink`, text #ECEAE4, icon `wifi-off`. Text: "لا يوجد اتصال — نعرض آخر بيانات محفوظة".
- **Toast:** height 52, radius 12, bg `surface`, border `line`, shadow e1. A 24px `accent` circle with a check, then the message, then an optional "تراجع" action in `accent` 14/500. Placed 40px above the bottom. Auto-dismiss after 4s.
- **Chat bubble:**
  - Max width 78%, padding 10/14, 15–16px text, line-height 1.55.
  - Mine: `accent` fill with white text. In RTL it sits at the visual left, with the tail corner at bottom-left and radius `14 14 4 14`.
  - Theirs: `surface`, 1px `line`, radius `14 14 14 4`.
  - Meta under each bubble: 12px `ink3` time, plus "تمت القراءة" / "Read".
  - Send failed: a dashed `errorLine` border, and under the bubble "لم يُرسل · إعادة المحاولة" in `error`.
- **Presence dot:** 12px on the avatar corner, 2px white ring. Online: `accent`. Offline: white with a 2px `ink3` ring. The header also says "متصل الآن" or "غير متصل · آخر ظهور…".
- **Quick replies:** pills, height 36, 1px `lineStrong`, 14px, in a horizontal scroll above the input.

---

## Screens
Frame IDs in brackets match the `id` attributes in the design files.

### Patient app: `Khutwa Patient App.dc.html` (part 1)
- **01 Welcome [s01]:**
  - Top row: logo and wordmark, with a language toggle ("English").
  - A 360px photo placeholder (therapist with an older patient at home).
  - Display text "العلاج الطبيعي، عند بابك" and one line of body.
  - Buttons: primary "ابدأ الآن" → 02, and a text button "المتابعة كضيف" → 04 (guest mode).
- **02a Phone [s02]:** title, the phone field, a hint, and "إرسال الرمز" pinned to the bottom, with the terms line.
- **02b Code [s02b]:** the 6 OTP boxes, shown here in the error state; "أُرسل إلى +962… · تعديل"; the resend countdown; the "تحقّق" button.
- **03 Role [s03]:**
  - Two radio cards: "أنا مريض" (heart-handshake icon) and "أنا معالج" (stethoscope icon).
  - A lock note: "هذا الاختيار ثابت لهذا الحساب ولا يمكن تغييره لاحقاً."
- **04 Home [s04]:**
  - A greeting in 14 `ink2` with the name in 24/600, and a bell button with an unread dot.
  - A search field (tapping it opens 05).
  - The upcoming-session card: header label, status chip, therapist, time, a "تتبّع الجلسة" button and a chat icon button.
  - A specialty grid of 3 columns × 2 rows: tiles 72px tall, a 24px accent icon, a 14px label.
  - "الأعلى تقييماً", a list of therapist rows.
  - Guest mode: the greeting shows "ضيف" and there is no upcoming card.
- **05 Search [s05]:**
  - A search field with a filter button; the filter button shows a count badge (ink circle).
  - Active-filter chips, removable with an x.
  - A results count and sort line.
  - The therapist list.
  - A floating "عرض الخريطة" pill (ink fill) 100px above the tab bar.
- **05b Filters sheet [s05b]:**
  - Specialty multi-select chips.
  - Therapist gender segmented control: الكل / ذكر / أنثى.
  - Sort list with a check: الأقرب / الأعلى تقييماً / السعر.
  - Buttons: "إعادة ضبط" and "تطبيق · N معالجاً".
- **05c Empty and loading [s05c]:** the empty state "لا يوجد معالجون يطابقون خياراتك" with "إعادة ضبط الفلاتر", and the skeleton rows.
- **06 Map [s06]:**
  - Full-bleed OpenStreetMap with floating controls: a list toggle and the search summary.
  - Price pins (pills showing the JOD price). The selected pin is `accent` filled.
  - The user's location dot, and a locate button.
  - A bottom card with the therapist row and "عرض الملف".
- **06b Map empty [s06b]:** a card with "لا يوجد معالجون متاحون في هذه المنطقة", and "جلسة عبر الإنترنت" / "توسيع البحث".
- **07 Therapist profile [s07]:**
  - Header: an 84px photo, name 22/600, the verified badge, specialty, and "مرخّص من وزارة الصحة · تم التحقق".
  - A 3-column stats row with dividers: rating, years, home sessions.
  - About, conditions (chips), and reviews (stars, name, date, text).
  - A sticky bar with the price and "احجز جلسة".
- **08 Choose appointment [s08]** (a long scroll):
  - Session type cards: home visit (shows the transport fee) and online.
  - Saved-address radios, plus "إضافة عنوان جديد" → 09.
  - A 14-day strip: 56×72 tiles; selected is an `ink` fill; unavailable days use `ink3` text.
  - A 4-column time grid: 44px slots. Booked slots have a `surfaceSunken` bg and strikethrough and are disabled. The selected slot is `accent`.
  - "الحجز لـ": the segmented control أنا / فرد من العائلة, then member chips, then "+ إضافة" → 18b.
  - Optional notes.
  - A sticky summary with "متابعة".
- **09 Add address sheet [s09]:**
  - The map behind, with a **fixed centre pin**: the map moves under it.
  - A hint pill: "حرّك الخريطة ليكون الدبوس على بنايتك".
  - "حدّد موقعي" (GPS).
  - The sheet: label chips (المنزل / العمل / آخر), then fields for area, street, building and floor (building and floor side by side), then "حفظ العنوان".
- **10 Review & confirm [s10]:**
  - A summary card: therapist, date/time, type, address, patient.
  - A price breakdown: session, transport, a late-cancellation line with an explanation caption, and a total in 18/600.
  - **Cash is shown as a fact, not a choice:** a `surfaceSunken` block with a cash icon, "الدفع نقداً عند الوصول" and one explanatory line.
  - The cancellation policy line with the computed cutoff time.
  - A sticky bar with the total and "تأكيد الحجز".
- **11 Request sent [s11]:**
  - A 64px `accentSoft` circle with a check. No confetti.
  - Title "تم إرسال طلب الحجز", plus a line saying the therapist has been notified.
  - Reference, date and total.
  - A note about auto-reassignment to another therapist.
  - Buttons: "تتبّع الجلسة" and "العودة للرئيسية".
- **12a Tracking, pending [s12a]:** the pending chip and a heading; a vertical timeline (done = accent check, current = warning clock, future = hollow); the therapist card; reschedule and cancel.
- **12b Tracking, on the way [s12]** (the most important screen):
  - The top 340px is a live map with the therapist dot (info colour, pulsing) and a home marker.
  - An ETA card: "الوصول المتوقع 3:58 م · 12 دقيقة · 4.2 كم".
  - A horizontal 5-step progress bar: تم الحجز → مؤكد → في الطريق → بدأت الجلسة → مكتملة.
  - The therapist card with call and chat.
  - Rows for the appointment and payment.
  - Attachments: file chips, plus an upload button. Images or PDF, max 5 MB.
  - Reschedule and cancel.
- **12c Cancel dialog [s12c]:** when inside the fee window, a `warningSoft` alert explains that a 2.00 JOD fee is added to the next booking. Buttons: "الإبقاء على الحجز" (primary) and "إلغاء مع الرسوم" (destructive text).
- **12d After session [s12d]:** a completed chip; a summary of duration, pain score and cash paid; the therapist's note; a link card "برنامجك المنزلي جاهز" → 16; "قيّم الجلسة" → 14b; and the receipt.

### Patient app: `Khutwa Patient App 2.dc.html` (part 2)
- **13 Chat [s13]:** the header with avatar, presence and call; a booking-context pill; the bubbles; a failed message; quick replies ("تمام، أراك قريباً", "سأتأخر 10 دقائق", "المصعد معطّل"); an attach button, the input and the send button.
- **13b Chat empty, offline peer, loading [s13b]:** "قل مرحباً" with an explanation that chat only exists between two people who share a booking.
- **19 / 19b Notifications [s19]:**
  - Unread rows: a `surface` bg, 600-weight titles and a clay dot. Read rows are transparent at 500 weight.
  - "تحديد الكل كمقروء".
  - An empty state.
- **14 Bookings, upcoming [s14]:**
  - Tabs with an underline (2px ink).
  - Each card: status chip, reference, therapist, date/time, type and patient, amount.
  - Two actions by status: pending → chat + cancel; confirmed or on the way → track + reschedule.
- **14a Past [s14p]:** completed → "قيّم الجلسة" (primary), "احجز مجدداً", "الإيصال". Cancelled with a fee → the chip shows the fee.
- **14b Rate sheet [s14b]:** 5 stars at 40px (clay filled, `lineStrong` empty), a text label, an optional comment, and "إرسال التقييم".
- **15 Reschedule sheet [s15]:** the current time is shown; a day strip and slot grid; the note "سنُبلغ رامي…"; a primary button carrying the new time.
- **14c Empty, error, offline [s14c]:** as described above.
- **16 Home plan [s16]:**
  - Source and date.
  - A 7-day adherence strip: done = accent with a check; today = an ink outline; missed = sunken with a dash.
  - The exercises: checkbox, name, dose in `accentStrong` 14/500, description.
  - A sticky "تسجيل تقدّم اليوم · 2 من 4".
- **16b [s16b]:** the "سُجّل تقدّم اليوم" confirmation in `accentSoft`, the toast, and the "لا يوجد برنامج بعد" empty state.
- **17 Me [s17]:**
  - Avatar, name, phone and an edit button.
  - Links: addresses, family, home plan, session history.
  - The language segmented control.
  - Help, and log out (in `error`).
- **18 Family [s18] and 18b Add sheet [s18b]:**
  - Members listed with name, relation and age, plus a tinted "احجز له" button.
  - The sheet: name, relation chips, age.
- **English LTR samples [en04, en12, en13, en14]:** Home, Tracking, Chat and Bookings, mirrored. Use these to check your RTL/LTR handling.

### Therapist app: `Khutwa Therapist App.dc.html`
Tabs: اليوم (sun) · الجدول (calendar) · الأرباح (wallet) · الملف (user).
- **20 Today [s20]:**
  - A date line and greeting.
  - The "أستقبل الطلبات" switch card, listing the areas and the end time.
  - A 3-cell figures row: visits, hours booked, collected today.
  - **New request card:** a 3px countdown bar at the top (warning colour, shrinking); patient, condition, area and distance; a countdown badge ("4:32"); time, type and fee; decline (1 part) and accept (2 parts).
  - Today's schedule rows: time, patient, area, status chip (تمت / التالية / في الطريق / جارية / مؤكدة).
- **20b Paused and empty [s20b]:** the switch is off, with the explanation "لن تصلك طلبات جديدة ولن يظهر ملفك في البحث. زياراتك المؤكدة لا تتأثر." The empty state has a "استقبال الطلبات" CTA.
- **21 Visit details [s21]:**
  - The patient card, which shows who booked it for a family member, with call and chat.
  - Detail rows: condition, note, type, fee (with its breakdown), payment "نقداً من المريض".
  - A mini map with the address and "توجيه" (opens Google Maps or Waze).
  - Attachments, plus upload report.
  - A sticky bar with reschedule and the stage button.
- **21b Stage button [s21b]:** "أنا في الطريق" (turns on location sharing) → "وصلت" → "ابدأ الجلسة". The frame shows the map, the Google Maps / Waze buttons and the location-sharing notice.
- **22 Session in progress [s22]:**
  - An "in session" chip and an elapsed-time counter (64px weight 300, tabular digits).
  - The protocol checklist.
  - **Pain score 0–10:** an 11-cell row, with the selected cell `accent`. Four bands underneath: لا ألم (0), خفيف (1–3), متوسط (4–6), شديد — إعادة تقييم (7–10).
  - A notes field.
  - "إنهاء الجلسة" (ink fill), with the caption about the home plan and fee.
- **23 Close visit [s23]:**
  - Summary figures.
  - **Home plan picker:** search the library, category chips, checkbox rows with a dose editor. **At least one exercise is required.**
  - **Fee collection:** the breakdown, then a checked confirmation card "استلمت نقداً — 30.00 د.أ", with the commission note (22% → 6.16).
  - "إرسال البرنامج وإغلاق الزيارة" → back to 20.
- **24 Schedule week [s24]:**
  - A week navigator; a 7-column time grid (8am–8pm, 28px per hour).
  - Blocks: home visit = accent fill; online = white with an accent border; blocked = hatched `lineStrong`.
  - A legend, and the selected day's list with "حجب وقت".
- **24b Block time sheet [s24b]:**
  - A whole-day switch, or From/To time fields.
  - A conflict warning when the range overlaps a confirmed visit.
  - A blocked day shows as a hatched row with "إزالة", plus the empty state.
- **25 Earnings [s25]:**
  - A month picker; sessions and cash collected.
  - A commission card: due (with a warning due-date badge) and paid, with the rates.
  - A weekly bar chart: neutral bars, the current week in accent, value labels, no gridline clutter.
  - Recent payments: patient, date and commission, amount, status (مستحقة / مدفوعة).
- **25b Nothing owed, dark mode [s25b]:** "لا مستحقات عليك الآن". Use this as the dark-mode reference.
- **26 Profile [s26]:**
  - Header: photo, name, verified badge, rating and home sessions.
  - The "قبول الطلبات تلقائياً" switch.
  - Links: availability, specialties, service area and base, licence, bank.
  - Help ("فريق خِطوة · 8 ص – 10 م"), language, log out, version.
- **26b Update base location [s26b]:** a confirmation dialog over the area map.
- **27 Notifications [s27]:** new request (with expiry), message, reschedule request, cancellation (with fee), commission reminder.
- **28 Chat, therapist side [s28]:** quick replies "أنا في الطريق", "وصلت، أنا تحت البناية", "جهّزوا مساحة على الأرض ومنشفة".
- **Dark mode:** see also the "Therapist Today" proof in `Khutwa Design System.dc.html`.

### Admin dashboard: `Khutwa Admin Dashboard.dc.html` (1440px frames)
**Shell:**
- A 248px sidebar on the inline-start side (the right in RTL): logo + "إدارة", then the nav (40px rows; active = `accentSoft` bg with `accentStrong` text), with count badges.
- At the bottom of the sidebar:
  - the platform status: healthy = `accentSoft` with a dot; offline = `errorSoft` "لا يوجد اتصال";
  - the AR/EN segmented switch;
  - the user's name and role.
- Main area padding 28/32. Page title 26/600.

**Pages:**
- **A Sign-in [pA]:** a 420px card; phone, then OTP; simple and serious.
- **B Overview [pB]:**
  - A 7 / 30 / 90-day segmented selector and "تصدير CSV".
  - A 4-cell KPI strip: bookings, completed sessions, session value, commission. Each shows the value in 28/600 and the change versus the previous period (up = `accentStrong` with an arrow).
  - The "Daily bookings" stacked bars: completed = accent, cancelled = #E0A79A.
  - District coverage bars: below 60% turns warning colour and is flagged, with a note that the district needs more therapists.
  - The "Needs action" list: unfilled requests, verifications, overdue commissions. Each row links to its page.
  - A top-performers table.
- **C Bookings [pC]:**
  - Tabs with counts: الكل / مباشر الآن / القادمة / المكتملة / مشاكل.
  - Search by reference, patient or therapist, plus area and type filters.
  - Table columns: reference (mono), patient + area, therapist, time + type · cash, amount, status chip, row menu. Unfilled rows get a faint #FDF7F6 tint.
  - Pagination.
  - An empty-filter state and skeleton rows.
- **D Verification [pD]:**
  - A 360px application list with status filter chips (جديد / مراجعة / ناقصة).
  - The detail pane:
    - header with photo, name and status;
    - an info grid: licence number, experience, specialty, service area, requested rate, phone;
    - document cards (preview placeholder, filename, size);
    - a checklist with a progress bar.
  - **"قبول وتفعيل" stays disabled until the checklist is complete.** "رفض" is a destructive outline.
- **E Finance [pE]:**
  - 3 KPIs: cash collected, commission owed (warning), commission received.
  - The current rates card (22% home, 15% online) with a link to settings.
  - Balance by therapist; overdue balances show in `error`.
  - The completed-sessions ledger: date, therapist, patient, fee, commission, late fee (value or "—"), status chip, and "تحديد كمستلم" for owed rows.
- **F Quality [pF]:**
  - 4 KPIs: average rating, on-time arrival (within 10 minutes), returning patients, cancellation rate.
  - The 5-bar rating distribution.
  - Follow-up items (3 stars or fewer) with "تصعيد" and "تمت المعالجة", plus an empty state.
- **G Settings [pG]:**
  - Pricing and commission inputs, with "تُطبّق على الحجوزات الجديدة فقط."
  - Service coverage: a switch per district. Turning a district off hides its therapists and blocks new bookings there immediately.
  - Policy switches: family bookings, require a home plan to close a visit, auto-reassign unanswered requests after 15 minutes.
  - The operations team list, with an add row: Arabic name, English name, phone 07XXXXXXXX.
  - A toast with undo.
- **Tablet (≤1100px):**
  - The sidebar collapses to a 72px icon rail.
  - KPI strips wrap to 2×2.
  - Two-pane pages stack.
  - Tables keep reference, status and amount, and move the other columns into an expandable row.

---

## Interactions & behaviour
- **Booking flow:** 04/05/06 → 07 → 08 (→ 09) → 10 → 11 → 12a pending → 12b on the way (live map) → session → 12d → 14b rate.
- **Therapist flow:** 20 accept → 21 → "On my way" (starts location sharing) → "Arrived" (stops sharing) → "Start session" → 22 → "End session" → 23 → send and close → 20.
- **Request expiry:**
  - A request has a response window (for example 5 minutes), shown as a countdown bar and badge.
  - When it expires, or the therapist declines, the platform may auto-reassign it (an admin policy) and notify the patient.
- **Booking statuses:** pending → confirmed → on_the_way → arrived → in_session → completed. The end states are cancelled, declined and expired.
- **Fees:**
  - total = session fee + transport (home visits only) + any carried-over late-cancellation fee.
  - Free cancellation until 3 hours before the appointment; after that the configured late fee is added to the patient's **next** booking.
- **Commission:** home visits 22%, online 15%, computed on the total collected. Tracked as owed or received per session. Only admins can mark it received.
- **Chat:** real-time, only between the two people who share a booking. Show real presence, delivery and read states, and failed sends with retry.
- **Attachments:** images or PDF, max 5 MB. If a file is over the limit, show an inline error: "الملف أكبر من 5 ميغابايت".
- **Map:** OpenStreetMap tiles (for example `flutter_map`), with live therapist location during on_the_way. For "Navigate", hand off to Google Maps or Waze with deep links.
- **Home plan:** the patient ticks exercises and logs once per day. The "Logged for today" state persists until midnight, local time (Asia/Amman).
- **Loading:** skeletons for lists, cards and tables; spinners only inside buttons.
- **Offline:** show the banner and cached data. Disable mutating actions, or queue chat messages.
- **Toasts:** use them for successful saves, logging, rating sent and district toggles. Include undo where the action is reversible.
- **Accessibility:**
  - WCAG AA contrast; 44px minimum targets.
  - Respect the system text scale up to 130% without clipping. Rows grow, and nothing has a fixed height if it contains text.
  - Screen-reader labels for icon buttons.

## State (suggested)
- **Auth:** phone, OTP state, resend timer, role (patient or therapist, immutable), locale (ar or en).
- **Patient:** profile, addresses[], family[], bookings[] (with status and priceBreakdown), activeBooking (live location stream, ETA), chat threads (keyed by bookingId), homePlan (exercises, dailyLogs), notifications (read flag).
- **Therapist:** acceptingRequests, autoAccept, incomingRequests (with expiresAt), todaySchedule, visit stage, session timer, protocol checks, painScore, notes, selected plan exercises, cash confirmation, blocks[], earnings, commission balance.
- **Admin:** period filter, KPIs, bookings query (tab, search, filters, page), verification applications with their checklist, the ledger, settings (rates, fees, districts, policies), team.

## Assets
- **Fonts:** Readex Pro and JetBrains Mono (Google Fonts).
- **Icons:** Tabler Icons v3 (MIT).
- **Logo:** geometric; recreate it from the geometry above as an SVG.
- **Photos and map tiles:** placeholders only. Supply real therapist photos (square, at least 256px) and a welcome photo.

## Files
- `designs/Khutwa Design System.dc.html`: tokens, type, spacing, logo, components and 4 proof screens.
- `designs/Khutwa Patient App.dc.html`: patient screens 01–12.
- `designs/Khutwa Patient App 2.dc.html`: patient screens 13–19, plus the English samples.
- `designs/Khutwa Therapist App.dc.html`: therapist screens 20–28.
- `designs/Khutwa Admin Dashboard.dc.html`: admin pages A–G.
- `designs/support.js`: runtime needed to open the design files in a browser.
- `tokens.json`: all tokens, machine-readable.
- `khutwa_theme.dart`: Flutter colour and text-theme starter.
