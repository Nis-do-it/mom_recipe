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

| Home | Meal list | Meal detail |
| --- | --- | --- |
| ![Home](screenshots/home.png) | ![Meal list](screenshots/list.png) | ![Meal detail](screenshots/detail.png) |

| Search | Favorites | Dark mode |
| --- | --- | --- |
| ![Search](screenshots/search.png) | ![Favorites](screenshots/favorites.png) | ![Dark mode](screenshots/dark.png) |

| About |
| --- |
| ![About](screenshots/about.png) |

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

## Flutter version

Built with Flutter 3.47.4 (Dart 3.47.4).

## Credits

Recipe data and images are provided by [TheMealDB](https://www.themealdb.com).