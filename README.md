# 🎓 ELMS - E-Learning Management System

A Flutter app for managing school data, built with **Firebase Realtime Database**. It currently supports full CRUD operations on students with live, real-time updates.

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?logo=dart&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-FFCA28?logo=firebase&logoColor=black)

## ✨ Features

- ➕ Add new students
- 📋 Live student list (updates instantly, no refresh needed)
- ✏️ Edit student details
- 🗑️ Delete students with a confirmation dialog
- ⚠️ Error handling for network and permission issues

## 🚧 Roadmap

- [ ] Complaints module
- [ ] Staff module
- [ ] Student fees and staff salaries
- [ ] FAQ section
- [ ] Firebase Authentication
- [ ] State management (Provider / Riverpod)

## 🛠️ Tech Stack

| Technology | Purpose |
|---|---|
| Flutter & Dart | UI and app logic |
| Firebase Realtime Database | Cloud database with live sync |
| firebase_core | Firebase initialization |
| firebase_database | Database CRUD operations |

## 📁 Project Structure

```
lib/
 ├── main.dart                     # App entry point
 ├── models/
 │    └── student.dart             # Student model (fromMap / toMap)
 ├── services/
 │    └── student_service.dart     # All database operations
 └── screens/
      └── students_screen.dart     # Students UI
```

The app separates **UI**, **business logic**, and **data** layers, so the screen never talks to Firebase directly.

## 🗄️ Database Structure

```json
{
  "students": {
    "ST001": {
      "name": "Ahmed Ali",
      "email": "ahmed@gmail.com",
      "class": "10",
      "rollNumber": 101
    }
  }
}
```

Other nodes: `staff`, `studentFees`, `staffSalaries`, `complaints`, `faq`.

## 🚀 Getting Started

### Prerequisites

- Flutter SDK installed
- A Firebase project with Realtime Database enabled

### Installation

1. Clone the repository
   ```bash
   git clone https://github.com/hamza-hafeez-dev/YOUR_REPO_NAME.git
   cd YOUR_REPO_NAME
   ```

2. Install dependencies
   ```bash
   flutter pub get
   ```

3. Connect your own Firebase project
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```

4. Import the sample data
   Firebase Console → Realtime Database → ⋮ → **Import JSON** → select `ELMS_Realtime_DB.json`

5. Run the app
   ```bash
   flutter run
   ```

## 🔐 Security Rules

For development only:

```json
{ "rules": { ".read": true, ".write": true } }
```

For production, require login:

```json
{ "rules": { ".read": "auth != null", ".write": "auth != null" } }
```


## 👨‍💻 Author

**Muhammad Hamza Hafeez**
Flutter Developer

- GitHub: [@hamza-hafeez-dev](https://github.com/hamza-hafeez-dev)

## 📄 License

This project is open source and available under the [MIT License](LICENSE).
