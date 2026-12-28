# Anuncios con AdMob: qué hay que crear

Los IDs reales de AdMob ya están configurados (cuenta
`ca-app-pub-1413290666024098`). En las builds de **release** el juego carga
esos bloques. En **debug** y **profile** sigue usando los IDs de prueba de
Google, para que el desarrollo no sirva anuncios reales.

Las apps de AdMob **aún no están vinculadas** a las fichas de las tiendas.
Cuando SUGARLOOP esté publicado, vincúlalas en AdMob para que termine la revisión
de AdMob. Antes de probar una build de release en un dispositivo, regístralo
como dispositivo de prueba (AdMob → Configuración → Dispositivos de prueba).

Queda por hacer lo de abajo antes de publicar con anuncios de verdad: vincular
las apps, mensajes de privacidad, `app-ads.txt` y las etiquetas de las tiendas.

## Qué hace el juego

- **Vídeo con recompensa, "¿Una vida más?"**: al perder, si hay un vídeo
  cargado, sale una oferta. Si el jugador mira el vídeo entero, sigue con
  1 vida. Una vez por ronda. No sale en el reto diario ni en el tutorial.
- **Vídeo con recompensa, "Doblar monedas"**: en la pantalla de resultados,
  una vez por ronda.
- **Intersticial** al salir de resultados, con los límites de
  `AdPolicy.store` (`lib/services/ad_policy.dart`).
- **Quitar anuncios** apaga los intersticiales. Los vídeos con recompensa
  siguen, porque los elige el jugador.
- Sin red o sin vídeo cargado no aparece ningún botón de anuncio.
- La música se silencia mientras hay un anuncio en pantalla.

## Consentimiento

1. Formulario de Google (UMP) para el EEE, Reino Unido y Suiza. Solo aparece
   ahí y solo si falta la respuesta.
2. En iPhone, el aviso de Apple "¿Permitir que SUGARLOOP rastree…?" (ATT).
3. Después se inicia AdMob y se precargan los anuncios.

`SugarServices.requestAdConsent()` hace los tres pasos y la llama la splash en
el primer arranque. Si nadie la ha llamado, se lanza sola al terminar la
primera partida. En los siguientes arranques, si ya está todo decidido, AdMob
arranca en silencio. En Ajustes aparece "Privacidad de anuncios" cuando Google
exige poder cambiar el consentimiento (EEE).

## 1. Cuenta y apps en AdMob

La cuenta y las dos apps (iOS y Android), con sus bloques intersticial y de
recompensa, ya están creadas. IDs en el código:

- App iOS (`GADApplicationIdentifier` en `ios/Runner/Info.plist`):
  `ca-app-pub-1413290666024098~9962513557`
- App Android (`APPLICATION_ID` en `AndroidManifest.xml`):
  `ca-app-pub-1413290666024098~5306129427`
- Bloques (solo en release), en `lib/core/ad_config.dart`:
  intersticial iOS `sugarloop_ios_interstitial`
  `ca-app-pub-1413290666024098/1233976293`,
  recompensa iOS `sugarloop_ios_rewarded`
  `ca-app-pub-1413290666024098/2550927397`,
  intersticial Android `sugarloop_android_interstitial`
  `ca-app-pub-1413290666024098/5859140686`,
  recompensa Android `sugarloop_android_rewarded`
  `ca-app-pub-1413290666024098/8924764052`.

Pendiente:

1. Completar los datos de pago y fiscales en AdMob (sin eso no cobras).
2. **Vincular cada app a su ficha** de App Store / Play cuando estén
   publicadas, para que termine la revisión de AdMob.
3. (Opcional) **Vincular a Firebase** el proyecto `sugarloop-game`, para ver
   ingresos junto a la analítica.
4. Antes de probar una release en un dispositivo, añádelo en
   AdMob → Configuración → **Dispositivos de prueba**. No pulses tus propios
   anuncios en un móvil que no esté registrado.

## 3. Privacidad y mensajes (AdMob → Privacidad y mensajes)

1. **RGPD (Reglamento europeo)**: crea un mensaje, añade las dos apps, idiomas
   español e inglés, enlace a la política:
   <https://sugarloop-game.pages.dev/privacy/> y publícalo.
2. **Mensaje de explicación de IDFA (iOS)**: créalo y publícalo. Es la pantalla
   que Google enseña antes del aviso de Apple; mejora el porcentaje de "Permitir".
   Si no lo creas, el juego lanza igualmente el aviso de Apple.

## 4. app-ads.txt

AdMob busca `app-ads.txt` en la raíz del dominio de la web de desarrollador
de las fichas. El archivo del repo es `docs/app-ads.txt`:

```text
google.com, pub-1413290666024098, DIRECT, f08c47fec0942fa0
```

Con Cloudflare Pages en `https://sugarloop-game.pages.dev/`, debe quedar en
`https://sugarloop-game.pages.dev/app-ads.txt`.

## 5. App Store Connect

- **Privacidad de la app**: añade lo que recoge el SDK de Google para
  *Publicidad de terceros*: Identificadores (ID de dispositivo), Datos de uso
  (interacción con el producto, datos de publicidad), Ubicación aproximada (por
  la IP) y Diagnóstico. Marca **"Se usa para rastrear"** en el ID de dispositivo
  y los datos de publicidad.
- Clasificación por edades: indica que la app contiene anuncios.
- El texto del aviso ATT está en `NSUserTrackingUsageDescription` (Info.plist).
- `SKAdNetworkItems` incluye el identificador de Google y los compradores
  que publica AdMob.

## 6. Google Play Console

- **Contenido de la app → Anuncios**: "Sí, mi app contiene anuncios".
- **ID de publicidad**: declara que se usa para Publicidad o marketing.
- **Seguridad de los datos**: añade "ID de dispositivo u otros identificadores"
  y "Interacciones con la app", compartidos con terceros para publicidad.
- Actualiza el cuestionario de clasificación de contenido.

## 7. Comprobar antes de publicar

- En una build de **release**, `AdConfig.usingTestUnits` es false en las dos
  plataformas (en debug y profile sigue en true, a propósito).
- En TestFlight / prueba interna: perder una partida debe ofrecer "¿Una vida
  más?" y, al cabo de unas rondas, salir un intersticial al pulsar "Otra vez".
  Usa un dispositivo de prueba mientras AdMob no haya terminado de revisar las
  apps.
- Tras comprar "Quitar anuncios" no deben salir intersticiales.
