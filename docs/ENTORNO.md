# Preparar un equipo para desarrollar

Requisitos: Flutter estable reciente (verificado con 3.50.1 en macOS), Java 17
o 21, SDK de Android y Git. Xcode solo hace falta para iOS.

## macOS
```sh
brew install openjdk@21
brew install --cask flutter android-commandlinetools
flutter config --jdk-dir "$(brew --prefix openjdk@21)/libexec/openjdk.jdk/Contents/Home"
flutter config --android-sdk "$(brew --prefix)/share/android-commandlinetools"
export JAVA_HOME="$(brew --prefix openjdk@21)/libexec/openjdk.jdk/Contents/Home"
export ANDROID_HOME="$(brew --prefix)/share/android-commandlinetools"
sdkmanager --sdk_root="$ANDROID_HOME" "platform-tools" "platforms/android-36" "build-tools/36.0.0"
flutter doctor --android-licenses
```
Sin --sdk_root, el enlace de Homebrew falla con "Could not determine SDK root".
Los avisos de que sdkmanager está obsoleto no impiden usarlo.

sdkmanager pide aceptar las licencias de Android: léelas y acéptalas tú. Los
pasos de sdkmanager y la compilación Android en macOS aún no se han verificado.

`flutter pub get` puede modificar pubspec.lock según la versión de Flutter. Usa
la misma versión en todos tus equipos antes de incluir ese cambio en un commit.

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
