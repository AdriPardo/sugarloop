# Anuncios con AdMob: qué hay que crear

Hasta que existan las apps de Sugarloop en AdMob, el repositorio usa los
**IDs de prueba de Google**:

- App iOS (`GADApplicationIdentifier` en `ios/Runner/Info.plist`):
  `ca-app-pub-3940256099942544~1458002511`
- App Android (`APPLICATION_ID` en `AndroidManifest.xml`):
  `ca-app-pub-3940256099942544~3347511713`
- Bloques de prueba en `lib/core/ad_config.dart`.

En **debug** y **profile** el juego siempre carga esos bloques de prueba.
En **release**, si los bloques de producción de esa plataforma siguen vacíos,
`AdConfig.ready` es falso y el juego **no muestra anuncios** (nunca anuncios
de prueba en una build de tienda).

No copies IDs de otra app. Crea las dos apps de Sugarloop en AdMob y pega
aquí solo los IDs que te dé la consola.

La cuenta de AdMob del desarrollador ya publica esta línea en
`docs/app-ads.txt`:

```text
google.com, pub-1413290666024098, DIRECT, f08c47fec0942fa0
```

Esa línea identifica al editor, no a una app concreta. Súbela a la raíz del
sitio de desarrollador de las fichas.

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

Pendiente, en la cuenta de AdMob:

1. Crear la app **iOS** con bundle id `com.sugarloopapp.game`. Copiar el
   identificador de aplicación (`ca-app-pub-…~…`) en
   `ios/Runner/Info.plist` → `GADApplicationIdentifier`.
2. Crear la app **Android** con package `com.sugarloopapp.game`. Copiar el
   identificador en `AndroidManifest.xml` →
   `com.google.android.gms.ads.APPLICATION_ID`.
3. Crear un bloque intersticial y uno de recompensa en cada app. Pegar los
   cuatro IDs en `lib/core/ad_config.dart` (`_iosInterstitial`,
   `_iosRewarded`, `_androidInterstitial`, `_androidRewarded`).
4. Completar los datos de pago y fiscales en AdMob (sin eso no cobras).
5. **Vincular cada app a su ficha** de App Store / Play cuando estén
   publicadas, para que termine la revisión de AdMob.
6. (Opcional) Vincular AdMob al proyecto de Firebase de Sugarloop, cuando
   exista, para ver ingresos junto a la analítica.
7. Antes de probar una release en un dispositivo, añádelo en
   AdMob → Configuración → **Dispositivos de prueba**. No pulses tus propios
   anuncios en un móvil que no esté registrado.

## 3. Privacidad y mensajes (AdMob → Privacidad y mensajes)

1. **RGPD (Reglamento europeo)**: crea un mensaje, añade las dos apps, idiomas
   español e inglés, enlace a la política:
   <https://adripardo.github.io/sugarloop/privacy/> y publícalo.
2. **Mensaje de explicación de IDFA (iOS)**: créalo y publícalo. Es la pantalla
   que Google enseña antes del aviso de Apple; mejora el porcentaje de "Permitir".
   Si no lo creas, el juego lanza igualmente el aviso de Apple.

## 4. app-ads.txt

AdMob busca `app-ads.txt` en la raíz del dominio de la web de desarrollador
de las fichas. El archivo del repo es `docs/app-ads.txt`. Cuando GitHub Pages
publique `docs/` en `https://adripardo.github.io/sugarloop/`, debe quedar en
`https://adripardo.github.io/sugarloop/app-ads.txt`. Si la web de
desarrollador es otro dominio, copia el mismo archivo a la raíz de ese
dominio.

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

- En una build de **release** con los IDs reales, `AdConfig.usingTestUnits`
  es false en las dos plataformas (en debug y profile sigue en true, a
  propósito). Sin IDs reales, la release no muestra anuncios.
- En TestFlight / prueba interna: perder una partida debe ofrecer "¿Una vida
  más?" y, al cabo de unas rondas, salir un intersticial al pulsar "Otra vez".
  Usa un dispositivo de prueba mientras AdMob no haya terminado de revisar las
  apps.
- Tras comprar "Quitar anuncios" no deben salir intersticiales.
