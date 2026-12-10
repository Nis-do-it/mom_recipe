# Mom Recipe

A Flutter recipe app for browsing meals by category or country, searching recipes, reading full instructions and saving favorites on the device. Recipe data comes from the free [TheMealDB API](https://www.themealdb.com/api.php).

Final project for **Mobile App Design (2026-2)**.

## Student information

- **Name:** Budhathoki Nisha
- **Student ID:** 2024991035
- **University:** Kyungsung University
- **Major:** IT Engineering
- **Email:** nistech234@gmail.com
- **GitHub:** [Nis-do-it](https://github.com/Nis-do-it)

## Screenshots

### Main Screens

| Home | Meal List | Meal Detail |
|:---:|:---:|:---:|
| ![Home](screenshots/home.png) | ![Meal List](screenshots/list.png) | ![Meal Detail](screenshots/detail.png) |

### Other Screens

| Search | Favorites | Dark Mode |
|:---:|:---:|:---:|
| ![Search](screenshots/search.png) | ![Favorites](screenshots/favorites.png) | ![Dark Mode](screenshots/dark.png) |

### About Screen

![About](screenshots/about.png)

## Features

### Required
- Home screen with a grid of meal categories
- Meal list for each category
- Meal detail screen with image, ingredients and instructions
- Search by meal name, with a "no meals found" message
- Favorites saved on the device with `shared_preferences`
- Bottom navigation bar (Home, Search, Favorites)
- Loading indicators and error messages with a Retry button
- About screen with name, student ID, photo and details

### Extra
- Random meal button
- Filter meals by country
- Dark mode (remembered after restart)
- Video button: opens the recipe's YouTube video, or a YouTube search when the API has none
- Pull-to-refresh on Home and the meal lists
- Hero image animation between screens
- Swipe to delete a favorite, with an Undo button
- Favorites count badge on the navigation bar
- Ingredient pictures
- Search as you type

## Tech stack

- Flutter and Dart (Material 3)
- `http` for the API requests
- `shared_preferences` for saving favorites and the dark mode setting
- `url_launcher` for opening links
- API: [TheMealDB](https://www.themealdb.com/api.php)

## API endpoints used

All requests go to `https://www.themealdb.com/api/json/v1/1/`

| Purpose | Endpoint |
| --- | --- |
| All categories | `categories.php` |
| Meals in a category | `filter.php?c=Seafood` |
| Meals from a country | `filter.php?a=Italian` |
| List of countries | `list.php?a=list` |
| Full recipe by id | `lookup.php?i=52772` |
| Search by name | `search.php?s=chicken` |
| Random meal | `random.php` |

## Project structure

```
lib/
  main.dart             app start and theme setup
  constants.dart        app name, student details, colors
  theme.dart            light and dark themes
  models/               Category, Meal, Ingredient
  services/             MealApi, FavoritesStorage, SettingsStorage
  screens/              root, home, meal list, meal detail,
                        search, favorites, about
  widgets/              MealCard, NetImage, LoadableView,
                        loading / error / empty views
test/
  meal_model_test.dart  unit tests for the Meal model
screenshots/            images used in this README
assets/images/          profile photo
```
## How it works

1. **Models** (`Meal`, `Category`, `Ingredient`) turn the API's JSON into Dart objects. The API gives 20 separate ingredient fields, so the model loops through them and keeps only the filled ones.
2. **MealApi** is the only file that makes network calls. It adds a 15-second timeout and turns every error into a readable message.
3. **LoadableView** shows a loading spinner, an error message with a Retry button, or the data. Home and the meal lists use it, and it provides pull-to-refresh.
4. **FavoritesStorage** keeps favorites in memory and saves them with `shared_preferences`. The heart icons, the Favorites tab and the badge rebuild automatically when it changes.
5. Category lists only return a meal's name and picture, so the detail screen calls `lookup.php` to get the ingredients and instructions.

## How to run

1. Install [Flutter](https://docs.flutter.dev/get-started/install) and check it with `flutter doctor`.
2. Clone the repository:
   ```
   git clone https://github.com/Nis-do-it/mom_recipe.git
   cd mom_recipe
   ```
3. Download the packages:
   ```
   flutter pub get
   ```
4. Start an emulator (or use Chrome) and run:
   ```
   flutter run
   ```

An internet connection is required because the recipes come from the API.

## Testing

Unit tests for the `Meal` model are in `test/meal_model_test.dart`. They check:
- empty ingredients are removed
- missing fields do not crash the app
- a meal can be saved to JSON and read back

Run them with:

```
flutter test
```

## Flutter version

Built with Flutter 3.47.4 (Dart 3.47.4).

## Credits

Recipe data and images are provided by [TheMealDB](https://www.themealdb.com).