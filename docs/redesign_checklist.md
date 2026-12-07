# Covoit Campus — redesign acceptance checklist

Sections 1 (foundations), 3 (accessibility) and 4 (responsive / overflow) of the
redesign brief, checked against the code and the automated suite.

**Verified on** 7 December 2026 · `flutter analyze` → no issues · `flutter test`
→ 58/58 pass.

| Suite | What it locks down |
| --- | --- |
| `test/design_tokens_test.dart` | Palette, radii, font, spacing scale, flat elevation |
| `test/accessibility_test.dart` | Semantics labels, 48 dp targets, tooltips, non-colour cues |
| `test/overflow_test.dart` | 360 dp / 1.3× / 2.0× / landscape, long city names |
| `test/widget_test.dart`, `gestures_test.dart`, `screen_flows_test.dart` | Existing behaviour and gesture contracts (unchanged) |

---

## Section 1 — Foundations

| # | Requirement | Expected | Result | Evidence |
| --- | --- | --- | --- | --- |
| 1.1 | One palette, exact hex values | `#1F4E79` blue, `#F2B544` saffron, `#F6F8FB` off-white, `#FFFFFF` card, `#E3E8EF` border, `#14213D` / `#5B6577` text, `#7B5EA7` violet | **PASS** | `design_tokens_test.dart` — "palette matches…" |
| 1.2 | No scattered hex values | Widgets read `AppTheme.*` or `Theme.of(context)`; only the avatar fallback palette declares its own tints | **PASS** | Grep for `Color(0x` → theme tokens + 6 named avatar tints |
| 1.3 | One bundled font family | IBM Plex Sans Arabic, four static TTFs, safe fallback list | **PASS** | `design_tokens_test.dart`; `pubspec.yaml` `fonts:` block |
| 1.4 | No typography package | No `google_fonts` or equivalent | **PASS** | `pubspec.yaml`: only `url_launcher`, `share_plus` + SDK packages |
| 1.5 | One type scale | Named `TextTheme` in `AppTheme`, tabular figures for times/prices | **PASS** | `app_theme.dart` lines 91–112 |
| 1.6 | Spacing rhythm | 4 / 8 / 12 / 16 / 24 + 96 dp FAB clearance | **PASS** | `design_tokens_test.dart` — "spacing scale…" |
| 1.7 | Radii | Cards 16, chips 8, buttons 12, price badge stadium | **PASS** | `design_tokens_test.dart`; `price_badge.dart` `StadiumBorder` |
| 1.8 | Saffron discipline | Price, one primary CTA per screen, "Last seat" only — always with dark text | **PASS** | `PriceBadge`, `PrimaryButton`, `SeatsIndicator`; 8.7:1 contrast |
| 1.9 | Flat surfaces | No gradients, glassmorphism, heavy shadows, entrance/hover effects | **PASS** | `design_tokens_test.dart` elevation checks; grep for `Gradient` / `BoxShadow` / `BackdropFilter` / `MouseRegion` → none |
| 1.10 | Contrast (WCAG AA) | Body text ≥ 4.5:1, large text ≥ 3:1 | **PASS** | Text 15.0:1, secondary 5.9:1, white/blue 8.7:1, dark/saffron 8.7:1, white/violet 5.3:1 |
| 1.11 | Architecture unchanged | `Navigator` + `MaterialPageRoute`, `StatefulWidget` + `setState`, no state-management or router packages | **PASS** | `pubspec.yaml`; screen files |

---

## Section 3 — Accessibility

| # | Requirement | Expected | Result | Evidence |
| --- | --- | --- | --- | --- |
| 3.1 | Ride card is one screen-reader element | Single semantics label with route, date, time, price, seats, driver, amenities | **PASS** | `accessibility_test.dart` — "a board card is ONE labelled element…" |
| 3.2 | Saved card is one element | Single label, says "saved" | **PASS** | `accessibility_test.dart` — "a saved card is ONE labelled element…" |
| 3.3 | Tap targets ≥ 48 × 48 dp | Icon buttons, FAB, chips, detail actions, primary CTA | **PASS** | `accessibility_test.dart` — 48 dp checks |
| 3.4 | Icon-only controls labelled | Tooltips on saved / filters / post; icons carry `semanticLabel` | **PASS** | `accessibility_test.dart`; `home_header.dart`, `ride_card.dart` |
| 3.5 | No colour-only information | Selection = checkmark + tint; urgency = words + warning icon; amenities = icon + text | **PASS** | `accessibility_test.dart` — chips, "Last seat", amenity indicators |
| 3.6 | Contact actions are readable controls | Five visible text buttons, not icon-only | **PASS** | `accessibility_test.dart` — detail actions |
| 3.7 | Section titles exposed as headers | `Semantics(header: true)` | **PASS** | `section_header.dart`; covered by the semantics tree |
| 3.8 | State changes announced in text | SnackBars for save / undo / remove / errors | **PASS** | Existing `gestures_test.dart` / `screen_flows_test.dart` |
| 3.9 | Reduced-motion safe | No entrance animation; only the existing short heart overlay | **PASS** | `ride_card.dart`; `MediaQuery.disableAnimations` not required for a 250 ms scale/fade |

---

## Section 4 — Responsive layout and overflow

| # | Requirement | Expected | Result | Evidence |
| --- | --- | --- | --- | --- |
| 4.1 | 360 dp portrait @ 1.3× | Home, detail, post, filter, saved: no overflow | **PASS** | `overflow_test.dart` — five screens |
| 4.2 | 360 dp portrait @ 2.0× | Same five screens survive the doubled scale | **PASS** | `overflow_test.dart` |
| 4.3 | Landscape | Home and saved at 690 × 360; detail/post/filter also checked at 690 × 360 | **PASS** | `overflow_test.dart` |
| 4.4 | Long city names | `maxLines: 1` + `TextOverflow.ellipsis` | **PASS** | `overflow_test.dart` — "long city names ellipsize…" |
| 4.5 | Board footer at large text | Seat pill drops under the driver identity above 1.2× | **PASS** | `ride_card.dart`; 2.0× test |
| 4.6 | Saved rides grid at large text | Single-column list above 1.2× or below 320 dp | **PASS** | `saved_rides_screen.dart`; 1.3× / 2.0× tests |
| 4.7 | Compact card footer | Price + seat pill wrap instead of clipping | **PASS** | `compact_ride_card.dart`; 2.0× test |
| 4.8 | Detail contact row | `Wrap` so five actions flow onto extra lines | **PASS** | `contact_buttons.dart`; 1.3× / 2.0× tests |
| 4.9 | Forms stay scrollable | `SingleChildScrollView` + `SafeArea`, keyboard-safe | **PASS** | `post_ride_screen.dart`, `filter_screen.dart`, `ride_detail_screen.dart` |
| 4.10 | No clipped tile text | `Expanded` + ellipsis on every variable-length label | **PASS** | Widget review; card tests |

---

## Notes and limits

- The 2.0× cases are extra insurance; the brief only asks for 1.3×.
- Screen-reader checks read Flutter's semantics tree. A final on-device TalkBack
  pass is still worth doing before release, because it also exercises the
  platform's own verbosity and focus order.
- Dark theme shares the same tokens and stays flat, but visual checks were done
  in light mode (the brief describes the light palette).

## Reproduce

```powershell
& "C:\src\flutter\bin\flutter.bat" analyze
& "C:\src\flutter\bin\flutter.bat" test
```
