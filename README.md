# 📝 Flutter Notes App

A simple and lightweight notes application built with Flutter. This app allows users to **create**, **view**, **update**, and **delete** notes. It uses **Provider** for state management and **Sqflite** for local database storage.

---

## 📌 Description

The Flutter Notes App is designed to manage personal notes efficiently. It features a clean and intuitive UI, dark/light mode toggle, and real-time updates using state management. All notes are stored locally on the device using SQLite, ensuring persistence across sessions.

---

## 🚀 Installation Instructions

Follow these steps to set up the project locally:

1. **Clone the repository**
   ```bash
   git clone https://github.com/your-username/flutter-notes-app.git
   cd flutter-notes-app

2. **Install dependencies**
   - flutter pub get

3. **Run the application**
   - flutter run

## 💡 Usage

### 🏠 Home Screen

- Displays a list of notes.
- Users can tap a note to edit or long press to delete.
- Toggle between light and dark themes using the switch in the AppBar.
- Use the **+** button to create a new note.

### ✏️ Edit Note Screen

- Add or edit a note with a title and description.
- Automatically updates the timestamp.
- Validation ensures that both fields are filled before saving.

