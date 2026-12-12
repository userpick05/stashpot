# Changelog

All notable changes to Stashpot. Versions track `kAppVersion` in
`lib/core/app_version.dart`.

## v1.19.0

### Changed
- **"Running low?" now opens the Add card, filled in.** Picking a Stash List
  item (or typing something new) opens the same Add sheet the shopping list
  uses, with everything prefilled, so you can check the store, unit, food type
  and amount before it goes on the list.
- **"Running low?" searches your shopping list too.** Matches already on the
  list appear first under **Already on your shopping list** (tap one to edit
  it), and Stash List items that are already on the list wear an **On list**
  badge, so you see duplicates before adding, not after.
- **Fruit and Vegetable are now one food type: Produce.** Existing fruit and
  vegetable items show and group as Produce automatically; name auto-detect
  and photo identify pick Produce too.

## v1.18.0

### Added
- **Archive list.** Keep item cards for things you're out of without deleting
  them: archive an item from the Stash List (⋮ menu) and it drops out of your
  stock, then shows up in **Archived items** (archive icon, top of the Stash
  List) and as **Add from archive** when building the shopping list. Restore one
  to bring it back.
- **Type your own units.** The unit field is now typable — enter "dozen" (or
  anything) and it's remembered as a quick-pick next time, alongside the common
  units.

### Changed
- **Searching the Stash List for something you don't have** now offers an
  **Add "<what you searched>"** button that opens the add screen with the name
  already filled in.
- **Moving an item to the shopping list no longer caps at how many you have** —
  you can put more on the list than is currently in stock.

### Fixed
- **Quantity fields now select their contents when you tap them**, so typing a
  new number replaces the old one instead of inserting (1 → type 4 → 4, not 14).

## v1.17.0

### Added
- **Recipe tags + filtering.** Recipes can now be tagged by type and by main
  food (Dinner, Dessert, Chicken, Pasta…), and you can add your own custom tags
  (rename/remove them in Settings → Recipe tags, just like food types). The
  recipes list gets a search box and a row of tag chips to filter by, and tags
  show on each recipe. **New recipes are auto-tagged from their name** (e.g.
  "Grilled Chicken Salad" → Chicken, Salad) so they're filed with no extra work;
  you can always adjust the tags from the recipe screen or while writing one.
  Tags follow the app's language.

## v1.16.2

### Fixed
- **Tapping the home-screen widget showed "Page Not Found."** The widget opens
  the app with an internal link, and Flutter was handing that link to the app's
  router instead of letting the widget handler open the shopping add sheet.
  Disabled that automatic link-routing so a widget tap now lands on the shopping
  list with the add sheet open, as intended.

## v1.16.1

### Fixed
- **v1.16.0 crashed on launch for everyone.** Adding the home-screen widget
  pulled in Android's WorkManager, and the release build's code shrinker (R8)
  renamed a class WorkManager loads by name at startup, so the app died
  instantly on open. Disabled the shrinker for release builds to fix it; the
  widget and everything else are unchanged.

## v1.16.0

### Added
- **Home-screen quick-add widget (Android).** Add a Stashpot widget to your
  phone's home screen to see how many items are still left to buy and jump
  straight into adding a new one. Tapping the widget opens the app right at the
  shopping list with the add sheet already open. The widget's text follows the
  app's language, so Frank sees it in 繁體中文.

## v1.15.0

### Changed
- **The "already in your pantry?" popup is now interactive.** Tap one of the
  listed items to add THAT existing item to the shopping list instead of what
  you typed — so a quick "chicken" can become the "Chicken Breast" you already
  have. Or add what you typed / cancel, as before.
- **Swipe-to-delete needs a firmer swipe.** The left-swipe now travels further
  before it deletes, so a swipe-up that drifts sideways won't remove an item by
  accident. (An Undo still appears either way.)

### Fixed
- **Smarter "similar item" matching.** It no longer matches on throwaway words
  like "multi", "max" or "value" — e.g. "Mucinex Multi-Symptom" no longer flags
  "Multi Seed". It keys on the actual product now.

## v1.14.0

### Added
- **Manage your custom food types.** Settings now has a "Food types" screen
  (next to "Storage locations") where you can rename or delete the food types
  you've created. Renaming updates every item using that type, on both the
  Stash List and the shopping list.

## v1.13.0

### Changed
- **The "Pantry" tab is now "Stash List."** Same list, new name that suits the
  app. (The "Pantry" *storage location* is unchanged — items can still live in
  the Fridge / Freezer / Pantry / Other.)
- **Shopping list groups by food type within each store.** Sorted by store
  first, then clustered by food type with small headers, so when you're in one
  area of the store you can focus on just those items.

### Added
- **Your own food types.** Beyond the built-in categories, you can add custom
  food types (e.g. "Pet", "Baby", "Spices") from the food-type dropdown when
  adding or editing an item — shared across your household, like custom
  locations. They group in the Stash List and sort the shopping list the same
  as the built-ins.

## v1.12.0

### Changed
- **A shopping item and a pantry item are now the same "card."** Editing a
  shopping-list item shows the same options as a pantry item — category,
  location, expiry date, unit — all optional. And moving a card between the
  shopping list and the pantry (using the buttons you already have) now carries
  everything with it: nothing is dropped or changed. This fixes the long-standing
  "notes/details get lost when moving between lists" problem at its root.
- The checked-off box stays a shopping-list thing; the expiry date is available
  on both sides and you can just ignore it when it doesn't apply.

### Notes
- Photos travel with an item between the lists, so nothing is lost — but
  attaching a *new* photo to a shopping-only item isn't in yet (waiting on cloud
  storage). The camera button on the shopping sheet still identifies an item
  (fills in the name), it doesn't save a picture.

## v1.11.0

### Added
- **"Already in your pantry?" check.** When you add something to the shopping
  list, if you already have it in the pantry you'll get a quick heads-up so you
  don't buy it twice — and it flags *similar* items too, so typing "chicken"
  shows you both "chicken breast" and "chicken broth" to judge for yourself.
  You can always add anyway.

### Changed
- **New items now default to "Other"** instead of "Pantry", so freshly added
  things don't all pile into the Pantry location. (Existing items are untouched.)

## v1.10.1

### Fixed
- **Shopping items with a "/" in the name now save.** Typing something like
  "sourdough/Italian bread" silently failed — the slash isn't allowed in the
  internal key we use to remember items for quick re-ordering, and the error
  made a successful add look like it didn't take. Slashes and other symbols
  work now, and a hiccup in that re-order list can no longer block adding an
  item at all.

### Changed
- **Planner view switcher is now a dropdown.** The Month / 2 weeks / Week button
  used to show the view you'd switch *to*, not the one you were on, which kept
  reading as broken. It's now a labelled "Month ▾" dropdown that shows the
  current view and lets you pick another.
- A little breathing room under the planner calendar, which sat flush against
  the bottom edge.

## v1.10.0

### Added
- **Add items from a screenshot of another shopping app.** Screenshot your cart or
  order in Meijer, Instacart, Walmart — whatever you use — and Stashpot reads the
  products off it. Pick up to 5 screenshots at once, so a list longer than one
  screen still works: overlapping scroll positions are recognised as the same
  list rather than counted twice.
- **A review step before anything is saved.** Every row can be unchecked, edited,
  or sent somewhere different. A Shopping/Pantry switch at the top sets them all,
  and any single row can be flipped — so an order where you got most things
  (→ pantry) but two were out of stock (→ shopping list) takes one pass.
- **Store control.** The store is recognised where the screenshot shows it, and
  fills in on every imported row — and you can change it. A **Set store /
  Change** control in the header sets the store for the whole list, and the edit
  sheet on any single row sets that one item's store (or clears it, or puts it
  back to following the list). Pick from your saved stores or type a new one;
  new ones get added to your store list so grouping stays tidy.
- Rows worth a second look are flagged: **already in your pantry** (with the
  arithmetic, "have 2 → 4"), **quantity cut off by the screenshot edge**, and
  **read twice**. Those rows start unchecked, because a silently doubled quantity
  is the hardest thing to notice and undo.
- Imported items land somewhere sensible — frozen in the freezer, dairy and meat
  in the fridge — instead of everything piling into one location.
- One Undo reverses the whole import, including quantities that were merged into
  items you already had.
- Everything is translated, so this works in 繁體中文 too, and item names come
  back in whatever language the app is set to.

### Notes
Anything read from a screenshot is labelled as AI-read on the review screen —
worth a glance at the names and quantities before adding. Screenshots are sent to
Google to be read, the same as the existing photo identification.

## v1.9.1

### Fixed
- **Imported recipes stayed in the original language.** Sites that publish all
  their instructions as one run-on string (xiachufang and others) parsed as a
  single step; the translator then split it into proper steps, and a strict
  "step counts must match" check threw the whole translation away. The recipe
  came back fully untranslated with nothing to explain why.
- Run-on numbered instructions are now split into real steps, so those recipes
  read as a numbered list instead of one wall of text — translated or not.
- Recipe text cached by an older build is re-read instead of being trusted
  forever, so a recipe that came out wrong before fixes itself on next open.

## v1.9.0

### Added
- **Recipe import now translates.** Paste a recipe link in any language and read it
  in yours. A Chinese recipe imported with the app in English comes back in English
  (and vice versa), so the ingredients cross-check against your pantry properly
  instead of showing "Have 0/N".
- **Recipes from sites with no structured data.** Many Chinese recipe sites publish
  no machine-readable recipe data, so importing them used to dead-end at "couldn't
  read a recipe from this page". The app can now read the page itself.
- Anything read or translated by AI is labelled as such, since machine translation
  gets quantities wrong often enough to be worth checking.

### Changed
- **Saved link recipes now store their text.** Reopening one is instant, works
  offline, and no longer re-fetches (or re-translates) the page every single time.
  If a housemate saved it in the other language, it re-reads it in yours.
- The recipe screen says what it's waiting on instead of showing a bare spinner.

### Fixed
- Recipe pages that don't declare their character set are no longer read as
  gibberish — this affected most Chinese recipe sites.
- Opening a recipe no longer flashes the "couldn't read a recipe" card for a frame
  before the spinner appears.
- Retry on a failed recipe import actually retries instead of replaying the same
  cached failure.

## v1.8.0

### Added
- **Traditional Chinese (繁體中文).** The whole app is now translated — 332 strings
  across every screen. It follows your phone's language automatically, and there's
  a new **Settings → Language** picker (System default / English / 繁體中文).
- **Chinese product scanning.** Photo identification now answers in your language,
  so photographing Chinese packaging gives you a Chinese item name (with Taiwan
  store hints instead of US ones). Barcode lookups ask for Chinese product names.
- **Barcode misses no longer dead-end.** When a barcode isn't in the product
  database — common for local and imported products — the app offers to identify
  it from a photo instead.
- Item categories are now auto-guessed from Chinese names too, so items moved from
  the shopping list land in the right category instead of "Other".

### Notes
- Nothing stored changed: categories, locations, units and meal types keep their
  existing values, so all existing pantry and planner data works untouched and
  English is unaffected.
- Recipe *content* from the recipe search remains English.

## v1.7.0

### Added
- **Move / swap meals on the planner.** Every planned meal now has a "move to
  another day" button. Pick a new day and the meal moves there; if that day
  already has a meal of the same type (e.g. Dinner), the two swap places instead
  of one overwriting the other.
- **Meal roulette (auto-fill).** A dice button on the planner auto-fills the next
  N days with a random assortment drawn from meals you've planned before. Pick how
  many days and which meals to fill (Breakfast / Lunch / Dinner, any combination).
  It only fills EMPTY slots so it never clobbers a meal you set on purpose, and you
  preview the picks and can re-roll before adding them to the plan.

## v1.6.0

### Added
- **Move part of a pantry item to the shopping list.** When you use a pantry
  item's "⋮" menu → "Remove from pantry & add to shopping list", you now get a
  "How many to move?" stepper. Move only some of it (e.g. 2 of your 4 dozen
  eggs) and the rest stays in the pantry; move the full amount and it behaves
  exactly like before. Undo restores both the pantry item and removes the
  shopping-list entry.

## v1.5.3

### Changed
- **New app icon** — the StashPot grocery-bag logo now shows on your home screen
  (replacing the generic Flutter icon), including an Android adaptive icon.

## v1.5.2

### Added
- **"Running low?" now handles items not yet in your pantry.** Search for
  something that doesn't match any pantry item and an "Add to shopping list"
  button appears so you can add it fresh.
- **Duplicate check on Running low adds.** If the item you're adding is
  already on the shopping list, you're asked to skip it or add it anyway.

## v1.5.1

### Fixed
- **Shopping-list photo can now use the gallery.** The "take a photo to identify"
  option on the shopping list now offers **camera *or* gallery** (like the
  pantry) — so you can add an item from a saved screenshot of something you want
  to shop for.
- **Notes no longer drop going pantry → shopping.** Adding a pantry item to the
  shopping list now carries its note (e.g. size/quantity) over, matching the
  shopping → pantry direction.

## v1.5.0

### Fixed
- **Same-name items with different sizes stay separate.** When moving a checked
  item from the shopping list to the pantry, its note (where a size like "1 gal"
  or "24-pack" lives) is now carried over, the pantry shows that note, and the
  duplicate check compares name **and** note — so two sizes of the same product
  no longer get merged into one.

### Added
- **Take a photo to add to the shopping list.** The shopping-list add sheet now
  has the same "snap a photo → identify → prefill" option as the pantry (it even
  drops the detected size/variety into the note).

## v1.4.0

### Added
- **Group the pantry by store** — a new option in the Pantry "Group by" menu.
  Splits your pantry into sections by the store each item is bought at (with an
  "Other / no store" catch-all), so you can check what you've got before a
  particular shopping trip. Pantry search now matches store names too.

## v1.3.1

### Fixed
- **Barcode scanning works on all devices again.** The live camera preview
  crashed inside the camera engine on some phones (Pixel 10 / Android 16). The
  scanner now snaps one full-resolution photo and decodes that instead, which
  never starts the crashing preview. "Enter manually" (which uses the same
  Open Food Facts lookup) remains as a fallback.

## v1.3.0

### Added
- **Tap-to-edit quantities** — pantry quantities now show as a "×N" pill (the
  same style as the shopping list); tap it for a quick +/- editor instead of
  opening the whole item.

### Changed
- **Barcode scanning is back to a live camera preview** (mobile_scanner) —
  point at a barcode and it reads instantly, instead of the unreliable
  take-a-photo approach. Includes an "Enter manually" fallback and a friendly
  message if the camera can't start.

## v1.2.0

### Added
- **Custom pantry locations** — create your own storage locations (e.g. "Garage
  shelf") right from the item's Location picker, or manage them (rename/delete)
  in Settings → Pantry locations. They join Fridge/Freezer/Pantry/Other in the
  picker and in pantry grouping. Existing items keep their current location.
- **Remove from pantry & add to shopping** — a second action on each pantry
  item's ⋮ menu that moves it to the shopping list in one step.
- **Duplicate handling when moving shopped items to the pantry** — if an item is
  already in the pantry, you're asked per item whether to **skip** it or **add
  its quantity** to the existing one.

### Changed
- Recipe ingredients now show a **filled/solid cart icon** once they're on the
  shopping list, so it's obvious what you've already added.

## v1.1.1

### Fixed
- The "Added … to shopping list" snackbar from the Home **Running low?** flow
  no longer lingers/sticks on screen. The sheet now closes *before* the snackbar
  is shown (showing it first, then popping the sheet, left it stuck).

### Changed
- Bumped Android `versionCode` to 2 so this installs over v1.1.0 (sideloaded
  updates require an increasing version code).

## v1.1.0

### Added
- **Pantry search** — search field on the Pantry screen filters items by name,
  location, or category as you type.
- **Move to shopping list** — each pantry item now has a "⋮" menu with
  *Add to shopping list* (carries name, quantity, and store).
- **"Running low?" on Home** — a Home card opens a quick search of the pantry;
  tap an item to send it straight to the shopping list.
- **OTA self-update scaffolding** — release signing key, in-app update check
  against a GitHub-hosted `version.json`, download + system-installer handoff.
  *Inactive until the GitHub repo/release URL is wired in.*

### Notes
- Release builds are now signed with a stable `CN=Stashpot` key (not the debug
  key) so future OTA updates can install over each other. The first release
  install requires a one-time uninstall/reinstall (Firebase data is safe).

## v1.0.0
- Baseline: auth + shared households, pantry inventory (add/edit/scan/photo,
  expiry tracking, group by location/category), shopping list (store grouping,
  reorder, move checked → pantry), recipes (find/import/manual, add ingredients
  to list, ratings), meal planner, home dashboard, settings.
