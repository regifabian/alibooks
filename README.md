<div align="center">

<img src="alibooks/icon/logo.webp" alt="Ali Books logo" width="110"/>

# 📚 Ali Books — Mobile App

**A simple, friendly bookstore app for Android.**
Browse books, save your favourites, and order them in just a few taps.

### [⬇️ Download the latest APK](https://github.com/regifabian/alibooks/releases/latest/download/Ali-Books.apk)

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Supabase](https://img.shields.io/badge/Supabase-3ECF8E?style=for-the-badge&logo=supabase&logoColor=white)
![Android](https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=white)

</div>

---

## ✨ What is Ali Books?

Ali Books is the **customer app** of the Ali Books project. Customers use it to find books, put them in a cart, and pay for their order in the app through **Midtrans**.

The Ali Books project has three parts:

| Part | What it does |
|---|---|
| 📱 **alibooks** *(this repo)* | The Android app for customers |
| 🛠️ **alibooks-admin** | The web dashboard where the store manages books, orders and customers |
| 🌐 **alibooks-landingpage** | The website where people learn about the app and download it |

All three share **one Supabase database**, so a book added in the admin panel shows up in the app right away.

---

## 🎯 Features

| | Feature | Description |
|---|---|---|
| 🔐 | **Sign up & sign in** | Create an account with email and username |
| 🔎 | **Catalog & search** | Browse all books, filter by category, or search by title and author |
| ❤️ | **Wishlist** | Save books you like with one tap |
| 🛒 | **Cart** | Add several books, change quantities, see the total with shipping |
| 💳 | **Pay in the app** | Pay through Midtrans with QRIS, e-wallet or virtual account. The order status updates automatically |
| 📍 | **Addresses** | Save several shipping addresses and pick a default one |
| 🧾 | **Order history** | Track each order (waiting for payment, processing, completed, cancelled, expired) and cancel it before it is paid |
| 👤 | **Editable profile** | Change your photo, username, email and password |
| 👆 | **Smooth navigation** | Switch tabs with the navbar or simply swipe left and right |

---

## 🧭 How it works

```
 Download APK ──► Create account ──► Add address ──► Pick books ──► Checkout ──► Pay with Midtrans
```

> 💡 An account needs **at least one address** before it can use the cart. The first address you add becomes the default automatically.

---

## 🛠️ Tech Stack

- **[Flutter](https://flutter.dev)** (Dart SDK `^3.5.0`): the app framework
- **[Supabase](https://supabase.com)**: login, database and image storage
- **Google Fonts**, **Iconsax** icons, **image_picker** (profile photo), **url_launcher** (opens the payment page)

---

## 📁 Project Structure

```
alibooks/
├── alibooks/            # Images bundled with the app (icons, book covers)
├── android/             # Android-specific settings (app name, icon, permissions)
├── lib/
│   ├── main.dart        # App entry point
│   ├── constants/       # Colors and shared values
│   ├── models/          # Data shapes: Book, Category, Address, Order
│   ├── providers/       # Cart state
│   ├── screens/         # Every page of the app (home, catalog, cart, profile, …)
│   ├── services/        # Talks to Supabase (auth, books, orders, wishlist, …)
│   ├── utils/           # Helpers + Supabase config
│   └── widgets/         # Reusable UI pieces (book card, navbar, dialogs, …)
└── pubspec.yaml         # Dependencies and assets
```

---

## 🚀 Getting Started

### 1. What you need
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.x)
- Android Studio or an Android phone with **USB debugging** on
- A Supabase project with the database set up (SQL files are in `alibooks-admin/supabase/migrations`)

### 2. Install and run

```bash
flutter pub get      # install packages
flutter run          # run on a connected phone / emulator
```

### 3. Build the APK

```bash
flutter build apk --release
```

The file appears in `build/app/outputs/flutter-apk/app-release.apk`.
To publish it on the landing page, rename it to **`Ali-Books.apk`** and upload it to a GitHub Release.

> ⚠️ **Windows tip:** if a plugin build fails because of *symlinks*, turn on **Developer Mode** in Windows settings.

---

## ⚙️ Configuration

The Supabase URL and **publishable key** are in `lib/utils/supabase_config.dart`.
The publishable key is meant to live inside client apps and is safe to share. The data is protected by Row Level Security (RLS) rules in the database.

> 🔒 **Never** put the `service_role` key in this app. That key belongs only on the admin server.

---

<div align="center">

Made with 💚 for **Ali Books**

</div>
