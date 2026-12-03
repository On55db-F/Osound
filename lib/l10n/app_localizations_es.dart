// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get cancel => 'Cancelar';

  @override
  String get close => 'Cerrar';

  @override
  String get delete => 'Eliminar';

  @override
  String get clear => 'Borrar';

  @override
  String get retry => 'Reintentar';

  @override
  String get create => 'Crear';

  @override
  String get continueAction => 'Continuar';

  @override
  String get actionView => 'Ver';

  @override
  String get actionDetails => 'Detalles';

  @override
  String get actionRenew => 'Renovar';

  @override
  String get error => 'Error';

  @override
  String get options => 'Opciones';

  @override
  String get advanced => 'Avanzado';

  @override
  String get languageScreenTitle => 'Elige tu idioma';

  @override
  String get languageScreenNote => 'Podrás cambiarlo más tarde en los ajustes.';

  @override
  String get language => 'Idioma';

  @override
  String get startupFailed =>
      'Osound no ha podido iniciarse.\nCierra la aplicación y vuelve a abrirla.';

  @override
  String get notificationChannelName => 'Reproducción de audio';

  @override
  String get notificationChannelDescription =>
      'Controles de reproducción de Osound';

  @override
  String get tabHome => 'Inicio';

  @override
  String get tabSearch => 'Buscar';

  @override
  String get tabLibrary => 'Biblioteca';

  @override
  String updatedTo(String version) {
    return 'Osound se ha actualizado a la versión $version';
  }

  @override
  String updateAvailable(String version) {
    return 'Osound $version está disponible';
  }

  @override
  String signatureExpiresIn(String delay) {
    return 'La firma de Osound caduca $delay: renuévala en SideStore.';
  }

  @override
  String get signatureExpired =>
      'La firma de Osound ha caducado: renuévala en SideStore.';

  @override
  String get delayExpired => 'caducada';

  @override
  String delayHours(String hours) {
    return 'en $hours h';
  }

  @override
  String delayDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'en $days días',
      one: 'en $days día',
    );
    return '$_temp0';
  }

  @override
  String get greetingNight => 'Buenas noches';

  @override
  String get greetingDay => 'Hola';

  @override
  String get greetingEvening => 'Buenas tardes';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get recommendations => 'Recomendaciones';

  @override
  String get recentlyPlayed => 'Escuchado recientemente';

  @override
  String get homeEmpty =>
      'Haz una búsqueda para empezar: lo que escuches aparecerá aquí.';

  @override
  String get searchHint => 'Canciones, artistas…';

  @override
  String get searchPrompt => 'Busca una canción o un artista';

  @override
  String get noResults => 'Sin resultados';

  @override
  String get newPlaylist => 'Nueva playlist';

  @override
  String get likedSongs => 'Canciones que te gustan';

  @override
  String songCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canciones',
      one: '$count canción',
    );
    return '$_temp0';
  }

  @override
  String get playlist => 'Playlist';

  @override
  String get deletePlaylistTitle => '¿Eliminar la playlist?';

  @override
  String deletePlaylistMessage(String name) {
    return '«$name» se eliminará de este dispositivo.';
  }

  @override
  String get noSongsYet => 'Aún no hay canciones';

  @override
  String get playAll => 'Reproducir todo';

  @override
  String get shuffle => 'Aleatorio';

  @override
  String get playlistNotFound => 'Playlist no encontrada';

  @override
  String get removeFromFavorites => 'Quitar de favoritos';

  @override
  String get addToFavorites => 'Añadir a favoritos';

  @override
  String get playNext => 'Reproducir a continuación';

  @override
  String playingNext(String title) {
    return 'A continuación: $title';
  }

  @override
  String get addToQueue => 'Añadir a la cola';

  @override
  String get addedToQueue => 'Añadido a la cola';

  @override
  String get addToPlaylist => 'Añadir a una playlist';

  @override
  String get removeFromThisPlaylist => 'Quitar de esta playlist';

  @override
  String get addedToPlaylist => 'Añadido a la playlist';

  @override
  String get playlistNameHint => 'Nombre de la playlist';

  @override
  String get nothingPlaying => 'No se está reproduciendo nada';

  @override
  String get nowPlaying => 'REPRODUCIENDO';

  @override
  String get queue => 'Cola';

  @override
  String get queueEmpty => 'La cola está vacía';

  @override
  String get play => 'Reproducir';

  @override
  String get pause => 'Pausa';

  @override
  String get repeat => 'Repetir';

  @override
  String get previous => 'Anterior';

  @override
  String get next => 'Siguiente';

  @override
  String get playbackDiagnostics => 'Diagnóstico de reproducción';

  @override
  String get copy => 'Copiar';

  @override
  String get diagnosticsCopied => 'Diagnóstico copiado';

  @override
  String get diagnosticsNote =>
      'Se queda en tu teléfono: no se guarda ni se envía nada. Cópialo para informar de un problema. Las líneas del registro están en francés, el idioma del desarrollador.';

  @override
  String get diagnosticsEmpty => 'Nada por ahora. Reproduce una canción.';

  @override
  String get loading => 'Cargando…';

  @override
  String get playbackFailed =>
      'No se pudo reproducir. Toca para ver los detalles.';

  @override
  String get errorNetwork =>
      'No se puede conectar. Comprueba tu red y vuelve a intentarlo.';

  @override
  String get errorServer =>
      'El servicio de música no responde correctamente. Inténtalo más tarde.';

  @override
  String errorServerCode(String code) {
    return 'El servicio de música no responde correctamente ($code). Inténtalo más tarde.';
  }

  @override
  String get errorParse =>
      'Respuesta inesperada del servicio. Puede que haga falta actualizar la aplicación.';

  @override
  String errorUnavailable(String detail) {
    return 'Esta canción no está disponible para reproducir ($detail).';
  }

  @override
  String get errorUnexpected => 'Se ha producido un error inesperado.';

  @override
  String playerError(String title, String message) {
    return '«$title»: $message';
  }

  @override
  String get installCancelled => 'Instalación cancelada.';

  @override
  String get installConflict =>
      'Android ha rechazado la actualización: la versión instalada no está firmada con la clave oficial. Instala esta versión a mano desde GitHub (hará falta desinstalar una última vez).';

  @override
  String get installStorage => 'Espacio de almacenamiento insuficiente.';

  @override
  String get installFailed => 'La instalación ha fallado.';

  @override
  String downloadFailed(String detail) {
    return 'No se pudo descargar ($detail)';
  }

  @override
  String unexpectedErrorDetail(String detail) {
    return 'Error inesperado: $detail';
  }

  @override
  String installedVersion(String version) {
    return 'Versión instalada: $version';
  }

  @override
  String get whatsNew => 'Novedades';

  @override
  String get noReleaseNotes => 'No hay notas para esta versión.';

  @override
  String get updateKeepsData =>
      'Se conservan tus favoritos, playlists, historial y ajustes.';

  @override
  String get updateSideStoreKeepsData =>
      'SideStore se abrirá e instalará la nueva versión encima de la aplicación actual. Se conservan tus favoritos, playlists, historial y ajustes.';

  @override
  String downloadingPercent(String percent) {
    return 'Descargando… $percent %';
  }

  @override
  String get verifyingUpdate => 'Comprobando el archivo y su firma…';

  @override
  String get installingUpdate =>
      'Android te pedirá que confirmes la actualización. La aplicación se cerrará durante la instalación: vuelve a abrirla después.';

  @override
  String get needsInstallPermission =>
      'Para instalar la actualización, permite que Osound instale aplicaciones («Orígenes desconocidos»), vuelve aquí y pulsa «Instalar».';

  @override
  String get later => 'Más tarde';

  @override
  String get skipThisVersion => 'Omitir esta versión';

  @override
  String get allow => 'Permitir';

  @override
  String get install => 'Instalar';

  @override
  String get viewOnGitHub => 'Ver en GitHub';

  @override
  String get updateAction => 'Actualizar';

  @override
  String get updateErrorVersion =>
      'No se puede leer la versión de la aplicación';

  @override
  String get updateErrorNoFile =>
      'No hay ningún archivo compatible con este dispositivo en esta versión';

  @override
  String updateErrorDownload(String detail) {
    return 'Descarga interrumpida ($detail)';
  }

  @override
  String updateErrorInstall(String detail) {
    return 'No se puede instalar ($detail)';
  }

  @override
  String get verifyMissing => 'No se encuentra el archivo descargado';

  @override
  String get verifyCorrupt =>
      'El archivo descargado está dañado (huella SHA-256 distinta)';

  @override
  String get verifyNotAnApp =>
      'Este archivo no es una aplicación Android válida';

  @override
  String verifyNotOsound(String name) {
    return 'Este archivo no es Osound ($name)';
  }

  @override
  String verifyWrongVersion(String version) {
    return 'Versión inesperada en el archivo ($version)';
  }

  @override
  String get verifyUnreadableSignature =>
      'No se puede leer la firma de la aplicación';

  @override
  String get verifySignatureMismatch =>
      'La firma no coincide con la de la aplicación instalada: actualización rechazada';

  @override
  String get updatesTitle => 'Actualizaciones';

  @override
  String get channelAllShort => 'Todas las versiones';

  @override
  String get channelMinorShort => 'Solo nuevas funciones';

  @override
  String get channelMajorShort => 'Solo versiones principales';

  @override
  String get channelManualShort => 'Manual (sin comprobación automática)';

  @override
  String get channelAll => 'Todas';

  @override
  String get channelMinor => 'Menores';

  @override
  String get channelMajor => 'Principales';

  @override
  String get channelManual => 'Manual';

  @override
  String get channelAllDesc =>
      'Cada nueva versión, pequeñas correcciones incluidas (predeterminado)';

  @override
  String get channelMinorDesc =>
      'Las nuevas funciones (0.6.0, 1.0.0…), sin las pequeñas correcciones (0.6.1)';

  @override
  String get channelMajorDesc =>
      'Solo las versiones principales (1.0.0, 2.0.0…)';

  @override
  String get channelManualDesc =>
      'Sin comprobación automática: el botón abre la página de versiones en GitHub';

  @override
  String get upToDate => 'Osound está actualizado';

  @override
  String get checkFailed => 'No se puede comprobar en este momento';

  @override
  String get skippedForgotten => 'Esta versión se volverá a ofrecer';

  @override
  String get updatesNoteIos =>
      'Se comprueban al abrir la aplicación (una vez, no de forma continua), solo desde el repositorio oficial On55db-F/Osound. En iPhone, «Actualizar» pasa la nueva versión a SideStore, que la instala encima de la aplicación actual conservando tus datos.';

  @override
  String get updatesNoteAndroid =>
      'Se comprueban al abrir la aplicación (una vez, no de forma continua), solo desde el repositorio oficial On55db-F/Osound. Antes de instalar se verifica el archivo: huella SHA-256, nombre del paquete, versión y la misma clave de firma que la aplicación instalada. Se conservan tus favoritos, playlists y ajustes.';

  @override
  String get openReleasesOnGitHub => 'Abrir las versiones en GitHub';

  @override
  String get checkForUpdate => 'Buscar actualizaciones';

  @override
  String signatureValidUntil(String date, String delay) {
    return 'Firma válida hasta el $date ($delay)';
  }

  @override
  String get signatureRenewHint =>
      'SideStore la renueva solo antes de que caduque (LocalDevVPN conectado). Toca para abrir SideStore y renovarla.';

  @override
  String get addSideStoreSource => 'Añadir la fuente de Osound a SideStore';

  @override
  String get addSideStoreSourceDesc =>
      'SideStore mostrará Osound y sus actualizaciones, y renovará la firma de la aplicación cada 7 días.';

  @override
  String get unskipVersion => 'Dejar de omitir la versión omitida';

  @override
  String unskipVersionDesc(String version) {
    return 'Versión $version: se volverá a ofrecer';
  }

  @override
  String get audioSource => 'Fuente de audio';

  @override
  String get sourceAutoLabel => 'Automático (instancias públicas)';

  @override
  String get sourceManualUnset => 'Mi servidor (aún sin elegir)';

  @override
  String sourceManualHost(String host) {
    return 'Mi servidor: $host';
  }

  @override
  String get sourceOffLabel => 'YouTube directamente';

  @override
  String get serverAddressRefused =>
      'Dirección rechazada. Debe empezar por https:// (http:// solo para un servidor de tu red local), sin usuario ni contraseña. Ejemplo: https://invidious.example.org';

  @override
  String serverSaved(String name) {
    return 'Servidor guardado: $name';
  }

  @override
  String serverNotRecognized(String detail) {
    return 'Servidor no reconocido: $detail';
  }

  @override
  String get instancesFetchFailed =>
      'No se puede obtener la lista en este momento';

  @override
  String instancesAvailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count instancias disponibles',
      one: '$count instancia disponible',
    );
    return '$_temp0';
  }

  @override
  String get audioSourceNote =>
      'La búsqueda y las portadas vienen de YouTube Music. El sonido puede pasar por un servidor Invidious o Piped, proyectos libres que gestionan por su cuenta las protecciones de YouTube. La calidad de audio es la misma en todos los casos.';

  @override
  String get sourceAutoTitle => 'Automático';

  @override
  String get sourceAutoDesc =>
      'Instancias públicas de Invidious y Piped, elegidas de sus listas oficiales (recomendado)';

  @override
  String get sourceManualTitle => 'Mi servidor';

  @override
  String get sourceManualDesc =>
      'Una instancia de Invidious o Piped que tú eliges (la tuya, por ejemplo)';

  @override
  String get sourceOffTitle => 'Desactivado';

  @override
  String get sourceOffDesc => 'YouTube directamente, sin servidor intermedio';

  @override
  String get instancesNotFetched => 'Lista aún no obtenida';

  @override
  String instancesKnown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count instancias conocidas',
      one: '$count instancia conocida',
    );
    return '$_temp0';
  }

  @override
  String get instancesAutoUpdated =>
      'La lista se actualiza automáticamente cada día';

  @override
  String lastInstance(String host) {
    return 'Última instancia usada: $host';
  }

  @override
  String get refreshList => 'Actualizar la lista';

  @override
  String get serverAddress => 'Dirección del servidor';

  @override
  String get serverAddressHint => 'https://invidious.example.org';

  @override
  String get serverAddressHelper =>
      'Para Piped, pon la dirección de su API (a menudo pipedapi.…)';

  @override
  String get testAndSave => 'Probar y guardar';

  @override
  String get audioSourcePrivacy =>
      'Privacidad: el servidor elegido ve qué canciones escuchas y tu dirección IP, igual que YouTube. Osound no le envía nada más.';

  @override
  String get decimalSeparator => ',';

  @override
  String sizeBytes(String value) {
    return '$value B';
  }

  @override
  String sizeKB(String value) {
    return '$value KB';
  }

  @override
  String sizeMB(String value) {
    return '$value MB';
  }

  @override
  String sizeGB(String value) {
    return '$value GB';
  }

  @override
  String get historySize => 'Tamaño del historial';

  @override
  String get clearHistoryTitle => '¿Borrar el historial?';

  @override
  String get clearHistoryMessage =>
      'Se eliminará la lista de canciones escuchadas recientemente.';

  @override
  String get historyCleared => 'Historial borrado';

  @override
  String get clearAudioCacheTitle => '¿Vaciar la caché de audio?';

  @override
  String get clearAudioCacheMessage =>
      'Las canciones ya descargadas se volverán a descargar la próxima vez que las escuches (la canción actual se conserva).';

  @override
  String get emptyAction => 'Vaciar';

  @override
  String bytesFreed(String size) {
    return '$size liberados';
  }

  @override
  String get maxAudioCacheSize => 'Tamaño máximo de la caché de audio';

  @override
  String cacheLimitChoice(String size, String count) {
    return '$size (unas $count canciones)';
  }

  @override
  String get resetSettingsTitle => '¿Restablecer los ajustes?';

  @override
  String get resetSettingsMessage =>
      'Todos los ajustes vuelven a su valor predeterminado. Se conservan tu biblioteca, tu historial, la caché y el idioma.';

  @override
  String get resetAction => 'Restablecer';

  @override
  String get settingsWereReset => 'Ajustes restablecidos';

  @override
  String get sectionPlayback => 'Reproducción';

  @override
  String get prefetchNext => 'Precargar la siguiente canción';

  @override
  String get prefetchNextDesc =>
      'El principio de la siguiente canción se descarga junto con la actual: empieza sin esperar y sin volver a activar la radio.';

  @override
  String get listeningHistory => 'Historial de escucha';

  @override
  String get listeningHistoryDesc =>
      'Guarda las canciones escuchadas para «Escuchado recientemente» y las recomendaciones. Se queda en tu teléfono.';

  @override
  String get clearHistory => 'Borrar el historial';

  @override
  String get sectionStorage => 'Almacenamiento';

  @override
  String get audioCache => 'Caché de audio';

  @override
  String audioCacheUsage(String used, String limit) {
    return '$used usados de $limit. Las canciones escuchadas enteras se vuelven a reproducir sin red.';
  }

  @override
  String get maxCacheSize => 'Tamaño máximo de la caché';

  @override
  String maxCacheSizeDesc(String size) {
    return '$size. Más grande = más canciones sin red (menos batería y datos).';
  }

  @override
  String get sectionPrivacy => 'Privacidad y seguridad';

  @override
  String get yourData => 'Tus datos';

  @override
  String get yourDataDesc => 'Qué guarda Osound, dónde y qué sale (o no)';

  @override
  String get security => 'Seguridad';

  @override
  String get securityDescOn =>
      'Pantalla privada activada, protecciones activas';

  @override
  String get securityDescOff =>
      'Pantalla privada, sesión de YouTube, protecciones activas';

  @override
  String get sectionGeneral => 'General';

  @override
  String get reduceAnimations => 'Reducir animaciones';

  @override
  String get reduceAnimationsDesc =>
      'Las pantallas cambian sin animación. El ajuste «Quitar animaciones» del teléfono hace lo mismo.';

  @override
  String get advancedMode => 'Modo avanzado';

  @override
  String get advancedModeDesc =>
      'Muestra todos los ajustes, para un control total';

  @override
  String get resetSettings => 'Restablecer los ajustes';

  @override
  String get resetSettingsDesc =>
      'Valores predeterminados, sin tocar tu biblioteca';

  @override
  String get privateScreen => 'Pantalla privada';

  @override
  String get privateScreenDescIos =>
      'Oculta el contenido de Osound en el selector de aplicaciones. iOS no permite bloquear las capturas de pantalla. No cambia nada en la reproducción.';

  @override
  String get privateScreenDescAndroid =>
      'Oculta Osound en las aplicaciones recientes y bloquea las capturas de pantalla. No cambia nada en la reproducción.';

  @override
  String get rememberSession => 'Recordar la sesión de YouTube';

  @override
  String get rememberSessionDesc =>
      'Guarda el identificador de visitante anónimo que YouTube da a cada aplicación (7 días como máximo). Desactivado: se borra y se pide uno nuevo en cada inicio (la primera búsqueda es algo más lenta).';

  @override
  String get alwaysOnProtections => 'Protecciones siempre activas';

  @override
  String get protEncryptedTitle => 'Conexiones cifradas';

  @override
  String get protEncrypted =>
      'Todo el tráfico de Internet va por HTTPS. El HTTP sin cifrar solo se acepta para un servidor de tu red local.';

  @override
  String get protUpdatesTitle => 'Actualizaciones verificadas';

  @override
  String get protUpdatesIos =>
      'Solo se ofrecen desde el repositorio oficial y SideStore las instala con tu confirmación.';

  @override
  String get protUpdatesAndroid =>
      'Solo desde el repositorio oficial, con comprobación de la huella SHA-256 y de la clave de firma. Android siempre pide tu confirmación.';

  @override
  String get protBackupTitle => 'Sin copia de seguridad en la nube';

  @override
  String get protBackupIos =>
      'Los datos de Osound se excluyen de las copias de seguridad de iCloud y del ordenador.';

  @override
  String get protBackupAndroid =>
      'Android no guarda los datos de Osound en la nube ni los copia a un teléfono nuevo.';

  @override
  String get protTrackersTitle => 'Sin rastreadores';

  @override
  String get protTrackers =>
      'Sin identificador publicitario, sin estadísticas, sin cuenta. Permisos reducidos al mínimo imprescindible.';

  @override
  String get protSettingsTitle => 'Ajustes controlados';

  @override
  String get protSettings =>
      'Un valor desconocido o dañado se sustituye por su valor predeterminado. Se comprueba la dirección de un servidor (sin usuario ni contraseña).';

  @override
  String get protLogTitle => 'Registro de diagnóstico discreto';

  @override
  String get protLog =>
      'Se queda en el teléfono y solo guarda el nombre de los servidores, nunca las direcciones completas ni los tokens.';

  @override
  String get yourDataIntro =>
      'Osound no tiene cuenta, ni publicidad, ni estadísticas. No se envía nada a On55db ni a nadie más que a los servidores indicados abajo, y solo lo necesario para la música.';

  @override
  String get storedOnPhone => 'Lo que se guarda en tu teléfono';

  @override
  String get storedOnPhoneNote =>
      'Todo está en el espacio privado de la aplicación: las demás aplicaciones no tienen acceso, nada se guarda en la nube y todo desaparece si desinstalas Osound.';

  @override
  String favoriteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count favoritos',
      one: '$count favorito',
    );
    return '$_temp0';
  }

  @override
  String playlistCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count playlists',
      one: '$count playlist',
    );
    return '$_temp0';
  }

  @override
  String dataLibraryText(String favorites, String playlists) {
    return '$favorites, $playlists. Almacenamiento privado de la aplicación.';
  }

  @override
  String get clearLibraryTitle => '¿Borrar la biblioteca?';

  @override
  String get clearLibraryMessage =>
      'Tus favoritos, playlists e historial se eliminarán definitivamente.';

  @override
  String get libraryCleared => 'Biblioteca borrada';

  @override
  String dataHistoryText(String songs, String max, String detail) {
    return '$songs ($max como máximo). $detail';
  }

  @override
  String get historyUsedFor =>
      'Sirve para «Escuchado recientemente» y las recomendaciones.';

  @override
  String get historyOff => 'Registro desactivado.';

  @override
  String dataAudioCacheText(String used, String limit) {
    return '$used de $limit. Las canciones escuchadas, para volver a reproducirlas sin red. Carpeta de caché: el sistema puede vaciarla si falta espacio.';
  }

  @override
  String get audioCacheEmptied => 'Caché de audio vaciada';

  @override
  String get artwork => 'Portadas';

  @override
  String dataArtworkText(String size) {
    return '$size. Imágenes de las canciones, guardadas 60 días. Carpeta de caché.';
  }

  @override
  String get clearArtworkTitle => '¿Vaciar la caché de portadas?';

  @override
  String get clearArtworkMessage =>
      'Las imágenes se volverán a descargar cuando se muestren.';

  @override
  String get artworkCleared => 'Portadas borradas';

  @override
  String get streamAddresses => 'Direcciones de los flujos de audio';

  @override
  String addressCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count direcciones',
      one: '$count dirección',
    );
    return '$_temp0';
  }

  @override
  String dataStreamsText(String count) {
    return '$count. Para volver a poner una canción reciente sin buscarla de nuevo. Caducan solas al cabo de unas horas.';
  }

  @override
  String get clearStreamsTitle => '¿Borrar las direcciones de los flujos?';

  @override
  String get clearStreamsMessage =>
      'Las próximas canciones se buscarán de nuevo.';

  @override
  String get streamsCleared => 'Direcciones borradas';

  @override
  String get youtubeSession => 'Sesión de YouTube';

  @override
  String get sessionPresent => 'Presente';

  @override
  String get sessionNone => 'Ninguna';

  @override
  String dataSessionText(String state) {
    return '$state. Identificador de visitante anónimo que YouTube da a cada aplicación, guardado 7 días como máximo. Sin cuenta.';
  }

  @override
  String get forgetSessionTitle => '¿Olvidar la sesión de YouTube?';

  @override
  String get forgetSessionMessage =>
      'Se pedirá una nueva sesión anónima en la próxima búsqueda.';

  @override
  String get sessionForgotten => 'Sesión olvidada';

  @override
  String get diagnosticsLog => 'Registro de diagnóstico';

  @override
  String lineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count líneas',
      one: '$count línea',
    );
    return '$_temp0';
  }

  @override
  String dataLogText(String lines) {
    return '$lines. Pasos de carga de las canciones, para entender un problema (botón 🐞). Solo nombres de servidores, sin dirección completa. Solo sale del teléfono si lo copias tú.';
  }

  @override
  String get clearLogTitle => '¿Borrar el registro?';

  @override
  String get clearLogMessage => 'Se vaciará el registro de diagnóstico.';

  @override
  String get logCleared => 'Registro borrado';

  @override
  String get dataSettingsText =>
      'Tus elecciones en los ajustes, incluido el idioma. Almacenamiento privado de la aplicación. Para restablecerlas: modo avanzado, «Restablecer los ajustes» (el idioma se conserva).';

  @override
  String get downloadedUpdate => 'Actualización descargada';

  @override
  String get dataUpdateText =>
      'El archivo de una nueva versión, mientras se instala. Se borra en cuanto Android lo ha copiado y, como muy tarde, en el siguiente inicio.';

  @override
  String get leavesPhone => 'Lo que sale del teléfono';

  @override
  String get leavesPhoneNote =>
      'Como en cualquier conexión, cada uno de estos servidores ve tu dirección IP. Todo va por HTTPS.';

  @override
  String get youtubeServers => 'YouTube y YouTube Music';

  @override
  String get dataYoutubeText =>
      'Tus búsquedas, el identificador de las canciones que escuchas (para la información, las sugerencias y el sonido) y la sesión anónima. Cuando el sonido no pasa por un servidor Invidious o Piped, viene directamente de YouTube (googlevideo.com). Nunca tu biblioteca ni tu historial.';

  @override
  String get streamServerTitle => 'Servidor Invidious o Piped';

  @override
  String get dataServerAuto =>
      'Modo automático: el identificador de la canción que escuchas, enviado a una instancia pública. La lista de instancias viene de api.invidious.io y de la documentación de Piped en GitHub (una vez al día como máximo).';

  @override
  String dataServerManual(String host) {
    return 'Modo Mi servidor: el identificador de la canción que escuchas, enviado a $host.';
  }

  @override
  String get yourServer => 'tu servidor';

  @override
  String get dataServerOff =>
      'Desactivado: no se contacta con ningún servidor intermedio.';

  @override
  String get imageServers => 'Servidores de imágenes de YouTube';

  @override
  String get dataImagesText =>
      'La dirección de cada portada mostrada (i.ytimg.com, lh3.googleusercontent.com), una sola vez gracias a la caché.';

  @override
  String get dataGithubManual =>
      'Actualizaciones en modo Manual: solo se contacta cuando abres la página de versiones.';

  @override
  String get dataGithubAuto =>
      'Una petición de la lista de versiones de Osound al iniciar y luego la descarga si instalas una actualización. No se envía ningún identificador.';

  @override
  String get neverLeaves => 'Lo que nunca sale';

  @override
  String get neverLeavesNote =>
      'Tu biblioteca, tu historial, tus ajustes y el registro de diagnóstico se quedan en el teléfono. Sin copia en la nube, sin transferencia a un teléfono nuevo, sin estadísticas de uso, sin informes de fallos enviados.';

  @override
  String get clearEverything => 'Borrarlo todo';

  @override
  String get clearEverythingTitle => '¿Borrarlo todo?';

  @override
  String get clearEverythingMessage =>
      'Se eliminarán la biblioteca, el historial, las cachés, las direcciones de los flujos, la sesión de YouTube y el registro. Se conservan tus ajustes.';

  @override
  String get everythingCleared => 'Se han borrado todos los datos';
}
