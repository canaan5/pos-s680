# Release Notes — Cashbridge Business POS

**App:** Cashbridge Business (by Cashbridge MFB)
**Device:** Trendit S680
**Backend:** api.cashbridgepay.com (`/v1/business/pos`)

---

## 1.0.7 (build 7) — 19 June 2026

### Overview

A **transfers & history** fix-up. A successful bank transfer is no longer
misreported as a failure, Same Bank (Cashbridge) transfers now start from the
account number with a Username option alongside, and money received into the
business now reads as an incoming cash-in — with the sender's name — instead of
an outgoing transfer.

### 💸 Transfers

- **Successful transfers no longer report as failures.** The transfer and
  fee-calculation endpoints return an account-centric payload
  (`reference` / `account_name` / `account_number`) with the amounts as strings
  (e.g. `"50"`). The app expected different keys and numeric types, so a
  completed transfer parsed as a failure — and the fee/confirm sheet showed ₦0,
  tempting the operator into a double-send. The responses are now mapped to the
  real API shape and string amounts are coerced to numbers, so a successful
  transfer is shown as successful and the fee/total are correct.
- **Same Bank transfer now defaults to account number, with a Username tab.**
  Sending to another Cashbridge account was username-only. The Same Bank flow
  now opens on a dedicated screen with **Account number** and **Username** tabs,
  defaulting to account number — the way most operators identify a recipient —
  while keeping username available.
- **Fixed "Continue" doing nothing on the transfer screen.** Under the app's
  `go_router` navigation, the amount step was pushed by a named route that no
  longer resolved, so tapping Continue silently failed. It now opens the amount
  screen directly.

### 🧾 History

- **Money received now reads as a cash-in, not an outgoing transfer.** Incoming
  funds — both NIP transfers from other banks and internal Cashbridge
  transfers — post as a `credit`, but the history list rendered them as an
  outgoing transfer showing the business's own name. A credit row is now shown
  as an **incoming cash-in** that surfaces the **sender's** name (and bank),
  matching what actually happened.

---

## 1.0.6 (build 6) — 19 June 2026

### Overview

A **transaction history & cashout detail** fix-up. The home dashboard's recent
activity list now actually shows transactions, and tapping a cashout — from the
home card or the History tab — opens a full card receipt instead of a near-empty
one. Reprinting a cashout from history now produces the complete slip.

### 🧾 Cashout details (history)

- **Full card detail on the receipt screen.** Opening a card cashout from
  history previously showed only the amount, a generic "Transaction" type, the
  status and the reference. It now renders the card (type + masked PAN), STAN,
  RRN, auth code, issuer response code and fee — the same detail as the live
  post-cashout slip — with a card badge instead of the fallback icon.
- **Reprints print the full receipt.** Re-printing a cashout from history routed
  through the generic VAS/transfer print template, which dropped every card
  field. Cashouts now reprint via the native `print-cashout` path
  (`cashoutPrintData`), so the slip carries card type, masked PAN, STAN, RRN and
  auth code.

### 🏠 Home transaction history

- **Recent activity now shows transactions.** The home "Transaction History"
  card was always empty: it read a legacy feed whose rows were decoded away to
  `null` by the typed response converter. It now reads the same unified
  `/history` feed (VAS + transfers + cashouts) the History tab uses, so the card
  and the full list always agree. Rows tap through to the shared receipt.

---

## 1.0.5 (build 5) — 18 June 2026

### Overview

A **cashout receipt** fix-up. The withdrawal slip now reads as a proper POS
receipt: no more `null`/blank lines, the version and "Powered by" sit on their
own lines, and the receipt carries the detail an agent and an issuer dispute
actually need (MID and the issuer response code/message).

### 🧾 Cashout receipt

- **No more `null` or empty rows.** Fields the card/switch didn't supply (e.g.
  card type, AID, name) are now skipped entirely instead of printing the literal
  word `null` or a blank row. Added a shared `printRow` helper in
  `PrintManager` that drops any empty/`null` value, and every receipt value is
  normalised to a string in `cashoutPrintData`.
- **`REFERENCE: null` fixed.** The footer reference read a `reference` key that
  the cashout print data never set. It now shows the **backend cashout id** — the
  reference an agent quotes to support for a requery/dispute — and is hidden when
  absent. (The switch **RRN** remains in the body.)
- **Version & "Powered by" are on separate lines.** The cashout path was missing
  the line break after the version, so it printed `1.0.xPowered by Cashbridge
  MFB`. Now each is on its own centred line, matching the other receipts.
- **More detail.** The receipt now prints the **MID** (terminal merchant id) and
  the **issuer RESPONSE** (response code + message) — the latter previously never
  appeared, even on a decline. The amount is now centred and bold.
- **Expiry date removed.** The card expiry is no longer printed alongside the PAN
  (PCI-DSS discourages it on a cardholder receipt).
- **Reprints from history** now carry the same card detail (PAN, card type, auth
  code, response, reference) as the live receipt.

---

## 1.0.4 (build 4) — 18 June 2026

### Overview

A **performance and consistency** release. The app no longer fetches fonts over
the network at runtime — a long-standing cause of sluggish, janky screens on the
terminal — and every services screen now wears the same Cashbridge design as
Cashout, so the whole app reads as one brand.

### ⚡ Performance

- **Fonts are now bundled, not downloaded.** The app used `google_fonts`, which
  fetched Manrope/Inter/PublicSans from `fonts.gstatic.com` on first use of each
  screen — on the POS terminal (slow CPU, flaky network) this stalled and janked
  every screen's first paint, and silently fell back to a default font when
  offline. All weights are now shipped inside the app and runtime fetching is
  disabled (`GoogleFonts.config.allowRuntimeFetching = false`), so text renders
  instantly and identically online or offline. This is independent of release vs
  debug — it was slow in both before.

### 🎨 Services rebrand

- **All service screens now match the Cashbridge Business design** (previously
  only Cashout did): **Transfer, Airtime, Data, Cable TV, Electricity and
  Betting** were ported to the shared design system — the `AppNavBar` header,
  grey-filled rounded input fields with ClashDisplay labels, Inter typography,
  the gradient primary button, and full light/dark theming. A new shared
  `FieldLabel` / `FieldShell` widget set keeps every service flow visually
  identical. Styling only — all payment logic, validation and navigation are
  unchanged.

### 🧭 Home, profile & navigation refresh

- **Full-screen "All Services" page** replaces the half-height grid bottom-sheet
  that the home "More" / "Pay Bills" buttons used to open. It mirrors the
  Cashbridge Business app's Bills hub: a 2-column grid of white cards, each with
  a tinted icon, title and a one-line description (e.g. *Cashout — Withdraw cash
  with a card*) on the neutral background.
- **Transaction History rebuilt to match the Business app.** Rows are now
  grouped by day ("Today" / "Yesterday" / "12 June 2026") into white cards with
  divider-separated entries — service badge, title, status-coloured amount and
  time — on the neutral background, plus a friendly empty state. Replaces the old
  grey-tile list. A new shared `TransactionRow` widget keeps the history and home
  cards visually identical to the business app's `TransactionListItem`.
- **Profile hero now shows the full business name** (wraps to two lines so it's
  never clipped) instead of the operator's first name.
- **Home top-right is now a Print Manager shortcut.** POS terminals don't
  surface notifications, so the notification bell and its empty placeholder page
  were removed; the header icon now opens the Print Manager (EOD/EOW/EOM reports)
  in one tap.
- **Profile, Personal Details, Transaction PIN and Change PIN screens
  rebranded** to the Cashbridge design language — Inter/ClashDisplay typography,
  white cards on the neutral background, brand-tinted icons and full light/dark
  theming. The profile menu rows now carry short descriptions, Personal Details
  shows clean label/value rows (with copy-to-clipboard on the account number),
  and the off-brand blue/Manrope styling on the PIN flow is gone.
- **New shared `MenuTile` widget** backs the services list, the profile menu and
  the transaction-pin menu so every "list of choices" in the app reads the same
  way. Styling/navigation only — no behavioural changes.

---

## 1.0.3 (build 3) — 17 June 2026

### Overview

This release introduces **remote fleet management**: owners can now control
terminals in real time from the Cashbridge backend — block or log out a device,
reset its credentials, and trigger remote receipt reprints. It also rebrands the
printed receipt, hardens card-payment timeout handling, and fixes over-the-air
installs after the rebrand.

### 🛰️ Remote device management & fleet control

- **Owner remote commands:** terminals now act on real-time commands over a new
  per-device `control_{serial}` channel — **block**, **logout**, **PIN reset**
  and **password reset** force the terminal to re-authenticate so a server-side
  block or cleared credential takes effect immediately; **feature-update** and
  **config-refresh** are accepted as no-ops (enforced server-side).
- **Self-logout on a blocked terminal:** when an owner suspends or decommissions
  a device, the backend rejects every request with `403 TERMINAL_BLOCKED`. The
  app now clears the session and returns to activation instead of retry-looping,
  so a device that was offline when it was blocked is locked out as soon as it
  reconnects.
- **Per-device real-time channels:** each subscription is bound to the
  terminal's hardware serial using per-channel subscription tokens, so a terminal
  can only receive its own inflow, control and fleet events — never another
  tenant's. Backward compatible: falls back gracefully when the backend issues
  no tokens.
- **Owner-initiated reprints:** remote receipt reprints (`print_{serial}`) now
  work end-to-end — removed a leftover dev-device gate that blocked all real
  terminals, and reprints route to the correct layout (cashout vs transaction).

### 🧾 Receipts & printing

- Printed receipts now carry the **CashBridge** mark instead of the legacy
  kashPay logo, scaled to preserve its aspect ratio.
- Receipts print **darker** — print density was raised across cashout,
  transaction and end-of-day/week/month reports, which previously printed too
  light.

### 💳 Card payments (cashout)

- **Fixed a timeout watchdog cancelling the next transaction:** a completed
  cashout's 60-second EMV timeout could fire midway through a following
  transaction and reset it. The watchdog is now tagged per transaction and torn
  down with the transaction it belongs to.

### 🔄 Stability & updates

- **Fixed OTA updates that downloaded but never installed:** the Android
  file-provider authority still used the pre-rebrand identifier, so the installer
  never launched. OTA installs now complete on the rebranded app
  (`com.cashbridgepay.app`).
- **Scrollable release notes** on the update screens, so the install button stays
  reachable on a mandatory update even with a long changelog.

---

## 1.0.2 (build 2) — 15 June 2026

### Overview

This is the **first release on the Trendit S680 after rebranding**. The terminal
app has moved off the legacy Trendit POS platform and is now **Cashbridge
Business**, running entirely on the Cashbridge backend. Alongside the new look
and feel, this build hardens the card-payment (cashout) path, rewires all
value-added services onto the device API, and adds reliable over-the-air
updates.

### ✨ New brand experience

- Rebranded the terminal end-to-end to **Cashbridge Business** — device label,
  app name, splash, loader and onboarding.
- Redesigned home screen to match the Cashbridge Business dashboard: gradient
  header, balance block, quick actions, and services + transaction cards.
- Applied the Cashbridge Business design language across services, history and
  profile — light theme by default, gradient buttons, ClashDisplay headers, and
  redesigned input fields and transaction rows.
- New onboarding carousel (progress bar, illustration cards, gradient Activate)
  and a centered white loader dialog.
- Restyled all selector sheets (network, bank, plan, power, provider,
  beneficiaries, save-beneficiary) to clean white rows with neutral chevrons.
- Unified auth screens on a dark background with status bar / hardware bottom bar
  matched to each screen.

### 💳 Card payments (cashout)

- **More reliable approvals:** every card dip now sends the EMV transaction
  counter (ATC) so each transaction gets a unique idempotency key. This fixes a
  bug where repeat same-amount dips on one card were deduplicated as replays and
  never reached the switch.
- **Online-secured transactions:** card payments now force online PIN
  verification and online EMV authorization for every cashout.
- **Accurate outcomes:** receipts now show the true result — a non-approved
  cashout reads **DECLINED** (not "Timeout"), with the exact response code and
  message. A missing response code can no longer be misreported as approved.
- **Richer receipts:** cashout receipts show Amount, Charge, Total, Response and
  Auth Code, and print metadata (cardholder name, card type, auth code, AID,
  masked PAN).
- **Redesigned cashout flow:** always-visible inline keypad with live amount,
  segmented account-type chips, labelled amount on the Pay button, and a cleaner
  insert-card modal.
- **Full transaction audit + geolocation:** terminals forward the EMV audit set
  (cardholder name, AID, TVR, TSI, card sequence, service code) plus device and
  channel telemetry, and attach a best-effort terminal location (never blocks
  the transaction).

### 🔁 Bills, airtime & transfers

- All value-added services — airtime, data, electricity, cable, betting and
  bank transfers — now run on the Cashbridge device API (`/pos/bills` and
  `/pos/transfer`).
- Server-side transaction-PIN verification before any debit.

### 🧾 Receipts & history

- Home transaction-history card now populates on dashboard refresh.
- Transaction history loads on screen open with corrected paging (resets on
  refresh).
- Status values render in uppercase, with declined/reversed/failed shown in red.
- Fixed a crash that blanked the transaction-detail screen when a record had an
  empty or invalid date.

### 👤 Operator access & sessions

- Operator onboarding and login gate: set password and transaction PIN after
  activation, then log in before reaching the dashboard.
- Operators stay logged in across reboots; the device re-authenticates silently,
  so a restart no longer forces a re-login (session valid for 7 days).
- Activation now self-restores after a reinstall.
- Removed the legacy admin PIN and merchant self-registration flow.

### 🔄 Stability & updates

- **New over-the-air updates:** updates compare by version code, verify the
  download's SHA-256 before installing, and can enforce a mandatory update via a
  blocking gate.
- Hardware back button no longer silently exits the app — it now shows an
  exit-confirmation prompt when there is nothing left to navigate back to.

### 🔒 Security & compliance

- Release builds never log cardholder data — PIN, PAN, track data and
  encryption keys are stripped from logs (PCI-DSS). Verbose HTTP logging is
  gated to debug builds only.
- Hardened cashout client with PCI-safe logging, idempotency and clearer error
  surfacing.

### 🛠 Platform

- Device API migrated to the Cashbridge backend (`api.cashbridgepay.com`); the
  terminal authenticates by hardware serial — no human login token required.
- Application ID `com.cashbridgepay.app`; Android `compileSdk` bumped to 36.
