# Diari Personal — Guia de configuració

## 1. Prerequisits

```bash
# Flutter SDK 3.22+
flutter --version

# Firebase CLI
npm install -g firebase-tools
firebase login

# FlutterFire CLI
dart pub global activate flutterfire_cli
```

---

## 2. Crear projecte Firebase

1. Obre [console.firebase.google.com](https://console.firebase.google.com)
2. Crea un nou projecte: `diari-personal` (o el nom que vulguis)
3. Activa els serveis:
   - **Authentication** → Email/Password
   - **Cloud Firestore** → Mode producció
   - **Firebase Storage** → Mode producció

---

## 3. Configurar Firebase al projecte Flutter

```bash
cd diari_personal

# Connecta l'app al teu projecte Firebase
flutterfire configure

# Selecciona les plataformes: Android, Web (i iOS si vols)
# Això generarà/substituirà lib/firebase_options.dart automàticament
```

**IMPORTANT:** Elimina el fitxer `lib/firebase_options.dart` placeholder i executa `flutterfire configure`. El fitxer generat és l'únic vàlid.

---

## 4. Configuració Android

**android/app/build.gradle:**
```gradle
android {
    compileSdkVersion 34
    defaultConfig {
        applicationId "cat.tudomini.diari_personal"  // canvia pel teu
        minSdkVersion 21
        targetSdkVersion 34
        versionCode 1
        versionName "1.0.0"
        multiDexEnabled true
    }
}

dependencies {
    implementation 'androidx.multidex:multidex:2.0.1'
}
```

**android/build.gradle** — classpath de Google Services:
```gradle
buildscript {
    dependencies {
        classpath 'com.google.gms:google-services:4.4.0'
    }
}
```

**android/app/build.gradle** — al final:
```gradle
apply plugin: 'com.google.gms.google-services'
```

Descarrega `google-services.json` des de Firebase Console i col·loca'l a `android/app/google-services.json`.

---

## 5. Instal·lar dependències

```bash
flutter pub get

# Si uses build_runner (Riverpod codegen, Hive generators)
dart run build_runner build --delete-conflicting-outputs
```

**Nota sobre google_fonts:** Afegeix `google_fonts: ^6.2.1` al pubspec.yaml. Alternativament, substitueix `GoogleFonts.inter*` per `TextStyle` estàndard a `app_theme.dart`.

---

## 6. Índexos de Firestore — firestore.indexes.json

```json
{
  "indexes": [
    {
      "collectionGroup": "diary_entries",
      "queryScope": "COLLECTION",
      "fields": [
        { "fieldPath": "userId", "order": "ASCENDING" },
        { "fieldPath": "dayKey", "order": "ASCENDING" },
        { "fieldPath": "timestamp", "order": "ASCENDING" }
      ]
    },
    {
      "collectionGroup": "diary_entries",
      "queryScope": "COLLECTION",
      "fields": [
        { "fieldPath": "userId", "order": "ASCENDING" },
        { "fieldPath": "type", "order": "ASCENDING" },
        { "fieldPath": "timestamp", "order": "DESCENDING" }
      ]
    },
    {
      "collectionGroup": "diary_days",
      "queryScope": "COLLECTION",
      "fields": [
        { "fieldPath": "userId", "order": "ASCENDING" },
        { "fieldPath": "date", "order": "DESCENDING" }
      ]
    },
    {
      "collectionGroup": "gps_points",
      "queryScope": "COLLECTION",
      "fields": [
        { "fieldPath": "userId", "order": "ASCENDING" },
        { "fieldPath": "dayKey", "order": "ASCENDING" },
        { "fieldPath": "timestamp", "order": "ASCENDING" }
      ]
    }
  ]
}
```

---

## 7. Desplegar regles i índexos

```bash
# Regles Firestore
firebase deploy --only firestore:rules

# Regles Storage
firebase deploy --only storage

# Índexos
firebase deploy --only firestore:indexes
```

---

## 8. Executar i compilar

```bash
# Android (dispositiu o emulador)
flutter run -d android

# Web
flutter run -d chrome

# APK release
flutter build apk --release

# APK split per arquitectura (recomanat Play Store)
flutter build apk --split-per-abi --release
# Sortida: build/app/outputs/flutter-apk/
```

---

## 9. Estructura del projecte

```
diari_personal/
├── lib/
│   ├── main.dart
│   ├── firebase_options.dart        # Generat per flutterfire
│   ├── core/
│   │   ├── constants/app_constants.dart
│   │   ├── errors/app_errors.dart   # AppFailure, Result<T>
│   │   ├── router/app_router.dart
│   │   ├── theme/app_theme.dart
│   │   └── utils/date_utils.dart
│   ├── data/
│   │   ├── datasources/
│   │   │   ├── gps_tracking_service.dart
│   │   │   ├── image_compression_service.dart
│   │   │   └── settings_service.dart
│   │   ├── models/
│   │   │   ├── diary_entry_model.dart
│   │   │   ├── diary_day_model.dart
│   │   │   ├── gps_point_model.dart
│   │   │   └── app_settings_model.dart
│   │   └── repositories/
│   │       ├── auth_repository.dart
│   │       ├── diary_repository.dart
│   │       ├── gps_repository.dart
│   │       └── storage_repository.dart
│   └── presentation/
│       ├── pages/
│       │   ├── auth/{login,register}_page.dart
│       │   ├── home/home_timeline_page.dart
│       │   ├── day/day_detail_page.dart
│       │   ├── note/create_note_page.dart
│       │   ├── photo/photo_capture_page.dart
│       │   ├── map/day_map_page.dart
│       │   ├── search/search_page.dart
│       │   └── settings/settings_page.dart
│       └── widgets/
│           ├── common/{loading_button,empty_state,error_state,app_logo}.dart
│           ├── timeline/{day_card,entry_card}.dart
│           └── note/tag_input_widget.dart
├── android/app/src/main/AndroidManifest.xml
├── firestore.rules
├── storage.rules
└── pubspec.yaml
```

---

## 10. Model de dades Firestore

### `diary_days/{userId}_{YYYY-MM-DD}`
| Camp | Tipus | Descripció |
|---|---|---|
| userId | string | UID de l'usuari |
| dayKey | string | "YYYY-MM-DD" |
| date | timestamp | Data del dia |
| entryCount | number | Total d'entrades |
| photoCount | number | Fotos del dia |
| gpsPointCount | number | Punts GPS del dia |
| summary? | string | Resum opcional |
| updatedAt | timestamp | Última modificació |

### `diary_entries/{autoId}`
| Camp | Tipus | Descripció |
|---|---|---|
| userId | string | UID de l'usuari |
| dayKey | string | Dia associat |
| timestamp | timestamp | Moment de l'entrada |
| type | string | note / photo / gps |
| title? | string | Títol opcional |
| text? | string | Cos de text |
| photoUrl? | string | URL foto HD |
| thumbnailUrl? | string | URL miniatura |
| latitude? | number | Coordenada |
| longitude? | number | Coordenada |
| tags | string[] | Etiquetes |
| createdAt | timestamp | Creació |
| updatedAt | timestamp | Modificació |

### `gps_points/{autoId}`
| Camp | Tipus | Descripció |
|---|---|---|
| userId | string | UID |
| dayKey | string | Dia |
| timestamp | timestamp | Moment del punt |
| latitude | number | Latitud |
| longitude | number | Longitud |
| accuracy | number | Precisió en metres |
| source | string | auto / manual |
| createdAt | timestamp | Creació |

---

## 11. Full de ruta — Ampliacions futures

| Funcionalitat | Complexitat | Notes |
|---|---|---|
| GPS segon pla real | Alta | `flutter_background_service` + ForegroundService |
| Full-text search | Mitjana | Algolia o Typesense |
| Export PDF/ZIP | Mitjana | `pdf` package |
| Estadístiques | Baixa | `fl_chart` package |
| Notes de veu | Mitjana | `record` + `audioplayers` |
| Offline complet | Alta | Hive queue + Firestore offline cache |
| Backup manual | Baixa | Export JSON/CSV |

---

## 12. Sobre el mapa

S'usa `flutter_map` amb tiles OpenStreetMap (sense API key, gratuït).
Per Google Maps: substitueix per `google_maps_flutter` + API key a Google Cloud Console.

## 13. Sobre GPS en segon pla

La implementació actual registra GPS mentre l'app és en primer pla (Timer periòdic).
Per a segon pla real a Android cal un `ForegroundService` + WorkManager. El repositori i servei GPS ja estan preparats per a aquesta extensió sense canvis d'arquitectura.
