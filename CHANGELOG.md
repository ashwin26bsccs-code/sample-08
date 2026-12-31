# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [6dbab93] - 2026-12-31 15:52:11 IST

- **Progression**: `46afcd1` --> `8b4af2a` --> `6dbab93`
- **Old Commit Hash**: `46afcd1`
- **New Commit Hash**: `6dbab93`
- **Timestamp (IST)**: `2026-12-31 15:52:11 IST`
- **Commit Message**: `scan history`

### Progression Summary
Added `ScanHistoryService` in `Source-Code/lib/services/scan_history_service.dart` to store previously scanned products with timestamps.
Updated `Source-Code/lib/screens/history_screen.dart` to display saved scan entries with quick Read Aloud, Product Information navigation, and Clear History controls.
Updated `Source-Code/lib/screens/barcode_scanner_screen.dart` to automatically record every identified product in scan history.
Added an empty state prompt so users know scanned products will appear on the History tab.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__15-02-45.log` captures this session in VS Code on `sample-08`.
It records the prompt asking to save previously scanned product details so users can access them again easily.
It ends with the user invoking the commit builder command with the commit message `scan history`.
The committed changes in `6dbab93` match the requested scan history service, screen, and scanner integration.

---

## [46afcd1] - 2026-12-31 15:48:23 IST

- **Progression**: `4130dd9` --> `9de8227` --> `46afcd1`
- **Old Commit Hash**: `4130dd9`
- **New Commit Hash**: `46afcd1`
- **Timestamp (IST)**: `2026-12-31 15:48:23 IST`
- **Commit Message**: `shopping assistant`

### Progression Summary
Added `ShoppingAssistantScreen` in `Source-Code/lib/screens/shopping_assistant_screen.dart` with a 5-step guided `Stepper` flow for shopping.
Included quick-launch buttons for Barcode Scanner, Price Reader, Quantity Reader, Expiry Scanner, Allergens, and Product Comparison.
Automatically announced each step aloud via `VoiceReaderService`, with an app-bar button to repeat or stop speech.
Updated `Source-Code/lib/screens/voice_navigation_screen.dart` to support the `"Shopping assistant"` voice command (`assistant`, `guide`).

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__15-02-45.log` captures this session in VS Code on `sample-08`.
It records the prompt asking for a shopping assistant that guides users step by step while scanning products during shopping.
It ends with the user invoking the commit builder command with the commit message `shopping assistant`.
The committed changes in `46afcd1` match the requested shopping assistant screen and voice navigation update.

---

## [4130dd9] - 2026-12-31 15:44:33 IST

- **Progression**: `e89e36d` --> `353deb2` --> `4130dd9`
- **Old Commit Hash**: `e89e36d`
- **New Commit Hash**: `4130dd9`
- **Timestamp (IST)**: `2026-12-31 15:44:33 IST`
- **Commit Message**: `price comparison`

### Progression Summary
Updated `ProductComparisonScreen` in `Source-Code/lib/screens/product_comparison_screen.dart` with a price-to-quality value score (`(qualityScore / price) * 100`).
Added a Value Score (Quality per ₹) comparison row that highlights the better-value product.
Updated the recommendation text to explain which product offers better value based on quality and price difference.
Renamed the voice action button to Announce Best Value for clearer spoken guidance via `VoiceReaderService`.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__15-02-45.log` captures this session in VS Code on `sample-08`.
It records the prompt asking to compare prices of similar products and announce which offers better value based on quality.
It ends with the user invoking the commit builder command with the commit message `price comparison`.
The committed changes in `4130dd9` match the requested value score comparison and voice announcement update.

---

## [e89e36d] - 2026-12-31 15:39:22 IST

- **Progression**: `7afb82b` --> `671d0bc` --> `e89e36d`
- **Old Commit Hash**: `7afb82b`
- **New Commit Hash**: `e89e36d`
- **Timestamp (IST)**: `2026-12-31 15:39:22 IST`
- **Commit Message**: `quantity reader`

### Progression Summary
Added `QuantityReaderScreen` in `Source-Code/lib/screens/quantity_reader_screen.dart` to detect product quantity, weight, and volume.
Included a Detect & Announce Quantity action with sample grocery measurements and automatic voice announcements via `VoiceReaderService`.
Added manual label text input with regex extraction for common units (`kg`, `g`, `mg`, `l`, `liter`, `ml`, `oz`, `lb`, `pcs`, `pieces`, `pack`, `count`).
Updated `Source-Code/lib/screens/voice_navigation_screen.dart` to support the `"Read quantity"` voice command (`quantity`, `weight`, `volume`).

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__15-02-45.log` captures this session in VS Code on `sample-08`.
It records the prompt asking to identify product quantity, weight, or volume and announce it to the user.
It ends with the user invoking the commit builder command with the commit message `quantity reader`.
The committed changes in `e89e36d` match the requested quantity reader screen and voice navigation update.

---

## [7afb82b] - 2026-12-31 15:35:11 IST

- **Progression**: `791c9a2` --> `bcf1a20` --> `7afb82b`
- **Old Commit Hash**: `791c9a2`
- **New Commit Hash**: `7afb82b`
- **Timestamp (IST)**: `2026-12-31 15:35:11 IST`
- **Commit Message**: `product information`

### Progression Summary
Added `ProductInfoScreen` in `Source-Code/lib/screens/product_info_screen.dart` to display product name, brand, category, price, unit/size, and barcode.
Automatically announced full product details aloud via `VoiceReaderService` when the screen opens, with Read Details Aloud and Stop controls.
Updated `Source-Code/lib/screens/barcode_scanner_screen.dart` to announce scanned product details immediately after lookup.
Added a Full Details button on the barcode scanner result card to open `ProductInfoScreen`.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__15-02-45.log` captures this session in VS Code on `sample-08`.
It records the prompt asking to display and announce product names, brands, category, and available details after scanning.
It ends with the user invoking the commit builder command with the commit message `product information`.
The committed changes in `7afb82b` match the requested product information screen and scanner integration.

---

## [791c9a2] - 2026-12-31 15:31:15 IST

- **Progression**: `fd39e62` --> `17ed77a` --> `791c9a2`
- **Old Commit Hash**: `fd39e62`
- **New Commit Hash**: `791c9a2`
- **Timestamp (IST)**: `2026-12-31 15:31:15 IST`
- **Commit Message**: `voice navigation`

### Progression Summary
Added `VoiceNavigationScreen` in `Source-Code/lib/screens/voice_navigation_screen.dart` to navigate ShopSight using simple voice commands.
Included a large Speak Command button, command input fallback, and spoken feedback powered by `VoiceReaderService`.
Mapped voice commands to all screens: barcode scanner, label OCR, price reader, expiry scanner, ingredients reader, allergen detection, product comparison, voice reader, and home.
Updated `Source-Code/lib/app.dart` to add a global `Voice Nav` floating action button on the main `Scaffold`.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__15-02-45.log` captures this session in VS Code on `sample-08`.
It records the prompt asking to allow blind users to navigate the entire application using simple voice commands.
It ends with the user invoking the commit builder command with the commit message `voice navigation`.
The committed changes in `791c9a2` match the requested voice navigation screen and global button wiring.

---

## [fd39e62] - 2026-12-31 15:27:40 IST

- **Progression**: `5160d62` --> `128a39e` --> `fd39e62`
- **Old Commit Hash**: `5160d62`
- **New Commit Hash**: `fd39e62`
- **Timestamp (IST)**: `2026-12-31 15:27:40 IST`
- **Commit Message**: `product comparison`

### Progression Summary
Added `ProductComparisonScreen` in `Source-Code/lib/screens/product_comparison_screen.dart` to compare two similar grocery products side by side.
Included comparison rows for Price, Ingredients, Quality, and Expiry Date with visual highlighting for the better option.
Added a recommendation summary card and Read Comparison Aloud / Stop controls powered by `VoiceReaderService`.
Updated `Source-Code/lib/screens/home_screen.dart` and `Source-Code/lib/app.dart` to place Allergens and Compare side by side.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__15-02-45.log` captures this session in VS Code on `sample-08`.
It records the prompt asking to compare two similar products based on price, ingredients, quality, and expiry date.
It ends with the user invoking the commit builder command with the commit message `product comparison`.
The committed changes in `fd39e62` match the requested product comparison screen and home screen wiring.

---

## [5160d62] - 2026-12-31 15:23:33 IST

- **Progression**: `b12d25e` --> `025b9e0` --> `5160d62`
- **Old Commit Hash**: `b12d25e`
- **New Commit Hash**: `5160d62`
- **Timestamp (IST)**: `2026-12-31 15:23:33 IST`
- **Commit Message**: `allergen detection`

### Progression Summary
Added `AllergenDetectionScreen` in `Source-Code/lib/screens/allergen_detection_screen.dart` to detect listed allergens such as peanuts, milk, gluten, tree nuts, soy, and eggs.
Included automatic expiry date extraction (`YYYY-MM-DD` / `DD/MM/YYYY`) with expired vs. within-date status checks.
Displayed detected allergen chips, expiry status cards, and Read Alert Aloud / Stop controls powered by `VoiceReaderService`.
Updated `Source-Code/lib/screens/home_screen.dart` and `Source-Code/lib/app.dart` to add and wire the Allergen & Expiry Check button.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__15-02-45.log` captures this session in VS Code on `sample-08`.
It records the prompt requesting allergen detection for items such as peanuts, milk, gluten, and expiry dates.
It ends with the user invoking the commit builder command with the commit message `allergen detection`.
The committed changes in `5160d62` match the requested allergen and expiry detection screen and home screen wiring.

---

## [b12d25e] - 2026-12-31 15:18:27 IST

- **Progression**: `24fa33d` --> `a387132` --> `b12d25e`
- **Old Commit Hash**: `24fa33d`
- **New Commit Hash**: `b12d25e`
- **Timestamp (IST)**: `2026-12-31 15:18:27 IST`
- **Commit Message**: `ingredients reader`

### Progression Summary
Added `IngredientsReaderScreen` in `Source-Code/lib/screens/ingredients_reader_screen.dart` with a camera-style ingredients viewfinder frame.
Included a Scan & Read Ingredients action that reads sample grocery product ingredients lists and allergen warnings aloud via `VoiceReaderService`.
Added an editable Complete Ingredients List field, allergen warning card, and Read Full List / Stop / Clear controls.
Updated `Source-Code/lib/screens/home_screen.dart` and `Source-Code/lib/app.dart` to place Expiry Date and Ingredients side by side.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__15-02-45.log` captures this session in VS Code on `sample-08`.
It records the prompt asking for an ingredients reader that reads the complete ingredients list aloud in a clear voice.
It ends with the user invoking the commit builder command with the commit message `ingredients reader`.
The committed changes in `b12d25e` match the requested feature and navigation updates.

---

## [24fa33d] - 2026-12-31 15:14:06 IST

- **Progression**: `87de5c8` --> `535eb2e` --> `24fa33d`
- **Old Commit Hash**: `87de5c8`
- **New Commit Hash**: `24fa33d`
- **Timestamp (IST)**: `2026-12-31 15:14:06 IST`
- **Commit Message**: `expiry date scanner`

### Progression Summary
Added `ExpiryScannerScreen` in `Source-Code/lib/screens/expiry_scanner_screen.dart` with a camera-style expiry date viewfinder frame.
Included a Scan Expiry Date action that evaluates sample grocery items and announces whether each product is expired or within date via `VoiceReaderService`.
Added manual date input supporting `YYYY-MM-DD` and `DD/MM/YYYY` formats, plus Repeat Status and Stop controls.
Updated `Source-Code/lib/screens/home_screen.dart` and `Source-Code/lib/app.dart` to add and wire the Expiry Date Scanner button.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__15-02-45.log` captures this session in VS Code on `sample-08`.
It records the prompt asking for an expiry date scanner that announces whether a product is expired or still within its stated date.
It ends with the user invoking the commit builder command with the commit message `expiry date scanner`.
The committed changes in `24fa33d` match the requested feature and navigation updates.

---

## [87de5c8] - 2026-12-31 13:17:59 IST

- **Progression**: `6822879` --> `7f9c52f` --> `87de5c8`
- **Old Commit Hash**: `6822879`
- **New Commit Hash**: `87de5c8`
- **Timestamp (IST)**: `2026-12-31 13:17:59 IST`
- **Commit Message**: `price reader`

### Progression Summary
Added `PriceReaderScreen` in `Source-Code/lib/screens/price_reader_screen.dart` with a camera-style price tag viewfinder frame.
Included a Detect & Announce Price action that detects sample grocery prices and announces them via `VoiceReaderService`.
Added manual price tag input with regex extraction for `₹`, `Rs.`, and `$` amounts, plus Repeat Price and Stop controls.
Updated `Source-Code/lib/screens/home_screen.dart` and `Source-Code/lib/app.dart` to place Label OCR and Price Reader side by side.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__12-47-38.log` still ends at the earlier `homescreen` commit request.
No new keylogger lines were written for the price reader prompt or this commit in that log file.
The committed changes in `87de5c8` implement the requested price reader screen with voice announcement and home screen wiring.

---

## [6822879] - 2026-12-31 13:14:21 IST

- **Progression**: `7ed8e08` --> `86c5a8f` --> `6822879`
- **Old Commit Hash**: `7ed8e08`
- **New Commit Hash**: `6822879`
- **Timestamp (IST)**: `2026-12-31 13:14:21 IST`
- **Commit Message**: `voice reading`

### Progression Summary
Added `VoiceReaderService` in `Source-Code/lib/services/voice_reader_service.dart` to manage speech state, last spoken text, and speed (`0.5x`–`2.0x`).
Added `VoiceReaderScreen` in `Source-Code/lib/screens/voice_reader_screen.dart` with Quick Read cards for Product Name, Label & Ingredients, and Shopping Information.
Included a custom text input box, speech speed slider, Read Aloud button, and Stop control.
Updated `Source-Code/lib/screens/home_screen.dart` and `Source-Code/lib/app.dart` to wire the Voice Assistance button to `VoiceReaderScreen`.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__12-47-38.log` still ends at the earlier `homescreen` commit request.
No new keylogger lines were written for the voice reading prompt or this commit in that log file.
The committed changes in `6822879` implement the requested text-to-speech voice reading service, screen, and home screen wiring.

---

## [7ed8e08] - 2026-12-31 13:10:42 IST

- **Progression**: `8908128` --> `83d2661` --> `7ed8e08`
- **Old Commit Hash**: `8908128`
- **New Commit Hash**: `7ed8e08`
- **Timestamp (IST)**: `2026-12-31 13:10:42 IST`
- **Commit Message**: `text scanner`

### Progression Summary
Added a new `TextScannerScreen` in `Source-Code/lib/screens/text_scanner_screen.dart` with a camera-style label viewfinder frame.
Included a Scan Label (OCR) action that extracts sample grocery label details (ingredients, allergens, net weight, best-before date).
Added an editable Recognized Label Text field with Read Aloud toggle and Clear controls.
Updated `Source-Code/lib/screens/home_screen.dart` and `Source-Code/lib/app.dart` to add and wire the Scan Label (OCR) button.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__12-47-38.log` still ends at the earlier `homescreen` commit request.
No new keylogger lines were written for the text scanner prompt or this commit in that log file.
The committed changes in `7ed8e08` implement the requested OCR text scanner screen and home screen navigation.

---

## [8908128] - 2026-12-31 13:05:51 IST

- **Progression**: `9185b0d` --> `6d49918` --> `8908128`
- **Old Commit Hash**: `9185b0d`
- **New Commit Hash**: `8908128`
- **Timestamp (IST)**: `2026-12-31 13:05:51 IST`
- **Commit Message**: `barcode scanner`

### Progression Summary
Added a new `BarcodeScannerScreen` in `Source-Code/lib/screens/barcode_scanner_screen.dart` with a camera-style viewfinder frame.
Included a Scan Grocery Barcode action, manual barcode entry, and an offline grocery product catalog for instant product lookup.
Displayed identified product details (name, brand, category, unit, price, barcode) with a Scan Another reset button.
Updated `Source-Code/lib/app.dart` so tapping Scan Product on `HomeScreen` navigates directly to `BarcodeScannerScreen`.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__12-47-38.log` still ends at the earlier `homescreen` commit request.
No new keylogger lines were written for the barcode scanner prompt or this commit in that log file.
The committed changes in `8908128` implement the requested barcode scanner screen and home screen navigation.

---

## [9185b0d] - 2026-12-31 12:53:28 IST

- **Progression**: `81db03d` --> `9185b0d`
- **Old Commit Hash**: `81db03d`
- **New Commit Hash**: `9185b0d`
- **Timestamp (IST)**: `2026-12-31 12:53:28 IST`
- **Commit Message**: `homescreen`

### Progression Summary
Added a new ShopSight home screen in `Source-Code/lib/screens/home_screen.dart` with a clean, accessible layout.
Included a large, prominent Scan Product button with a scanner icon and SnackBar feedback.
Added a Voice Assistance toggle button that switches between idle and listening states with clear status text.
Updated `Source-Code/lib/app.dart` to use `HomeScreen` as the first tab and set the app title to `ShopSight`.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__12-47-38.log` records this session in VS Code on `sample-08`.
It shows the user registering the commit builder skill and typing the prompt to create a simple ShopSight home screen.
The prompt specifically requested a large scan product button and voice assistance, matching the changes in `9185b0d`.
It ends with the user invoking the commit builder command with the commit message `homescreen`.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
