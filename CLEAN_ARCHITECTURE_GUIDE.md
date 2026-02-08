# Clean Architecture Guide for Sanctum App

This guide explains the **Clean Architecture** principles applied in the **Sanctum** (Secure Notes) application. It breaks down how the code is organized, how data flows, and the step-by-step process of implementing a feature.

## 1. Overview: The "Onion" Structure

Clean Architecture separates your code into independent layers, like an onion. The golden rule is **Dependency Rule**: *Source code dependencies can only point inwards.*

*   **Outer Layers** (UI, Database, API) depend on **Inner Layers**.
*   **Inner Layers** (Business Logic, Entities) **know nothing** about outer layers.

In Sanctum, we have three main layers:

1.  **Presentation Layer** (UI & State Management) - *Outer*
2.  **Data Layer** (Repositories & Data Sources) - *Outer/Middle*
3.  **Domain Layer** (Entities & Business Logic) - *Inner (The Core)*

---

## 2. Folder Structure Mapping

Here is how the project folders map to these layers:

```text
lib/
├── core/                   # Shared utilities (errors, DI, styles)
├── features/
│   └── secure_notes/       # The "Secure Notes" Feature
│       ├── domain/         # 🧠 THE CORE (No Flutter code ideally, just Dart)
│       │   ├── entities/   # Pure business objects (e.g., SecureNote)
│       │   └── repositories/ # Interfaces (Contracts) for data
│       ├── data/           # 💾 THE DATA HANDLERS
│       │   ├── models/     # JSON wrappers for Entities (e.g., SecureNoteModel)
│       │   ├── datasources/# Low-level access (Storage, API)
│       │   └── repositories/ # Implementations of Domain Repositories
│       └── presentation/   # 🎨 THE UI
│           ├── bloc/       # State Management (Logic)
│           ├── screens/    # Full Pages
│           └── widgets/    # Reusable UI Components
```

---

## 3. Step-by-Step Process: How a Feature is Built

Let's trace how the **"Create Note"** feature works through the layers.

### Step 1: The Domain Layer (The "What")
*We define **what** our data looks like and **what** we can do with it, without worrying about **how** (SQL, API, etc.).*

1.  **Entity (`SecureNote`)**: Defined in `domain/entities/secure_note.dart`.
    *   A simple Dart class holding note data (`id`, `title`, `content`).
    *   It has no `toJson`/`fromJson` logic. It's pure.

2.  **Repository Interface (`SecureNotesRepository`)**: Defined in `domain/repositories/secure_notes_repository.dart`.
    *   An abstract class (contract) defining operations: `Future<void> createNote(SecureNote note);`.
    *   The Domain layer says: "I need a way to save a note," but doesn't care if it's saved to the cloud, a file, or a secure storage.

### Step 2: The Data Layer (The "How")
*We implement the "how" by implementing the interfaces defined in the Domain.*

1.  **Model (`SecureNoteModel`)**: Defined in `data/models/secure_note_model.dart`.
    *   Extends `SecureNote`.
    *   Adds `fromJson` and `toJson` methods to convert the entity to/from data formats (String/JSON).

2.  **Data Source (`SecureNotesLocalDataSource`)**: Defined in `data/datasources/secure_notes_local_datasource.dart`.
    *   Handles the raw reading/writing.
    *   Uses `FlutterSecureStorage` to write generic strings.
    *   Throws simplistic errors if things fail (e.g., `StorageException`).

3.  **Repository Implementation (`SecureNotesRepositoryImpl`)**: Defined in `data/repositories/secure_notes_repository_impl.dart`.
    *   Implements the Domain's `SecureNotesRepository`.
    *   **The Bridge**: It talks to the `DataSource` to get `Model`s, handles exceptions (try-catch), and returns successful results or strict `Failures` to the Domain/Presentation.

### Step 3: The Presentation Layer (The "Show")
*We build the UI and connect it to the business logic.*

1.  **BLoC (`SecureNotesBloc`)**: Defined in `presentation/bloc/secure_notes_bloc.dart`.
    *   Receives **Events** (e.g., `CreateNoteEvent`).
    *   Calls the **Repository** (via the abstraction `SecureNotesRepository`).
    *   Emits **States** (e.g., `SecureNotesLoading`, `NoteOperationSuccess`, `SecureNotesError`).
    *   It contains **no UI code** (no SnackBar, no Dialogs, just State).

2.  **UI (`NoteEditorScreen`)**: Defined in `presentation/screens/note_editor_screen.dart`.
    *   Builds the text fields and buttons.
    *   **Dependency Injection**: Gets the BLoC via `BlocProvider`.
    *   **Dispatch**: Adds `CreateNoteEvent` when "Save" is clicked.
    *   **Listen**: Listens for state changes to show a SnackBar or close the screen.

---

## 4. The "Glue": Dependency Injection
*How do these layers find each other?*

We use `get_it` in `core/di/injection_container.dart` to wiring everything up at app start:

1.  **Data Source**: Registered `SecureNotesLocalDataSource`.
2.  **Repository**: Registered `SecureNotesRepositoryImpl` as the implementation of `SecureNotesRepository`.
3.  **BLoC**: Registered `SecureNotesBloc` which asks for `SecureNotesRepository`.

When the App starts:
*   UI asks for `Bloc`.
*   `Bloc` asks for `Repository`.
*   DI gives it `RepositoryImpl`.
*   `RepositoryImpl` asks for `DataSource`.
*   DI gives it `LocalDataSource`.

This makes testing easier because you can swap any piece (e.g., swap `LocalDataSource` for a `CloudDataSource`) without changing the BLoC or UI!

## 5. Summary of Benefits

1.  **Testability**: You can test logic (BLoC) without UI, and Business Logic (UseCases/Repos) without a database.
2.  **Scalability**: Easy to add new features or change data sources.
3.  **Maintainability**: Bugs are isolated. A UI bug doesn't break data logic.
