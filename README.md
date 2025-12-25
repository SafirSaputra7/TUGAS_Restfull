# Flutter CRUD dengan SQLite

Aplikasi catatan sederhana yang mendemonstrasikan operasi CRUD (Create, Read, Update, Delete) menggunakan Flutter dan SQLite database lokal.

## 📱 Screenshot

```
┌─────────────────────────────────────┐
│  Catatan Saya                  🌟 2 │
│  3 catatan                     pin  │
├─────────────────────────────────────┤
│  🔍 Cari catatan...                 │
├─────────────────────────────────────┤
│  [Semua] [General] [Work] [Ideas]   │
├─────────────────────────────────────┤
│  ┌─────────────────────────────┐    │
│  │ General            📌       │    │
│  │ Selamat Datang! 👋          │    │
│  │ Ini adalah aplikasi...      │    │
│  │ ⏱ Baru saja                 │    │
│  └─────────────────────────────┘    │
│  ┌─────────────────────────────┐    │
│  │ Work                        │    │
│  │ Tips Produktivitas          │    │
│  │ 1. Buat daftar tugas...     │    │
│  │ ⏱ 1 hari lalu               │    │
│  └─────────────────────────────┘    │
│                                     │
│                              [+]    │
└─────────────────────────────────────┘
```

## ✨ Fitur

### Operasi CRUD
- **Create**: Tambah catatan baru dengan judul, konten, dan kategori
- **Read**: Lihat daftar semua catatan dengan preview
- **Update**: Edit catatan yang sudah ada
- **Delete**: Hapus catatan dengan swipe gesture dan opsi undo

### Fitur Tambahan
- 🔍 **Pencarian**: Cari catatan berdasarkan judul atau konten
- 🏷️ **Kategori**: Filter catatan berdasarkan kategori (General, Work, Personal, Ideas, Important, Study)
- 📌 **Pin**: Pin catatan penting agar selalu muncul di atas
- 💾 **Persistent Storage**: Data tersimpan di SQLite database lokal
- 🔄 **Pull to Refresh**: Refresh daftar catatan dengan gesture pull down
- ↩️ **Undo Delete**: Batalkan penghapusan catatan

## 📁 Struktur Project

```
lib/
├── main.dart                 # Entry point aplikasi
├── models/
│   └── note.dart            # Model data Note
├── services/
│   └── database_helper.dart # Service untuk SQLite database
├── screens/
│   ├── home_screen.dart     # Halaman utama (daftar catatan)
│   └── note_editor_screen.dart  # Halaman editor catatan
├── widgets/
│   ├── note_card.dart       # Widget card untuk menampilkan catatan
│   └── empty_state.dart     # Widget state kosong
└── utils/
    └── app_theme.dart       # Tema dan warna aplikasi
```

## 🛠️ Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  sqflite: ^2.3.0      # SQLite database
  path: ^1.8.3         # Path utilities
  intl: ^0.18.1        # Internationalization (format tanggal)
```

## 🚀 Cara Menjalankan

### Prerequisites
- Flutter SDK (>=3.0.0)
- Android Studio / VS Code dengan Flutter extension
- Android Emulator atau iOS Simulator

### Langkah-langkah

1. **Clone atau download project**
   ```bash
   cd flutter_crud_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Jalankan aplikasi**
   ```bash
   flutter run
   ```

## 📚 Penjelasan Kode

### 1. Model Note (`models/note.dart`)

Model data untuk catatan dengan properti:
- `id`: Primary key (auto increment)
- `title`: Judul catatan
- `content`: Isi catatan
- `category`: Kategori catatan
- `createdAt`: Waktu pembuatan
- `updatedAt`: Waktu update terakhir
- `isPinned`: Status pin

```dart
class Note {
  final int? id;
  final String title;
  final String content;
  final String category;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isPinned;
  
  // Konversi ke/dari Map untuk SQLite
  Map<String, dynamic> toMap() { ... }
  factory Note.fromMap(Map<String, dynamic> map) { ... }
}
```

### 2. Database Helper (`services/database_helper.dart`)

Singleton class untuk mengelola database SQLite:

```dart
// CREATE
Future<int> insertNote(Note note);

// READ
Future<List<Note>> getAllNotes();
Future<Note?> getNoteById(int id);
Future<List<Note>> getNotesByCategory(String category);
Future<List<Note>> searchNotes(String keyword);

// UPDATE
Future<int> updateNote(Note note);
Future<int> togglePinNote(int id, bool isPinned);

// DELETE
Future<int> deleteNote(int id);
Future<int> deleteAllNotes();
```

### 3. Home Screen (`screens/home_screen.dart`)

Halaman utama dengan fitur:
- Menampilkan daftar catatan dalam card
- Search bar untuk pencarian
- Filter berdasarkan kategori
- Pull to refresh
- FAB untuk menambah catatan baru

### 4. Note Editor (`screens/note_editor_screen.dart`)

Halaman untuk membuat/edit catatan:
- Form input dengan validasi
- Dropdown kategori
- Toggle pin
- Konfirmasi saat ada perubahan belum disimpan

## 🎨 Customization

### Menambah Kategori Baru

Edit file `note_editor_screen.dart`:
```dart
final List<String> _categories = [
  'General',
  'Work',
  'Personal',
  'Ideas',
  'Important',
  'Study',
  'NewCategory', // Tambahkan di sini
];
```

Dan tambahkan warna di `app_theme.dart`:
```dart
static const Map<String, Color> categoryColors = {
  // ... existing colors
  'NewCategory': Color(0xFF...),
};
```

### Mengubah Tema

Edit file `utils/app_theme.dart` untuk mengubah warna dan styling.

## 📝 License

MIT License - Feel free to use this code for learning purposes.

---

Dibuat dengan ❤️ menggunakan Flutter
