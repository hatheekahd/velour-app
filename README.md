# VELOUR – Flutter App

> *Style that speaks for itself*

A complete Flutter e-commerce app built from the VELOUR Figma designs.

---

## Screens Included

| Screen | File |
|---|---|
| Splash | `lib/screens/splash_screen.dart` |
| Welcome | `lib/screens/welcome_screen.dart` |
| Sign In | `lib/screens/signin_screen.dart` |
| Register | `lib/screens/register_screen.dart` |
| Home / Products | `lib/screens/products_screen.dart` |
| Product Detail | `lib/screens/product_detail_screen.dart` |
| Search | `lib/screens/search_screen.dart` |
| Cart | `lib/screens/cart_screen.dart` |
| Checkout / Payment | `lib/screens/checkout_screen.dart` |
| Profile | `lib/screens/profile_screen.dart` |
| Settings | `lib/screens/settings_screen.dart` |

---

## Colour Palette

| Name | Hex |
|---|---|
| Primary Red | `#E8333A` |
| Dark Brown | `#2C1A0E` |
| Light Grey | `#F5F5F5` |
| Price Red | `#E8333A` |
| Star Gold | `#FFB800` |

---

## Getting Started

### 1. Prerequisites
- Flutter SDK ≥ 3.0.0  
- Dart ≥ 3.0.0  
- Android Studio / VS Code with Flutter plugin

### 2. Install dependencies
```bash
flutter pub get
```

### 3. Run the app
```bash
flutter run
```

### 4. Build APK
```bash
flutter build apk --release
```

---

## Project Structure

```
lib/
├── main.dart                  # App entry point
├── theme/
│   └── app_theme.dart         # Colors & ThemeData
├── models/
│   └── product.dart           # Product & CartItem models
└── screens/
    ├── splash_screen.dart
    ├── welcome_screen.dart
    ├── signin_screen.dart
    ├── register_screen.dart
    ├── home_screen.dart        # Bottom nav controller
    ├── products_screen.dart
    ├── product_detail_screen.dart
    ├── search_screen.dart
    ├── cart_screen.dart
    ├── checkout_screen.dart
    ├── profile_screen.dart
    └── settings_screen.dart
```

---

## Dependencies

```yaml
google_fonts: ^6.1.0    # Playfair Display + Inter fonts
cupertino_icons: ^1.0.6 # iOS-style icons
```

---

## Notes
- Product images are loaded from Unsplash (requires internet).
- Cart state is managed at `HomeScreen` level and passed down via callbacks.
- To connect a real backend, replace `sampleProducts` in `models/product.dart`.
"# velour-app" 
