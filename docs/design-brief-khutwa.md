# Design brief — Khutwa (خِطوة)

## Who you are designing for

**Khutwa** is a home physiotherapy platform in Jordan (Amman first).
A patient books a licensed physiotherapist who comes to their home (or joins an online session). The therapist runs the session through the app and collects the fee in cash. Khutwa takes a commission from the therapist.

Three products, one visual identity:

1. **Patient app** (Flutter, iOS + Android).
2. **Therapist app**: the same app, with a separate interface after choosing the role.
3. **Admin dashboard** (web, desktop): for the owner and the operations team.

**Language:** Arabic first (RTL) with full English support (LTR). Every screen must work in both directions without breaking. The Arabic font needs clear, comfortable weights. The current one is IBM Plex Sans Arabic + Inter; you may suggest better.

---

## The design direction — read carefully

I want a **fresh identity from scratch**. Do not rely on the app's current colours (teal/turquoise) or its current design.

**What I don't want (the generic AI look):**
- purple/blue gradients, or backgrounds with colours blending into each other;
- glassmorphism, glowing shadows, neon;
- a different random colour for every card or icon;
- emoji in place of icons;
- a pastel "happy" illustration on every screen;
- huge, heavy rounded corners and an empty-hero layout;
- oversized cards that repeat the same pattern with no hierarchy.

**What I do want:**
- **Calm, trustworthy and medical without being cold.** It's a service that enters people's homes and deals with their pain, so it must feel professional and reassuring.
- **A restrained palette:** solid neutral tones plus one main accent colour at most, and one secondary if needed. Status colours (success/warning/error) only where there is a real meaning.
- **Hierarchy through typography and spacing** rather than colour: clear type sizes, generous white space, a consistent grid.
- **Real density where it's needed:** the therapist is working in the field and wants information at a glance, and the admin works on tables.
- **Quiet details:** thin dividers, consistent icons from a single family (outline, one stroke weight), small, purposeful motion.
- **A local, human feel:** it should feel like a Jordanian product, without clichés (no traditional patterns or ornaments).
- Accessibility: contrast of at least WCAG AA, touch targets of at least 44px, readable text for older users (many patients are elderly).

**Please deliver first a small design system:**
- colours with their tokens, light mode and dark mode;
- the type scale in Arabic and English;
- spacing and corner radii;
- core components: buttons, fields, cards, lists, status chips, bottom sheets, tab bar, empty states, loading states, error messages, toast messages.

Then apply it to the screens.

---

## Important product facts (they affect the design)

- **Payment is cash only for now.** No card or electronic payment screens. Show amounts in JOD.
- The fee = the session fee + a transport fee (home visits only) + sometimes a late-cancellation fee carried over from an earlier booking.
- **Booking statuses:**
  - Pending (waiting for the therapist to accept)
  - Confirmed
  - On the way
  - Arrived
  - In session
  - Completed
  - Cancelled / Declined / Expired
- If a therapist doesn't respond, the request may move automatically to another therapist.
- There is live tracking of the therapist's location on a real map (OpenStreetMap) while they are on the way.
- **Instant chat** between patient and therapist, with a real "online" indicator. It is only available between two people who share a booking.
- The patient can book for a family member.
- **Attachments:** images or PDF reports (such as an X-ray), up to 5 MB.
- **After the session:** the therapist sends a "home plan" of exercises, and the patient ticks off their daily progress.

---

## Part one: the patient app

**Bottom navigation (4 tabs):** Home, Search, Bookings, Me.

### 1. Welcome
- A short idea: "Physiotherapy, at your door". One line of explanation.
- Two buttons: "Get started" and "Continue as guest".

### 2. Sign-in (phone + code)
- **Step 1:** mobile number with the +962 prefix, and a "Send code" button.
- **Step 2:** 6-digit code, "Sent to …", a resend countdown, and an incorrect-code error.

### 3. Choose your role
- Two clear choices:
  - "I'm a patient": book visits and track your sessions.
  - "I'm a therapist": manage your schedule, visits and earnings.
- A note that the choice is fixed for the account.

### 4. Home
- Greeting and the patient's name (or "Guest").
- **Search field:** "Search by condition or specialty".
- **Upcoming session card**, if there is one: therapist, time, status, a "Track session" button and a chat button.
- **Browse by specialty:** orthopaedic, neurological, sports, paediatric, elderly care, women's health, and so on.
- **Top-rated therapists:** cards showing
  - photo or initials, name, specialty;
  - rating, price, distance;
  - "Next available: today 4:00".

### 5. Search and filters
- Search field and a results list of therapist cards.
- **Filters in a bottom sheet:**
  - specialty;
  - therapist gender (All / Male / Female);
  - sort: nearest / top rated / price.
- Buttons: Apply, Reset.
- **Empty state:** "No therapists match your filters".
- A button to switch to map view.

### 6. Map
- A real map with therapist pins around the patient's location.
- Tapping a pin opens a small card with a "View profile" button.
- **Empty state:** "No therapists available in this area".

### 7. Therapist profile
- **Header:** photo, name, specialty, verification badge.
- **Stats:** rating, years of experience, number of home sessions.
- About, and conditions treated.
- Reviews (stars, comment, date).
- A fixed "Book session" button at the bottom showing the price.

### 8. Booking (choose appointment)
- **Session type:** Home visit / Online.
- **Address** (home visits only): choose a saved address, or add a new one.
- **Day:** a horizontal strip of the next 14 days.
- **Time:** a grid of slots, with booked slots disabled.
- Notes for the therapist (optional).
- **"Booking for":** me, or a family member.
- A "Continue" button.

### 9. Add address (bottom sheet with a map)
- A map with a fixed pin in the centre; the user moves the map under it. Hint: "Move the map so the pin is on your building".
- A "Locate me" button (GPS).
- **Fields:** a label (Home / Work…) and the details (area, street, building, floor).
- **Button:** "Save address".

### 10. Review and confirm booking
- Booking summary: therapist, date, type, address.
- **Price breakdown:**
  - session fee;
  - transport fee;
  - late-cancellation fee, if any (with a short explanation);
  - total.
- Payment method: **Cash on arrival** (the only option; the design should show it as a clear fact, not as a choice among many).
- A line about the cancellation policy: free cancellation until 3 hours before, then a fee.
- A "Confirm booking" button.

### 11. Booking confirmed / request sent
- A calm success state (no flashy confetti).
- "Booking request sent — your therapist has been notified".
- Reference number and total.
- Buttons: "Track session" and "Back to home".

### 12. Session tracking (the most important screen)
- **A timeline of status stages:** booked → confirmed → on the way → session started → complete.
- **While the therapist is on the way:** a live map with the therapist's position and the home location, and an estimated arrival time.
- **Therapist card** with Call and Chat buttons.
- **Attachments:** view, plus upload an image or report.
- **Actions:** reschedule, cancel booking (with a confirmation dialog that warns about a late fee if one applies).
- **After the session:** a summary, and a link to the home programme.

### 13. Chat
- **Header:** the therapist's name and initials, with a real "Online" or "Offline" indicator.
- Messages as bubbles, sent (mine) and received, each with its time.
- **Quick replies** above the input: "Great, see you then", "I will be 10 min late", "The lift is out".
- Input field and a send button.
- **States:** empty ("Say hello"), loading, send failed.

### 14. Bookings
- Tabs: Upcoming / Past.
- **Each card:** therapist, date and time, type, status chip, amount.
- **Buttons by status:**
  - Pending: Chat, Cancel.
  - Confirmed: Track, Reschedule.
  - Completed: Rate session, Book again, Receipt.
- **Rating in a bottom sheet:** 5 stars plus an optional comment.
- **Empty state:** "No bookings yet".

### 15. Reschedule (bottom sheet)
- Choose a new day and time from the available slots.
- A "Confirm new time" button.
- A note that the other side will be notified.

### 16. Exercise programme (home plan)
- The exercises the therapist chose. **Each exercise shows:** name, reps or duration, a short description, and a tick box.
- A "Log today's progress" button, and a "Logged for today" state.
- A simple indicator of commitment across the week.
- **Empty state:** no programme yet.

### 17. Me (account)
- Name, with a way to edit it; the phone number.
- **Links:**
  - addresses (list, add, delete);
  - family;
  - exercise programme;
  - session history.
- Language (Arabic / English), Log out.

### 18. Family
- **List of members:** name, relation, age.
- **Add in a bottom sheet:** name, relation (Mother…), age.
- A "Book for them" button.

### 19. Notifications
- A list: booking accepted, therapist on the way, rescheduled, reminder, new message.
- Unread items are distinguished.
- A "Mark all as read" action.
- An empty state.

---

## Part two: the therapist app

**Bottom navigation (4 tabs):** Today, Schedule, Earnings, Profile.

### 20. Today (the therapist's home)
- Greeting.
- **An "Accepting requests" switch:** when it's off, no requests arrive, with a clear explanation.
- **Summary figures:** visits today, hours booked, earned today (JOD).
- **New requests:** each card shows
  - patient name, condition, area and distance;
  - time, type, fee;
  - a response countdown (the request expires);
  - Accept / Decline buttons.
- **Today's schedule:** each visit shows its time, patient, area and a status chip (Next / On the way / In progress / Done).
- **Empty state:** no visits today.

### 21. Visit details
- **Patient card:** name, initials, area, and Call and Chat buttons.
- **Details:** condition, the patient's note, full address, session type, your fee, payment method (Cash).
- **A small map** of the visit location, with a "Navigate" button (opens Google Maps or Waze).
- **Attachments** from the patient, and upload a report.
- **The main button changes with the stage:** "On my way" → "I have arrived" → "Start session".
- A "Reschedule" action.

### 22. Session in progress
- A large elapsed-time counter.
- **Session protocol:** a list of exercises with tick boxes.
- **Pain score after the session:** 0 to 10, with 4 descriptive levels (no pain, mild, moderate, severe — reassess).
- A session notes field.
- An "End session" button, with a note that it opens the home plan and fee collection.

### 23. Close the visit
- **Summary:** duration, exercises done, pain level.
- **Home plan:** choose exercises from a library. At least one is required.
- **Fee collection:** "Cash received — X JOD", showing the session fee, transport and any late fee, with the total that was collected.
- A "Send plan & close visit" button.

### 24. Schedule
- **Week view:** days with their visits as blocks by time.
- Tapping a day shows its visits.
- **Block time:** a bottom sheet to choose From/To or "Whole day". Blocked times are clearly marked in the schedule and can be removed.
- **Empty state:** no visits on this day.

### 25. Earnings
- **The month:** number of sessions, and cash collected.
- **Khutwa commission:** due, and paid. A "Nothing owed right now" state when the balance is zero.
- **A simple chart** of weekly earnings (clean, with no colour clutter).
- **Recent payments:** date, patient, amount, commission, status.

### 26. Therapist profile
- **Header:** photo, name, verification badge, rating, number of home sessions.
- **"Auto-accept requests" switch:** accepts requests that match your area and specialty.
- **Links:**
  - availability hours;
  - specialties;
  - service area and base location (update it from the current location, with confirmation);
  - licence and certificates;
  - bank account.
- Help & support (the team, 8 AM–10 PM), language, log out, version number.

### 27. Therapist notifications
- New request, cancellation, rescheduled, new message, and commission reminders.

### 28. Chat (therapist side)
- The same as screen 13, from the therapist's side.
- **Quick replies:** "I am on my way", "I have arrived, I am downstairs", "Please have some floor space and a towel ready".

---

## Part three: the admin dashboard (web)

**Layout:**
- A side menu with the logo, the user's name and role, and a platform status indicator (Healthy / No connection).
- An Arabic/English switch.
- Desktop first (1280px and above), and it must work reasonably on a tablet.

### A. Owner sign-in
- Phone number, then a verification code. A simple, serious design.

### B. Overview
- A period selector: last 7 / 30 / 90 days, plus Export (CSV).
- **Key figures (KPIs)** with the change versus the previous period:
  - bookings;
  - completed sessions;
  - session value;
  - commission.
- **"Daily bookings" chart:** completed versus cancelled.
- **Coverage by district:** the share of requests filled in each district. Low districts are flagged as needing more therapists.
- **"Needs action" list:** unfilled requests, verifications waiting, commissions overdue.
- Top performers (therapists).

### C. Bookings and operations
- **Tabs:** All, Live now, Upcoming, Completed, Issues (unfilled, cancelled).
- Search by reference number, patient or therapist.
- **Table columns:** reference, patient, therapist, time and payment, amount, status (a clear chip).
- An empty state for a filter with no results.

### D. Therapist verification
- A list of applications (New / In review / Docs missing).
- **Application details:** name, licence number, experience, service area, requested rate, and the documents.
- **Verification checklist:** licence, ID, certificates, and so on, with the completion state.
- Buttons: "Approve & onboard" and "Reject".

### E. Finance and commissions
- **Figures:** session value collected in cash; commission owed by therapists; commission received.
- The current commission rates (home visits 22%, online 15%) with a link to change them from Settings.
- **Balance by therapist:** how much each one owes.
- **Ledger of the latest completed sessions:**
  - date, therapist, patient, session fee, commission;
  - whether it includes a late-cancellation fee;
  - status (Owed / Received);
  - a "Mark received" button.

### F. Quality
- **Figures:**
  - average rating (vs the previous period);
  - on-time arrival (within 10 minutes of the appointment);
  - returning patients;
  - cancellation rate.
- **Rating distribution** (5 bars).
- **Ratings to follow up** (3 stars or fewer): Resolve / Escalate. Plus an empty state.

### G. Platform settings
- **Pricing and commission:**
  - commission rate for home visits and for online;
  - transport fee;
  - late-cancellation fee.
  - Note: "Applies to new bookings only".
- **Service coverage:** a list of districts with a switch for each. Turning a district off hides its therapists and stops new bookings there immediately.
- **Operating policies** (switches):
  - allow family bookings;
  - require a home plan to close a visit;
  - auto-reassign requests that get no response.
- **Operations team:**
  - members with name and phone;
  - add a member (Arabic name, English name, phone 07XXXXXXXX);
  - remove a member.

---

## States required on every screen
- **Loading:** skeleton rather than a spinner wherever possible.
- **Empty:** a short, useful sentence plus the next action. No big cartoon illustration.
- **Error:** a clear message and a "Try again" button.
- **Offline.**
- **Toast messages** for successful actions.

## What I want to receive
1. The design system: tokens, components, light and dark mode.
2. All the screens above: the patient app in Arabic (RTL), with a sample of screens in English to prove the LTR direction works.
3. The key flows linked together: booking → tracking → rating, and request → visit → session → close.
4. The admin dashboard: all its pages.
5. A new logo proposal for "خِطوة / Khutwa", simple and meaningful (a step, movement, recovery), usable as an app icon.
