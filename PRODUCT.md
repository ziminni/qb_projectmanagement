# Product

<!-- impeccable:product-schema 1 -->

## Platform

web

Flutter desktop app (macOS, Windows, Linux) with a Flutter web build; the design language is the app's own, not native per-OS.

## Users

- **Queen Builders staff** signing in to their workspace: Project Manager (owner), Site Engineer / foreman, Accountant, System Administrator. Many hold more than one role and pick the active one after sign-in.
- **Invited clients** with an account issued by the system administrator, who see verified progress, billings and variation orders for their own project only.

The landing page serves people who already have, or are being given, an account. It is not a sales page for prospective clients.

## Product Purpose

CPMS (Construction Project Management System) is Queen Builders' internal system for running construction projects end to end: schedules and DUPA-based planning, daily site reports and attendance, material requests and procurement through the company's own store (the POS system), equipment borrowing, progress billing, variation orders, retention and payroll, plus a read-only client portal. Success means one source of truth replacing spreadsheets, paper logs and scattered messages.

## Positioning

Built for one contractor's actual workflow: it is wired to Queen Builders' own store (POS) for prices, stock and store-held debt, follows Philippine construction practice (DPWH bar chart, DUPA, progress billing with retention, ₱ amounts), and gives each role only the work it owns.

## Operating Context

- Used on office desktops and on site; real API mode talks to the Django backend, mock mode is used for demos and tests.
- Accounts are provisioned by the system administrator; password resets go through the Login dialog or the admin.
- Formal outputs (order slips, daily reports, billing statements) are exported from approved records.

## Capabilities and Constraints

- Roles: admin, owner (Project Manager), site engineer, accountant, client. Finance figures are hidden from site engineers.
- POS service credentials stay on the CPMS backend, never in Flutter.
- Mock values must never reach the server in API mode.

## Brand Commitments

- Name: **Queen Builders**. The QB logo (`flutter/assets/images/qb_logo.png`) is fixed.
- Typography and accent colour are open (decided 2026-12-01).

## Evidence on Hand

- Black-and-white photograph of a steel-frame building under construction with a tower crane, supplied by the user for the landing page (`~/Downloads/construction_bw.jpg`, 4000×6000). Not a Queen Builders project; do not caption it as one.
- No client testimonials, project portfolio, statistics or awards have been supplied. Do not invent them.

## Product Principles

1. Each person sees only the work they own.
2. Approved records are the truth; exports and client views come from them.
3. Calm and plain over clever: site and office staff need to find the next action fast.
4. Never claim what the system or company has not confirmed.
