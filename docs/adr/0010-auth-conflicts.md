# 0010 — Auth screens: where the sources disagree

Date: 2026-12-06 · Status: accepted (phase 2; developer calls, owner may
overrule)

## Context
Sign-in, registration, password reset and pending approval are drawn on
canvas page «الدخول والحساب» and run in the prototype. The knowledge base
(ACCESS, R28–R60), the SRS (CM-ACC, SH-05/07/08) and the plan (§8)
sometimes say otherwise. Source order: KB behaviour → SRS wording →
canvas look and copy → plan tokens.

## Decisions
| Topic | Sources | Built |
|---|---|---|
| Wrong details message | KB/SRS «بيانات الدخول غير صحيحة»; canvas «الإيميل أو كلمة المرور غلط…» | Canvas copy: it is also generic, so the KB rule (never say which field) holds |
| After an ended session | SRS SH-08: back to the same page; prototype: Today | Same page (`?from=`), Today when there is none |
| Sign-in email label | KB «إيميل العيادة»; canvas «الإيميل» | Canvas |
| Register button | KB «تسجيل»; canvas «أرسل طلب التسجيل» | Canvas |
| Required marks | Register panel has *, sign-in has none | As drawn |
| Pending: language switch | KB: at the bottom; canvas: in the top bar | Canvas (one AuthTop for all auth screens) |
| Pending badge colour | Plan "under review" = blue; canvas amber | Canvas amber (`StatusTone.warning`) |
| Field and button height | Canvas 48 | 46 field, 50 button (ADR 0008) |
| Title size | Canvas 22 | `headline` 20 (nearest token) |
| Reset email | Not said | What was typed on sign-in carries over |
| Sending | SH-05: button disabled while sending; no spinner drawn | Repeated taps are ignored until the answer; no visual change |
| Language before sign-in | Shared behaviour: device language if Arabic or English, else English | `AppLocales.forDevice`; a language picked in the app is saved and wins |
| Password eye | Prototype omits it on sign-in | On every password field (N-06) |

## Consequences
The auth feature stays UI-only on `assets/mock/auth.json` until the API
contract arrives. Gaps with no source are STATUS Deferred rows
(D-012…D-015), never invented.
