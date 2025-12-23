# Core Shared Module

The `core_shared` package is the foundational module for the modular app suite. It provides essential utilities, extensions, and base architecture components designed to be "plug & play" for any Flutter application.

## 📦 Installation

To use this package in your Flutter app, add it to your `pubspec.yaml` dependencies.

### Local Path (Recommended for Monorepos)
If you are developing within the same workspace:
```yaml
dependencies:
  core_shared:
    path: ../core_shared  # Adjust path relative to your app
```

### Git Dependency
If you want to pull the latest version directly from a repository:
```yaml
dependencies:
  core_shared:
    git:
      url: https://github.com/your-username/modular_app_suite.git
      path: core_shared
      ref: main
```

Then run:
```bash
flutter pub get
```

---

## 🚀 Plug & Play Usage Guide

### 1. Unified Exports
Import everything with a single line:
```dart
import 'package:core_shared/core_shared.dart';
```

### 2. Logging
Use `AppLogger` for environment-aware logging. It wraps the powerful `logger` package.
```dart
AppLogger.i("Info message");
AppLogger.e("Error occurred", error, stackTrace);
```

### 3. Extensions (Syntactic Sugar)
Access common properties directly from `context` or types.

**BuildContext**:
```dart
// Theme & Colors
final color = context.colors.primary;
final style = context.textTheme.titleLarge;

// Screen Size
final width = context.screenWidth;
final height = context.screenHeight;

// Utilities
context.showSnackBar("Operation successful!");
```

**String & Collections**:
```dart
String? name;
if (name.isNullOrEmpty) { ... }

print("hello world".capitalize); // "Hello world"

final target = list.firstWhereOrNull((e) => e.id == 1);
```

### 4. Error Handling
Force explicit error handling using `Either<Failure, Success>`.

```dart
Future<Either<Failure, User>> getUser() async {
  try {
    // ... fetch data
    return Right(user);
  } catch (e) {
    return Left(ServerFailure(message: e.toString()));
  }
}

// Usage
final result = await getUser();
result.fold(
  (failure) => showError(failure.message),
  (user) => showUser(user),
);
```

### 5. Base Architecture
Standardize your ViewModels and UseCases.

**ViewModel**:
```dart
class LoginViewModel extends BaseViewModel {
  final LoginUseCase _loginUseCase;

  LoginViewModel(this._loginUseCase);

  Future<void> login(String email, String password) async {
    // Automatically sets 'isBusy', handles errors, and resets state
    await safeOperation(() => _loginUseCase(LoginParams(email, password)));
  }
}
```

### 6. Utilities
- **Connectivity**: `await ConnectivityUtils.isConnected()`
- **Validators**: `Validators.isValidEmail(email)`
- **Debouncer**: Prevent spam clicks or API calls.
  ```dart
  final _debouncer = Debouncer(milliseconds: 500);
  _debouncer.run(() => searchApi(query));
  ```

---

## 🔄 Maintenance & Updates

### Fresh Checkout
If you are cloning this repository for the first time:

1. **Clone the repo**:
   ```bash
   git clone <repo-url>
   cd modular_app_suite/core_shared
   ```

2. **Install dependencies**:
   ```bash
   flutter pub get
   ```

3. **Verify setup**:
   Run the included test suite to ensure everything is working correctly on your machine.
   ```bash
   flutter test
   ```

### Making Updates
1. Modify code in `lib/`.
2. Add unit tests for new logic in `test/`.
3. Run `flutter test` to ensure no regressions.
4. Update `version` in `pubspec.yaml` if publishing.
