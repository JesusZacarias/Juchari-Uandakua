# Preparar un equipo para desarrollar

Requisitos: Flutter 3.35 o posterior (la última verificación usó 3.47), Java 17
o 21, SDK de Android y Git. Xcode solo hace falta para iOS.

## macOS
```sh
brew install openjdk@21
brew install --cask flutter android-commandlinetools
flutter config --jdk-dir "$(brew --prefix openjdk@21)/libexec/openjdk.jdk/Contents/Home"
flutter config --android-sdk "$(brew --prefix)/share/android-commandlinetools"
export JAVA_HOME="$(brew --prefix openjdk@21)/libexec/openjdk.jdk/Contents/Home"
sdkmanager "platform-tools" "platforms;android-36" "build-tools;36.0.0"
flutter doctor --android-licenses
```

## Windows
Instala Git, Flutter (https://docs.flutter.dev/get-started) y Android Studio,
que ya trae Java, SDK y emulador. Después: `flutter doctor --android-licenses`.

## Comprobar
```sh
flutter doctor
flutter pub get
flutter analyze
flutter test
```

## Teléfono
Activa Opciones de desarrollador y Depuración USB, conéctalo y ejecuta
`flutter devices` y `flutter run`.
