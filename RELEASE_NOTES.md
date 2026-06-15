# Release Notes — Cashbridge Business POS

**App:** Cashbridge Business (by Cashbridge MFB)
**Device:** Trendit S680
**Version:** 1.0.2 (build 2)
**Released:** 15 June 2026
**Backend:** api.cashbridgepay.com (`/v1/business/pos`)

---

## Overview

This is the **first release on the Trendit S680 after rebranding**. The terminal
app has moved off the legacy Trendit POS platform and is now **Cashbridge
Business**, running entirely on the Cashbridge backend. Alongside the new look
and feel, this build hardens the card-payment (cashout) path, rewires all
value-added services onto the device API, and adds reliable over-the-air
updates.

---

## ✨ New brand experience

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

## 💳 Card payments (cashout)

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

## 🔁 Bills, airtime & transfers

- All value-added services — airtime, data, electricity, cable, betting and
  bank transfers — now run on the Cashbridge device API (`/pos/bills` and
  `/pos/transfer`).
- Server-side transaction-PIN verification before any debit.

## 🧾 Receipts & history

- Home transaction-history card now populates on dashboard refresh.
- Transaction history loads on screen open with corrected paging (resets on
  refresh).
- Status values render in uppercase, with declined/reversed/failed shown in red.
- Fixed a crash that blanked the transaction-detail screen when a record had an
  empty or invalid date.

## 👤 Operator access & sessions

- Operator onboarding and login gate: set password and transaction PIN after
  activation, then log in before reaching the dashboard.
- Operators stay logged in across reboots; the device re-authenticates silently,
  so a restart no longer forces a re-login (session valid for 7 days).
- Activation now self-restores after a reinstall.
- Removed the legacy admin PIN and merchant self-registration flow.

## 🔄 Stability & updates

- **New over-the-air updates:** updates compare by version code, verify the
  download's SHA-256 before installing, and can enforce a mandatory update via a
  blocking gate.
- Hardware back button no longer silently exits the app — it now shows an
  exit-confirmation prompt when there is nothing left to navigate back to.

## 🔒 Security & compliance

- Release builds never log cardholder data — PIN, PAN, track data and
  encryption keys are stripped from logs (PCI-DSS). Verbose HTTP logging is
  gated to debug builds only.
- Hardened cashout client with PCI-safe logging, idempotency and clearer error
  surfacing.

## 🛠 Platform

- Device API migrated to the Cashbridge backend (`api.cashbridgepay.com`); the
  terminal authenticates by hardware serial — no human login token required.
- Application ID `com.cashbridgepay.app`; Android `compileSdk` bumped to 36.
