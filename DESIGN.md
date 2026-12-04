---
name: Queen Builders CPMS: Ikebana Ma Alcove
description: Pre-login landing surface for Queen Builders CPMS, built on warm plaster, dark bronze rules, iris-blue actions, and active negative space (ma).
colors:
  plaster: "#f3efea"
  plaster-deep: "#e9e3da"
  ink: "#2b2723"
  ink-muted: "#6b635b"
  iris: "#254e9b"
  iris-hover: "#1d3f7e"
  bronze: "#6e563f"
  bronze-rule: "#d5ccc0"
typography:
  display:
    fontFamily: "BarlowCondensed, sans-serif"
    fontSize: "62px"
    fontWeight: 700
    lineHeight: 0.96
    letterSpacing: "-0.8px"
  headline:
    fontFamily: "BarlowCondensed, sans-serif"
    fontSize: "44px"
    fontWeight: 700
    lineHeight: 1.02
  title:
    fontFamily: "BarlowCondensed, sans-serif"
    fontSize: "24px"
    fontWeight: 700
    lineHeight: 1.02
  body:
    fontFamily: "Barlow, sans-serif"
    fontSize: "16px"
    fontWeight: 400
    lineHeight: 1.55
rounded:
  none: "0px"
spacing:
  nav-height: "72px"
  max-width: "1240px"
  gutter-wide: "48px"
  gutter-narrow: "20px"
world: growth-metamorphosis-branching-ikebana-ma-arrangement
---

# Design System: Queen Builders CPMS — Ikebana Ma Alcove

> **Scope.** This system covers the **pre-login landing surface only** (`flutter/lib/features/landing/views/landing_page.dart`, tokens in its private `_Alcove` class). Signed-in operating screens use the separate monochrome system (`flutter/lib/core/constants/` and `flutter/lib/core/theme/`).

## Overview

- **World:** `growth-metamorphosis-branching-ikebana-ma-arrangement` (`seed:98a490243570f3b7`), approved comp `.impeccable/mocks/comp-1.png`.
- **Palette:** Warm plaster (`#F3EFEA`) and recessed plaster (`#E9E3DA`) grounds, weathered charcoal-brown ink (`#2B2723`), muted stone-taupe secondary text (`#6B635B`), dark bronze (`#6E563F`) / hairline (`#D5CCC0`) architectural dividers, and iris-blue (`#254E9B`) reserved for primary sign-in actions and approved states.
- **Layout:** Fixed 72px `NavBar` with logo, section links, and `Login` button; asymmetric alcove split hero pairing generous open plaster (`ma`) and immediate Sign In CTA with the black-and-white steel-frame crane photograph (`assets/images/landing_frame.jpg`) resting on a 2px bronze baseline; followed by hairline-separated sections for Workspaces, Capabilities, Roles & Workflow, and expandable FAQs.
- **Shapes:** Clean square architectural corners (`0px`) throughout; no card boxes, no SaaS gradients, no decorative eyebrows.
