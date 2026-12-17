# 0008 — Where the canvas and the plan disagree on patterns

Date: 2026-12-06 · Status: accepted (phase 1b; developer calls, owner may
overrule)

## Context
The plan (§4) gives a one-line spec per pattern; the canvas draws them,
sometimes differently from the plan or from itself. The source order in
CLAUDE.md applies: the canvas wins on look and copy, the plan on tokens
and behaviour. Where the canvas disagrees with itself, the variant that
matches the plan wins.

## Decisions
| Pattern | Canvas | Built |
|---|---|---|
| Primary button | 50, 48 on auth screens, 46 in places | 50 everywhere (plan) |
| Secondary button | 40 (tokens: control 44) | 44 (`medium`); 36 `small` keeps a 44 tap area |
| Destructive | also a soft red (dangerSoft) style | added `destructiveSoft` (canvas) |
| Disabled button | neutralSoft with #A3AEB8 text, no opacity | neutralSoft with `disabled` text; tap announces the reason, the reason shows under it |
| Field | auth fields 48, error border 1.5 or 2 | 46 everywhere, error 2 px plus an icon |
| Field focus | 2 px blue (PatientsNoMatch) vs navy outline (tokens) | 2 px blue |
| Segmented track | #E6EBF0 | `track` #E6EBF0 (canvas) |
| Appointment card | rows inside one card; doctor and speciality, no service | `GroupedCard` + `AppointmentRow` as drawn |
| Confirm | sheet; prototype closes it on the overlay | sheet; only its buttons close it (plan) |
| Sheet drag | not drawn | drag down closes ordinary sheets (plan) |
| Toast radius | 12 (Today) and 16 (Attendance) | 16 (plan §3: toast = card radius) |
| Loading | static (TodayLoading), pulsing (prototype) | static (plan §9: nothing repeats on its own) |
| Checkbox ring | #A3AEB8 | `disabled` #8A96A1: #A3AEB8 is under 3:1 on white |
| Day switch, off | #C9D3DB track | `disabled` #8A96A1, same reason |
| Time chip and "+ Add time" | 36 high, × 30 wide | 44 high (plan §11); × stays 30 wide, over the 24 minimum |
| Time chip padding | 4 at the start edge, 12 before the × | 12 at the start edge, 4 before the × (the RTL shorthand was read as LTR) |
| Off-scale text | 12.5, 13.5, 15.5 | nearest token: caption 13, bodyLarge 15 |
| DayProgress on open | tick draws on every mount | tick, pulse and ring animate only when a count changes (plan §9); the card still fades in once |

## Consequences
Every pattern exists once in `core/design_system/widgets`. Features pick a
variant; they never restyle one. Status-to-tone mapping (for example
"confirmed", drawn both navy and grey) is decided per feature.
