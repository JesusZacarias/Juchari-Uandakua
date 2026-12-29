# Preparar los equipos

- **Oficina (Mac):** se prueba en iPhone. También puede compilar Android.
- **Casa:** se prueba en Android. iOS solo se compila en una Mac.

La app es una sola: casi todo el código Dart sirve para ambos. Se divide dónde se
prueba, no el desarrollo.

## Versiones del proyecto
| Herramienta | Versión | Quién la instala |
|---|---|---|
| Flutter (incluye Dart 3.14.0) | **3.50.1 en ambos equipos** | Tú |
| Java | 21 en la Mac; en casa, el de Android Studio | Tú |
| SDK de Android | Platform 36, Build-Tools 36.0.0 | Tú; pide aceptar licencias |
| NDK de Android | 28.2.13676358 (cerca de 1 GB) | Se descarga al compilar |
| Gradle | 9.5.0 | Se descarga al compilar |
| Android Gradle Plugin / Kotlin | 9.3.1 / 2.4.20 | Se descargan al compilar |
| Xcode | 27.3 verificado; solo Mac. Mínimo iOS 15.0 | Tú, desde App Store |
| CocoaPods | 1.17.0; solo Mac | Tú |

Flutter 3.50.1 rechaza Android Gradle Plugin menor a 9.1.1 y Kotlin menor a 2.4.10.
No actualices Flutter en un solo equipo: hazlo en ambos y sube pubspec.lock.

## Casa: Windows, desde cero
Pasos aún sin verificar en ese equipo.
1. Instala Git (https://git-scm.com), Visual Studio Code y Android Studio
   (https://developer.android.com/studio). Abre Android Studio una vez y completa
   su asistente: instala el SDK y un emulador.
2. En Android Studio, SDK Manager: marca Android 16 (API 36) y, en SDK Tools,
   Android SDK Command-line Tools.
3. En PowerShell:
```powershell
git clone https://github.com/flutter/flutter.git -b 3.50.1 "$HOME\flutter"
[Environment]::SetEnvironmentVariable("Path", [Environment]::GetEnvironmentVariable("Path","User") + ";$HOME\flutter\bin", "User")
```
4. Abre otra ventana de PowerShell:
```powershell
flutter --version
flutter doctor --android-licenses
flutter doctor
git clone -b docs/definicion-proyecto https://github.com/JesusZacarias/Juchari-Uandakua.git
cd Juchari-Uandakua
flutter pub get
flutter test
```
5. En VS Code instala la extensión Flutter.

En Linux cambia la instalación de Git y la ruta; lo demás es equivalente.

## Oficina: Mac
### Android (verificado)
```sh
brew install openjdk@21
brew install --cask flutter android-commandlinetools
export JAVA_HOME="$(brew --prefix openjdk@21)/libexec/openjdk.jdk/Contents/Home"
export ANDROID_HOME="$(brew --prefix)/share/android-commandlinetools"
flutter config --jdk-dir "$JAVA_HOME" --android-sdk "$ANDROID_HOME"
sdkmanager --sdk_root="$ANDROID_HOME" "platform-tools" "platforms/android-36" "build-tools/36.0.0"
flutter doctor --android-licenses
```
Homebrew instala la versión más reciente de Flutter, no una fija. Compruébala con
`flutter --version`. Sin --sdk_root aparece "Could not determine SDK root".

### iOS (verificado con Xcode 27.3 en iPhone virtual)
1. Instala Xcode desde App Store y ábrelo una vez.
2. `brew install cocoapods`
3. En la Terminal:
```sh
sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer
sudo xcodebuild -license
sudo xcodebuild -runFirstLaunch
xcodebuild -downloadPlatform iOS
flutter doctor
```

## Ver la app
### iPhone virtual
Xcode 27 ya no trae Simulator; usa DeviceHub.
```sh
xcrun simctl list devices available
xcrun simctl boot "iPhone 17"
open /Applications/Xcode.app/Contents/Applications/DeviceHub.app
flutter run -d "iPhone 17"
```
Si boot avisa que ya está encendido, continúa con el siguiente comando.
### iPhone por cable
1. Conéctalo, desbloquéalo y acepta "Confiar en esta computadora".
2. En Xcode, Settings > Accounts: agrega tu Apple ID.
3. Crea ios/Flutter/Signing.xcconfig con una línea: DEVELOPMENT_TEAM = TU_ID.
   Git lo ignora. Si eliges el equipo en Xcode, el identificador se escribe en
   project.pbxproj: no subas ese cambio, el repositorio es público. Si rechaza com.example.juchariUandakua, hace falta un
   identificador propio (decisión pendiente).
4. En el iPhone activa Ajustes > Privacidad y seguridad > Modo de desarrollador.
5. Instala la versión que abre desde su ícono:
```sh
flutter build ios --profile
xcrun devicectl list devices
xcrun devicectl device install app --device ID build/ios/iphoneos/Runner.app
```
   `flutter run` en modo debug se quedó en blanco esperando a LLDB en el iPhone
   físico; para programar usa el iPhone virtual. Si no abre, confía en tu cuenta en Ajustes > General > VPN y
   gestión de dispositivos.

Con Apple ID gratuito la app instalada caduca a los 7 días; se vuelve a instalar.

### Android por cable o emulador
Teléfono: toca siete veces Número de compilación, activa Depuración USB, conéctalo
y acepta el permiso. Emulador: Android Studio > Device Manager. Luego:
```sh
flutter devices
flutter run
```
Con `flutter run` abierto, r recarga los cambios, R reinicia y q sale.

## Cambiar de equipo
Al terminar: commit y push. Al empezar en el otro: `git pull` y `flutter pub get`.
No dejes cambios sin subir; el otro equipo no los verá.
