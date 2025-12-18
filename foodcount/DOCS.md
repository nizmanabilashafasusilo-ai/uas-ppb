Project: FoodCount — Function & File Reference

Overview
--------
This document summarizes the purpose and public functions/classes in the main source files under `lib/`. It is intended for quick onboarding, maintenance and to point out platform-specific behavior.

Usage
-----
Open the app and navigate Home -> Add -> Detail -> Stats to exercise the major flows. On web, persistence uses `localStorage` and images are stored as data-URIs; on mobile, SQFlite and file paths are used.

Files and Functions
-------------------

**lib/main.dart**
- `main()`
  - Initializes Flutter bindings, creates `NutritionService` and `FoodProvider`, triggers `provider.init()` (non-blocking) and runs the app.
  - Side effects: starts loading nutrition DB and fetching stored foods.
- `MyApp` (StatelessWidget)
  - Builds `MaterialApp` and wraps `FoodProvider` using `ChangeNotifierProvider`.
  - Theme-related configuration (primary swatch, AppBar/ElevatedButton/FAB colors).

**lib/models/food.dart**
- `class Food`
  - Fields: `id, name, category, note, imagePath, rating, date, calories, carbs, protein, fat`.
  - `toMap()` -> Map<String, dynamic>
    - Serializes `Food` for DB or JSON storage (note: `date` saved as ISO string).
  - `static fromMap(Map)` -> Food
    - Builds `Food` from DB/JSON row; parses `date` and casts numerics to `double`.

**lib/services/db_service.dart**
- Conditional export: picks `db_service_io.dart` for native platforms or `db_service_web.dart` for web.

**lib/services/db_service_io.dart** (native)
- `class DBService` (singleton)
  - `_initDb()`
    - Creates/opens SQLite DB `food_journey.db` and creates the `foods` table.
  - `insertFood(Food)` -> Future<int>
    - Inserts a food record; returns inserted row id.
  - `getAllFoods()` -> Future<List<Food>>
    - Reads all foods ordered by `date DESC` and maps to `Food` objects.
  - `updateFood(Food)` / `deleteFood(int)`
    - Update and delete helpers based on `id`.

**lib/services/db_service_web.dart** (web)
- `class DBService` (singleton) — localStorage-backed
  - `_storageKey` — key used in `window.localStorage`.
  - `_readFromStorage()` -> String? 
    - Returns raw JSON string or null; catches read errors.
  - `_writeToStorage(List<Food>)` -> void
    - Encodes entries into JSON and writes to `localStorage`.
  - `getAllFoods()` -> Future<List<Food>>
    - Parses storage JSON and returns `List<Food>`; returns [] on parse error.
  - `insertFood(Food)` -> Future<int>
    - Assigns a next id and inserts at head of list, stores JSON, returns id.
  - `updateFood(Food)` & `deleteFood(int)`
    - Modify in-memory list then re-write storage.
  - Notes: contains `print` debugging statements for tracing read/write operations.

**lib/services/nutrition_service.dart**
- `class NutritionService`
  - `_db` : in-memory list of nutrition entries loaded from `assets/nutrition_db.json`.
  - `Future<void> loadDb()`
    - Loads JSON asset into `_db`.
  - `Map<String,dynamic>? findByName(String)`
    - Case-insensitive exact name match.
  - `Map<String,dynamic>? fuzzySearch(String)`
    - Returns first DB entry containing `query` in the name (case-insensitive).
  - `Map<String,dynamic>? findByCategory(String)`
    - Case-insensitive category match.
  - `defaultNutrition()`
    - Returns fallback nutrition values when no matches are found.

**lib/providers/food_provider.dart**
- `class FoodProvider extends ChangeNotifier`
  - Fields: `_db` (DBService), `nutritionService`, `foods` list.
  - `Future<void> init()`
    - Loads nutrition DB and fetches stored foods. Called at app start.
  - `Future<void> fetchAll()`
    - Reads from `_db.getAllFoods()` with error swallowing for unsupported platforms; populates `foods` and `notifyListeners()`.
  - `Future<void> addFood(Food)`, `updateFood(Food)`, `deleteFood(int)`
    - Perform DB operation then refresh via `fetchAll()`.
  - `Map<String,dynamic> estimateNutrition({String? name, String? category})`
    - Heuristic: exact name match -> fuzzy name -> category -> default.

**lib/utils/helpers.dart**
- `formatDate(DateTime)`
  - Returns `yyyy-MM-dd HH:mm` formatted string.
- `round2(double)`
  - Returns a double rounded to 2 decimal places.

**lib/utils/platform_file.dart` + implementations**
- Conditional export to pick the correct `makeFile` implementation.
- `platform_file_io.dart`:
  - `File? makeFile(String path)` -> returns a `File` for native platforms.
- `platform_file_web.dart`:
  - `makeFile(String)` -> returns `null` (stub for web).
  - Purpose: avoid using `dart:io` on web while allowing shared code to call `makeFile`.

**lib/widgets/food_card.dart**
- `class FoodCard extends StatelessWidget`
  - Visual card used in `HomeScreen` list.
  - Thumbnail logic:
    - If `imagePath` starts with `data:` -> base64 decode -> `Image.memory`.
    - Else if native and file exists -> `Image.file`.
    - Else show colored box with first letter of name.
  - Displays: name, category, formatted date, calories & rating.
  - Uses theme text styles and color scheme.

**lib/screens/home_screen.dart**
- `class HomeScreen` (Stateful)
  - State: `search` string used to filter by name.
  - Uses `Provider` to read `FoodProvider.foods`.
  - UI sections:
    - AppBar with Stats button.
    - Gradient background + summary stat cards (Entries, Calories, Avg).
    - Search field.
    - `ListView` of `FoodCard` entries. Pull-to-refresh triggers `provider.fetchAll()`.

**lib/screens/add_food_screen.dart**
- `class AddFoodScreen` (Stateful)
  - Purpose: create or edit `Food` entries.
  - Key fields & controllers: `_nameCtrl`, `_noteCtrl`, `category`, `rating`, `imagePath`, `imageBytes`, `_useContain`, `date`.
  - `initState()` — if `editing` provided, populate fields.
  - `pickImage(ImageSource)`
    - Picks image via `image_picker`, reads bytes.
    - Attempts to compute aspect ratio via `ui.instantiateImageCodec`.
    - Web: store data-URI and call `guessCategoryFromBytes(bytes)`.
    - Native: store file path and call `guessCategoryFromImage(path)`.
  - `guessCategoryFromBytes(bytes)` / `guessCategoryFromImage(path)`
    - Uses `palette_generator` to extract dominant color and heuristically infer category.
  - `_buildImageWidget()`
    - Renders the preview image; if none, shows a placeholder.
    - Provides overlay toggle to switch between `BoxFit.contain` (show whole image) and `BoxFit.cover` (crop) on the preview.
  - Responsive layouts:
    - Mobile (width < 800): image on top, form below.
    - Desktop: side-by-side form and image (height computed to fit viewport).
  - `_buildFormFields()` contains the form inputs and buttons.
  - `doEstimateAndSave()` validates, obtains estimated nutrition, creates `Food` object and calls provider `addFood` / `updateFood` then pops navigation.
  - Notes: uses `makeFile` abstraction when extracting palette from a path on native.

**lib/screens/detail_screen.dart**
- `class DetailScreen` (Stateless)
  - Receives `Food food` and shows full details.
  - `_buildImageWidget()` : same data-uri / file / fallback handling as `FoodCard` and Add screen preview.
  - AppBar actions: edit opens `AddFoodScreen(editing: food)`, delete asks confirmation then calls `provider.deleteFood(id)`.
  - UI: responsive (mobile vs desktop) inside shared gradient + Card wrapper; info section shows nutrition chips and note.

**lib/screens/stats_screen.dart**
- `class StatsScreen` (Stateless)
  - `_groupByCategory(List<Food>)` : returns `Map<String,double>` total calories per category.
  - `_getCategoryColor(int)` : deterministic color list by index.
  - `build()` : computes totals and average rating; builds:
    - Summary stat cards (Entries, Calories, Avg Rating).
    - `BarChart` for "Calories per Category" — uses computed `chartMax` for `maxY`, dashed light grid lines, integer left axis ticks and constrained bottom labels (FittedBox) so long category names don't overflow.
    - Total Nutrition card that lists protein/carbs/fat rows.

Developer Notes / Known Warnings
--------------------------------
- Many `flutter analyze` messages in the project are informational (`prefer_const_constructors`, deprecations around `withOpacity` vs `withValues`, `avoid_print` for debug prints). None are fatal compile errors.
- Web specifics:
  - Image storage uses data-URIs in `imagePath` — convenient but increases localStorage size if many images are stored.
  - `db_service_web.dart` uses `dart:html` and `window.localStorage` (works in Flutter Web but shows analyzer hints about web-only libs). Consider moving web logic into a small plugin or abstracting I/O further for testability.
- Platform conditional exports:
  - `db_service.dart` and `platform_file.dart` use conditional exports; keep these as the single source of platform branching.

Suggestions / Next steps
-----------------------
- Remove debug `print` statements from `db_service_web.dart` and `providers/food_provider.dart` or guard them behind a debug flag.
- Address `withOpacity` deprecation by using `Color.withValues(...)` where needed (small refactor).
- If localStorage image bloat becomes an issue on web, switch to IndexedDB or a remote storage option.

If you want, I can:
- Generate this as a `DOCS.md` file in the repository (I will),
- Expand further per-function to include example inputs/outputs and line ranges,
- Or produce a diagram (Mermaid) showing module relationships.

---
Generated automatically on request.
