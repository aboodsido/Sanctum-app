# Error Handling Implementation

## Overview
This document outlines the comprehensive error handling system implemented in the Secure Vault application.

## Architecture

### 1. Custom Exceptions (`core/error/exceptions.dart`)
Custom exception classes for specific error scenarios:

- **StorageException**: Storage read/write/delete errors
- **BiometricException**: Biometric authentication errors
- **DataParsingException**: JSON parsing errors
- **NoteNotFoundException**: Note not found errors
- **ValidationException**: Input validation errors
- **NetworkException**: Network-related errors (future use)
- **UnknownException**: Unexpected errors

Each exception includes:
- `message`: Technical error message
- `code`: Error code for categorization
- `originalError`: Original exception for debugging

### 2. Failure Classes (`core/error/failures.dart`)
User-friendly failure representations:

- **StorageFailure**: Maps storage errors to user messages
- **BiometricFailure**: Maps biometric errors to user messages
- **DataParsingFailure**: Maps parsing errors to user messages
- **NoteNotFoundFailure**: Maps not found errors to user messages
- **ValidationFailure**: Maps validation errors to user messages
- **NetworkFailure**: Maps network errors to user messages
- **UnknownFailure**: Maps unknown errors to user messages

Each failure provides:
- `userMessage`: User-friendly error description
- Error code-based message mapping

### 3. Error Handler (`core/error/error_handler.dart`)
Utility class for error conversion:

```dart
// Convert exception to failure
Failure failure = ErrorHandler.handleException(error);

// Get user-friendly message directly
String message = ErrorHandler.getUserMessage(error);
```

## Implementation

### Data Layer
**SecureNotesLocalDataSource** throws specific exceptions:

```dart
// Example: Storage read error
throw StorageException(
  message: 'Failed to load notes from storage',
  code: 'STORAGE_READ_ERROR',
  originalError: e,
);

// Example: Note not found
throw NoteNotFoundException(
  message: 'Note with ID $id not found',
  code: 'NOTE_NOT_FOUND',
);
```

### Repository Layer
**SecureNotesRepositoryImpl** catches and re-throws exceptions:

```dart
try {
  // Operation
} on StorageException {
  rethrow; // Pass specific exceptions up
} on ValidationException {
  rethrow;
} catch (e) {
  // Convert unknown errors
  throw UnknownException(
    message: 'Failed to perform operation',
    originalError: e,
  );
}
```

### Presentation Layer
**SecureNotesBloc** converts exceptions to user messages:

```dart
try {
  // Operation
} catch (e) {
  final errorMessage = ErrorHandler.getUserMessage(e);
  emit(SecureNotesError(errorMessage));
  
  // Try to recover by reloading data
  try {
    final notes = await getAllNotes();
    emit(SecureNotesLoaded(notes: notes));
  } catch (_) {
    // Stay in error state if recovery fails
  }
}
```

## Error Messages

### Storage Errors
- `STORAGE_READ_ERROR`: "Failed to read your notes. Please try again."
- `STORAGE_WRITE_ERROR`: "Failed to save your note. Please try again."
- `STORAGE_DELETE_ERROR`: "Failed to delete the note. Please try again."
- `STORAGE_PERMISSION_DENIED`: "Storage permission denied. Please grant storage access."

### Biometric Errors
- `BIOMETRIC_NOT_AVAILABLE`: "Biometric authentication is not available on this device."
- `BIOMETRIC_NOT_ENROLLED`: "No biometric data enrolled. Please set up biometrics in your device settings."
- `BIOMETRIC_LOCKED_OUT`: "Too many failed attempts. Please try again later."
- `BIOMETRIC_CANCELLED`: "Authentication cancelled."
- `BIOMETRIC_FAILED`: "Authentication failed. Please try again."

### Validation Errors
- Empty title: "Note title cannot be empty"

### Data Errors
- Parsing error: "Failed to process your data. Your notes may be corrupted."
- Note not found: "The requested note could not be found."

### Unknown Errors
- Default: "Something went wrong. Please try again."

## UI Components

### ErrorDialog Widget
Reusable dialog for displaying errors:

```dart
ErrorDialog.show(
  context: context,
  title: 'Error',
  message: 'User-friendly error message',
  onRetry: () => retryOperation(),
  retryButtonText: 'Try Again',
);
```

### Error State Widgets
- **ErrorNotesState**: Full-screen error display with retry button
- **EmptyNotesState**: Empty state when no notes exist
- Inline error messages via SnackBar

## Error Recovery

### Automatic Recovery
After errors in create/update/delete operations:
1. Show error message to user
2. Attempt to reload notes list
3. If reload succeeds, show notes with error notification
4. If reload fails, stay in error state

### Manual Recovery
- Retry buttons in error dialogs
- Refresh button in app bar
- Pull-to-refresh (can be added)

## Best Practices

1. **Always use specific exceptions** in data layer
2. **Catch and rethrow** specific exceptions in repository
3. **Convert to user messages** in presentation layer
4. **Provide recovery options** when possible
5. **Log errors** for debugging (can be enhanced)
6. **Never expose technical details** to users
7. **Maintain app state** even after errors

## Testing Scenarios

### Storage Errors
- Corrupted data in secure storage
- Permission denied
- Storage full
- Concurrent access

### Validation Errors
- Empty note title
- Invalid data format

### Data Errors
- Malformed JSON
- Missing fields
- Type mismatches

### Recovery Scenarios
- Successful recovery after error
- Failed recovery (stay in error state)
- Multiple consecutive errors

## Future Enhancements

1. **Error Logging**: Integrate crash reporting (Firebase Crashlytics)
2. **Offline Support**: Better handling of network errors
3. **Retry Logic**: Automatic retry with exponential backoff
4. **Error Analytics**: Track error frequency and types
5. **User Feedback**: Allow users to report errors
6. **Localization**: Translate error messages
