# Publicar Tappitas en Google Play

Requisitos: Flutter 3.50 o posterior (`flutter upgrade`) y JDK 17 o posterior.

## 0. Antes de nada: salva tu colección

La versión de Play lleva otra firma que el APK antiguo, así que Android no deja
actualizar de una a otra. En la app antigua usa **Export database**, comprueba
que el fichero `.isar` existe en `Documents/tappitas` y cópialo fuera del móvil.
Después desinstala, instala la nueva y usa **Ajustes → Importar colección**.

## 1. Crear la clave de subida (una sola vez)

```bash
keytool -genkeypair -v -keystore ~/tappitas-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Guarda el fichero y la contraseña en un lugar seguro, **nunca en git**.

Crea `android/key.properties` (ya está en `.gitignore`):

```properties
storePassword=TU_CONTRASEÑA
keyPassword=TU_CONTRASEÑA
keyAlias=upload
storeFile=/ruta/completa/a/tappitas-upload.jks
```

En Windows usa `/` en la ruta.

## 2. Generar el bundle

```bash
flutter build appbundle --release
```

Resultado: `build/app/outputs/bundle/release/app-release.aab`.
Sin `key.properties` se firma con la clave debug y Play lo rechaza.

En cada subida nueva, aumenta el número tras el `+` de `version:` en
`pubspec.yaml` (`1.0.0+1` → `1.0.1+2`).

## 3. Play Console

1. Crea la cuenta en https://play.google.com/console (pago único y verificación
   de identidad).
2. **Crear aplicación**: Tappitas, aplicación, gratuita.
3. Sube el `.aab` a **Prueba interna** e instálalo en tu móvil desde Play.
4. Rellena **Contenido de la aplicación** y la ficha (abajo).
5. Cuentas personales creadas después del 13-11-2023: haz una **prueba cerrada**
   con al menos 12 testers apuntados durante 14 días seguidos, y luego solicita
   el acceso a producción.
6. Crea la versión de producción y envíala a revisión.

## 4. Contenido de la aplicación

- **Política de privacidad**: URL pública de `PRIVACY.md`. Revísala: la firmas tú.
- **Anuncios**: no. **Acceso a la app**: todo disponible sin cuenta.
- **Clasificación de contenido**: declara las referencias a alcohol (cerveza).
- **Público objetivo**: solo 18+ es lo más prudente por la temática.
- **Seguridad de los datos**: la app no envía datos al desarrollador. Las
  coordenadas sí pasan al geocodificador del sistema (normalmente de Google)
  cuando el usuario pulsa el botón; tenlo en cuenta al responder sobre ubicación.

## 5. Ficha

Los textos en español e inglés, los gráficos y las respuestas a los formularios
están en [store/ficha-google-play.md](store/ficha-google-play.md).

El icono `store/icon-512.png` está ampliado desde 192 px: sustitúyelo por el
original en 512x512 si lo conservas.
