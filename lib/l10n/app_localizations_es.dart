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
      'Se queda en tu dispositivo: no se guarda ni se envía nada. Cópialo para informar de un problema. Las líneas del registro están en francés, el idioma del desarrollador.';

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
  String get errorNoServer =>
      'Ningún servidor de reproducción responde ahora: YouTube está bloqueando los servidores públicos. Vuelve a intentarlo en unos minutos o indica tu propio servidor Invidious en Ajustes (Fuente de audio).';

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
  String get sourceAutoLabel => 'Automático clásico';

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
      'La búsqueda y las portadas vienen de YouTube Music. El sonido lo encuentra PipePipe en Android, o pasa por un servidor Invidious, un proyecto libre que gestiona por su cuenta las protecciones de YouTube. La calidad de audio es la misma en todos los casos.';

  @override
  String get sourceAutoTitle => 'Automático clásico';

  @override
  String get sourceAutoDesc =>
      'Secundario. Instancias públicas de Invidious, elegidas de su lista oficial';

  @override
  String get sourceManualTitle => 'Mi servidor';

  @override
  String get sourceManualDesc =>
      'Una instancia de Invidious que tú eliges (la tuya, por ejemplo)';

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
  String get serverAddressHelper => 'La dirección de tu instancia de Invidious';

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
      'Guarda las canciones escuchadas para «Escuchado recientemente» y las recomendaciones. Se queda en tu dispositivo.';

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
      'Se queda en el dispositivo y solo guarda el nombre de los servidores, nunca las direcciones completas ni los tokens.';

  @override
  String get yourDataIntro =>
      'Osound no tiene cuenta, ni publicidad, ni estadísticas. No se envía nada a On55db ni a nadie más que a los servidores indicados abajo, y solo lo necesario para la música.';

  @override
  String get storedOnPhone => 'Lo que se guarda en tu dispositivo';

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
    return '$used de $limit. Las canciones escuchadas, para volver a reproducirlas sin red. Carpeta de caché: el sistema puede vaciarla si falta espacio. También se guarda el volumen medido de cada canción escuchada (unos bytes, para la normalización del volumen).';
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
    return '$lines. Pasos de carga de las canciones, para entender un problema (botón 🐞). Solo nombres de servidores, sin dirección completa. Solo sale del dispositivo si lo copias tú.';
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
  String get leavesPhone => 'Lo que sale del dispositivo';

  @override
  String get leavesPhoneNote =>
      'Como en cualquier conexión, cada uno de estos servidores ve tu dirección IP. Todo va por HTTPS.';

  @override
  String get youtubeServers => 'YouTube y YouTube Music';

  @override
  String get dataYoutubeText =>
      'Tus búsquedas, el identificador de las canciones que escuchas (para la información, las sugerencias y el sonido) y la sesión anónima. Cuando el sonido no pasa por un servidor Invidious, viene directamente de YouTube (googlevideo.com), PipePipe incluido. Nunca tu biblioteca ni tu historial.';

  @override
  String get streamServerTitle => 'Fuente de audio';

  @override
  String get dataServerAuto =>
      'Modo automático clásico: el identificador de la canción que escuchas, enviado a una instancia pública de Invidious. La lista de instancias viene de api.invidious.io (una vez al día como máximo).';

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
      'Tu biblioteca, tu historial, tus ajustes y el registro de diagnóstico se quedan en el dispositivo. Sin copia en la nube, sin transferencia a un dispositivo nuevo, sin estadísticas de uso, sin informes de fallos enviados.';

  @override
  String get clearEverything => 'Borrarlo todo';

  @override
  String get clearEverythingTitle => '¿Borrarlo todo?';

  @override
  String get clearEverythingMessage =>
      'Se eliminarán la biblioteca, el historial, las cachés, las direcciones de los flujos, la sesión de YouTube y el registro. Se conservan tus ajustes.';

  @override
  String get everythingCleared => 'Se han borrado todos los datos';

  @override
  String get sectionSound => 'Sonido';

  @override
  String get sectionBattery => 'Batería';

  @override
  String get audioQuality => 'Calidad de audio';

  @override
  String get qualityAuto => 'Automática';

  @override
  String get qualityMax => 'Máxima';

  @override
  String get qualityHigh => 'Alta';

  @override
  String get qualityMedium => 'Media';

  @override
  String get qualityLow => 'Baja';

  @override
  String get qualityAutoDesc =>
      'Sigue la velocidad de conexión medida (de Baja a Alta)';

  @override
  String get qualityMaxDesc =>
      'Mejor flujo disponible (Opus 160 kbit/s en Android)';

  @override
  String get qualityHighDesc =>
      'AAC 128 kbit/s, decodificado por el chip del teléfono';

  @override
  String get qualityMediumDesc => 'Unos 70 kbit/s';

  @override
  String get qualityLowDesc => 'Unos 50 kbit/s, la descarga más pequeña';

  @override
  String get qualityNote =>
      'Las canciones ya guardadas en el dispositivo se reproducen en la calidad en que se guardaron.';

  @override
  String get volumeNormalization => 'Normalización del volumen';

  @override
  String get volumeNormalizationDesc =>
      'Todas las canciones al mismo volumen, sin saltos entre una suave y una fuerte';

  @override
  String get equalizer => 'Ecualizador';

  @override
  String get equalizerOff => 'Desactivado';

  @override
  String equalizerOnPreset(String preset) {
    return 'Activado · $preset';
  }

  @override
  String get equalizerUnsupported => 'Solo Android por ahora';

  @override
  String get useEqualizer => 'Usar el ecualizador';

  @override
  String get equalizerPresets => 'Preajustes';

  @override
  String get equalizerBands => 'Bandas';

  @override
  String get equalizerResetFlat => 'Restablecer a plano';

  @override
  String get equalizerNote =>
      'Aplicado en el teléfono por los efectos de audio de Android, solo a Osound. Las bandas dependen de tu teléfono.';

  @override
  String get equalizerIosNote =>
      'El ecualizador solo funciona en Android por ahora: en iPhone, el reproductor del sistema que usa Osound no acepta efectos de audio.';

  @override
  String get equalizerRestartNote =>
      'Reinicia Osound para activar los efectos de audio (estaban desactivados al iniciar).';

  @override
  String get eqPresetFlat => 'Plano';

  @override
  String get eqPresetBassBoost => 'Graves potenciados';

  @override
  String get eqPresetTrebleBoost => 'Agudos potenciados';

  @override
  String get eqPresetVocal => 'Voces';

  @override
  String get eqPresetRock => 'Rock';

  @override
  String get eqPresetPop => 'Pop';

  @override
  String get eqPresetElectronic => 'Electrónica';

  @override
  String get eqPresetClassical => 'Clásica';

  @override
  String get eqPresetAcoustic => 'Acústica';

  @override
  String get eqPresetCustom => 'Personalizado';

  @override
  String get volumeLimiter => 'Limitador de volumen';

  @override
  String get limiterOff => 'Desactivado';

  @override
  String limiterValue(String db) {
    return 'Máx. $db dBFS';
  }

  @override
  String get limiterLevel => 'Nivel de salida máximo';

  @override
  String get limiterNone => 'Sin límite';

  @override
  String limiterChoice(String db) {
    return '$db dBFS';
  }

  @override
  String get limiterExplain =>
      'Osound mantiene su propia salida digital en este nivel o por debajo, igual en cada dispositivo, auriculares o altavoz. 0 dBFS es lo más fuerte que puede ser una señal digital; cada −6 dB la reduce a la mitad.';

  @override
  String get limiterHonest =>
      'Lo que no puede hacer: una app no puede medir el volumen real en tus oídos (dB SPL). Depende de tus auriculares y del volumen del sistema, y requiere hardware calibrado (como los Pixel Buds o la función «dosis de sonido» de algunos teléfonos).';

  @override
  String get hearingProtection => 'Protección auditiva (sistema)';

  @override
  String get soundDoseAndroid =>
      'En los teléfonos compatibles, Android te avisa cuando has escuchado demasiado alto durante demasiado tiempo (dosis de sonido) y puede bajar el volumen. La reproducción de Osound cuenta como la de cualquier app de música.';

  @override
  String get soundDoseIos =>
      'En iPhone: Ajustes → Sonidos y vibraciones → Seguridad de los auriculares, para reducir el audio fuerte y recibir avisos. La reproducción de Osound cuenta como la de cualquier app de música.';

  @override
  String get openSoundSettings => 'Abrir ajustes de sonido';

  @override
  String get closeBehavior => 'En segundo plano';

  @override
  String get closeIdle => 'Detenerse tras 5 min sin reproducir';

  @override
  String get closeIdleDesc =>
      'Por defecto. La música sigue sonando en segundo plano';

  @override
  String get closeWindow => 'Detenerse al cerrar su ventana';

  @override
  String get closeWindowDesc =>
      'Quitada de las apps recientes: todo se detiene, también la música';

  @override
  String get closeLeave => 'Detenerse en cuanto sale de la pantalla';

  @override
  String get closeLeaveDesc =>
      'Botón de inicio, otra app o pantalla apagada: la música también se detiene';

  @override
  String get settingsPresets => 'Preajustes de ajustes';

  @override
  String get settingsPresetsDesc =>
      'Ahorro de batería, rendimiento, compatibilidad, los tuyos';

  @override
  String get readyPresets => 'Preajustes listos';

  @override
  String get presetBattery => 'Ahorro de batería';

  @override
  String get presetBatteryDesc =>
      'Calidad media, sin ecualizador, menos animaciones, caché más grande';

  @override
  String get presetPerformance => 'Rendimiento';

  @override
  String get presetPerformanceDesc =>
      'Calidad máxima, caché más grande, app lista en segundo plano';

  @override
  String get presetCompatibility => 'Compatibilidad';

  @override
  String get presetCompatibilityDesc =>
      'AAC 128 kbit/s y sin efectos de audio, para teléfonos con problemas de reproducción';

  @override
  String get yourPresets => 'Tus preajustes';

  @override
  String customPresetName(int number) {
    return 'Personalizado n.º $number';
  }

  @override
  String get presetEmpty => 'Vacío';

  @override
  String get presetSaveCurrent => 'Guardar aquí los ajustes actuales';

  @override
  String get presetApply => 'Aplicar';

  @override
  String get presetRename => 'Cambiar nombre';

  @override
  String get presetNameTitle => 'Nombre del preajuste';

  @override
  String get save => 'Guardar';

  @override
  String presetApplied(String name) {
    return '«$name» aplicado';
  }

  @override
  String presetSaved(String name) {
    return 'Guardado en «$name»';
  }

  @override
  String get presetDeleted => 'Preajuste eliminado';

  @override
  String get presetsExportImport => 'Exportar e importar';

  @override
  String get presetsExport => 'Exportar a un archivo';

  @override
  String get presetsImport => 'Importar un archivo';

  @override
  String get presetsShareNote =>
      'Nada se guarda en un servidor: un archivo sirve para pasar tus preajustes a un dispositivo nuevo o compartirlos con la comunidad. El idioma, la fuente de audio, el historial y los ajustes de privacidad nunca forman parte de un preajuste.';

  @override
  String get presetsExported => 'Preajustes exportados';

  @override
  String get presetsNothingToExport => 'Guarda primero un preajuste';

  @override
  String presetsImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count preajustes importados',
      one: '1 preajuste importado',
    );
    return '$_temp0';
  }

  @override
  String get presetsImportInvalid =>
      'Este archivo no es un archivo de preajustes de Osound';

  @override
  String get presetsImportTitle => '¿Importar preajustes?';

  @override
  String presetsImportMessage(String slots) {
    return 'Los preajustes del archivo reemplazan los tuyos en las mismas posiciones: $slots.';
  }

  @override
  String get importAction => 'Importar';

  @override
  String get presetsFileError => 'No se pudo usar el archivo';

  @override
  String get repeatOff => 'Repetir: desactivado';

  @override
  String get repeatAll => 'Repetir todo';

  @override
  String get repeatOne => 'Repetir una';

  @override
  String get backupLibrary => 'Copia de seguridad de la biblioteca';

  @override
  String get backupLibraryDesc =>
      'Favoritos, listas, historial y ajustes en un archivo';

  @override
  String get restoreLibrary => 'Restaurar una copia';

  @override
  String get restoreLibraryDesc => 'En este dispositivo o en uno nuevo';

  @override
  String get backupNote =>
      'El archivo se queda contigo: sin cuenta ni servidor. Guárdalo en un lugar seguro, contiene tu historial de escucha.';

  @override
  String get backupSaved => 'Copia de seguridad guardada';

  @override
  String get backupFileError => 'No se pudo usar el archivo';

  @override
  String get backupInvalid => 'Este archivo no es una copia de Osound';

  @override
  String get restoreTitle => '¿Restaurar esta copia?';

  @override
  String get restoreMessage =>
      'Los favoritos, listas e historial se suman a lo que ya hay; no se borra nada. Los ajustes del archivo sustituyen a los tuyos.';

  @override
  String get restoreAction => 'Restaurar';

  @override
  String get restoreDone => 'Copia restaurada';

  @override
  String get backupSettings => 'Tus ajustes';

  @override
  String backupFavorites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canciones que te gustan',
      one: '1 canción que te gusta',
    );
    return '$_temp0';
  }

  @override
  String backupPlaylists(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count listas',
      one: '1 lista',
    );
    return '$_temp0';
  }

  @override
  String backupHistory(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canciones en el historial',
      one: '1 canción en el historial',
    );
    return '$_temp0';
  }

  @override
  String restoreFrom(String date) {
    return 'Copia del $date:';
  }

  @override
  String get libraryAdd => 'Añadir';

  @override
  String get sharePlaylist => 'Compartir la playlist';

  @override
  String get shareAsText => 'Compartir como texto';

  @override
  String get shareAsTextHint =>
      'La lista de canciones para pegar en cualquier app de mensajes; Osound la vuelve a abrir';

  @override
  String get shareAsFile => 'Compartir como archivo';

  @override
  String get shareAsFileHint =>
      'Un archivo de playlist de Osound (.osound.json)';

  @override
  String get savePlaylistFile => 'Guardar en un archivo';

  @override
  String get playlistFileSaved => 'Playlist guardada';

  @override
  String get shareFailed => 'No se pudo abrir el menú de compartir';

  @override
  String shareMoreSongs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '…y $count canciones más',
      one: '…y 1 canción más',
    );
    return '$_temp0';
  }

  @override
  String get shareTextFooter =>
      'Para abrirla en Osound (gratis, sin anuncios): Biblioteca → + → Importar una playlist → Pegar, con todo este mensaje.';

  @override
  String get importPlaylist => 'Importar una playlist';

  @override
  String get importPlaylistHint =>
      'Compartida contigo, de otra app o desde un enlace';

  @override
  String get importFromFile => 'Abrir un archivo';

  @override
  String get importFromFileHint =>
      'Playlist de Osound, exportación CSV o JSON (herramientas de Spotify, Deezer, Apple Music…), M3U, texto o XML de Apple Music';

  @override
  String get importFromText => 'Pegar un enlace o texto';

  @override
  String get importFromTextHint =>
      'Enlace de playlist pública (YouTube Music, Deezer, Spotify, Apple Music), una playlist de Osound compartida o una canción por línea';

  @override
  String get importPasteHint => 'Pega aquí';

  @override
  String get paste => 'Pegar';

  @override
  String get importPrivacyNote =>
      'Los archivos y las playlists de Osound compartidas se leen en este dispositivo. Un enlace se lee una sola vez, desde el servicio del enlace, tras tu confirmación. Luego las canciones se buscan como en la pestaña Buscar. Sin cuenta, nada se guarda en otro sitio.';

  @override
  String get importLinkTitle => '¿Leer esta playlist?';

  @override
  String importLinkMessage(String host) {
    return 'Osound abrirá una vez la página pública de esta playlist en $host para leer la lista de canciones. $host ve esta petición como la visita de un navegador, sin ninguna cuenta.';
  }

  @override
  String get importLinkNotFound =>
      'No se pudo leer esta playlist. Puede que sea privada o se haya eliminado; un archivo de exportación sirve para cualquier playlist.';

  @override
  String get importNothingFound =>
      'No se encontraron canciones. Compatibles: playlists de Osound, CSV, JSON, M3U, texto o XML de Apple Music y listas con una canción por línea.';

  @override
  String get importedPlaylistName => 'Playlist importada';

  @override
  String importSearchNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count canciones se buscarán con el buscador (una búsqueda cada una).',
      one: '1 canción se buscará con el buscador.',
    );
    return '$_temp0';
  }

  @override
  String importProgress(int done, int total, int found) {
    return '$done / $total · $found encontradas';
  }

  @override
  String get importStop => 'Parar y guardar lo encontrado';

  @override
  String get importStopping => 'Parando…';

  @override
  String importDone(String names) {
    return 'Añadida a tu biblioteca: $names';
  }

  @override
  String get importNoneFound => 'No se pudo encontrar ninguna canción';

  @override
  String importResult(int found, int missing) {
    return '$found encontradas · $missing no encontradas';
  }

  @override
  String get importMissingTitle => 'No encontradas';

  @override
  String get copyList => 'Copiar la lista';

  @override
  String get copied => 'Copiado';

  @override
  String get done => 'Listo';

  @override
  String get onThisPhone => 'En este dispositivo';

  @override
  String get onThisPhoneEmpty => 'Añade tus propios archivos de música';

  @override
  String get localSongsEmpty =>
      'Los archivos de música de este dispositivo se reproducen aquí, sin conexión, junto con todo lo demás: favoritos, playlists, cola. Elígelos en el selector de archivos; Osound guarda su propia copia, así que no hace falta permiso de almacenamiento.';

  @override
  String get addLocalSongs => 'Añadir archivos de música';

  @override
  String get addLocalSongsHint =>
      'Canciones guardadas en este dispositivo, sin conexión';

  @override
  String addingLocalSongs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Añadiendo $count archivos…',
      one: 'Añadiendo 1 archivo…',
    );
    return '$_temp0';
  }

  @override
  String localSongsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canciones añadidas',
      one: '1 canción añadida',
    );
    return '$_temp0';
  }

  @override
  String localSongsAlreadyThere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ya estaban',
      one: '1 ya estaba',
    );
    return '$_temp0';
  }

  @override
  String localSongsUnsupported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count formatos no compatibles',
      one: '1 formato no compatible',
    );
    return '$_temp0';
  }

  @override
  String localSongsFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count no se pudieron copiar',
      one: '1 no se pudo copiar',
    );
    return '$_temp0';
  }

  @override
  String get removeLocalSong => 'Quitar de Osound';

  @override
  String get removeLocalSongTitle => '¿Quitar esta canción?';

  @override
  String removeLocalSongMessage(String title) {
    return '\"$title\" se quitará de Osound, de sus playlists y favoritos. El archivo original se queda en tu dispositivo.';
  }

  @override
  String get errorLocalFileMissing =>
      'El archivo de esta canción ya no está en Osound. Vuelve a añadirlo desde Biblioteca → En este dispositivo.';

  @override
  String dataLocalSongsText(String songs, String size) {
    return '$songs de tus propios archivos de música, copiadas en Osound ($size). Se reproducen sin conexión y nunca se envían a ningún sitio. Borrar elimina las copias de Osound (y esas canciones de tus playlists y favoritos), no tus archivos originales.';
  }

  @override
  String get clearLocalSongsTitle =>
      '¿Borrar las canciones de este dispositivo?';

  @override
  String get clearLocalSongsMessage =>
      'Se borran las copias de tus archivos de música hechas por Osound, y esas canciones salen de tus playlists y favoritos. Tus archivos originales no se tocan.';

  @override
  String get localSongsCleared => 'Canciones de este dispositivo borradas';

  @override
  String get infinitePlay => 'Reproducción infinita';

  @override
  String get infinitePlayDesc =>
      'Cuando la cola termina, Osound sigue con canciones similares que aún no has escuchado. Sin efecto si la repetición está activada.';

  @override
  String get transitions => 'Transiciones';

  @override
  String get transitionsOff => 'Desactivadas';

  @override
  String transitionsSummary(int seconds) {
    return 'Fundido $seconds s';
  }

  @override
  String get transitionsSmoothOnly => 'Solo fundidos suaves';

  @override
  String get crossfade => 'Fundido entre canciones';

  @override
  String get crossfadeDesc =>
      'El final de una canción se funde con la siguiente. Se desactiva entre canciones del mismo álbum, para no romper los álbumes pensados sin pausas.';

  @override
  String get crossfadeLength => 'Duración del fundido';

  @override
  String secondsValue(int seconds) {
    return '$seconds s';
  }

  @override
  String get smoothControls => 'Fundidos suaves al reproducir, pausar y saltar';

  @override
  String get smoothControlsDesc =>
      'El sonido sube y baja suavemente en lugar de cortarse de golpe.';

  @override
  String get fadeLength => 'Duración de los fundidos';

  @override
  String millisecondsValue(int ms) {
    return '$ms ms';
  }

  @override
  String get transitionsNote =>
      'El fundido reproduce el final de la canción desde su copia en el dispositivo, que Osound descarga entera al principio de cada canción: sin red ni batería adicionales. Desconectar los auriculares sigue pausando al instante.';

  @override
  String get theme => 'Tema';

  @override
  String get themeStyle => 'Estilo';

  @override
  String get themeClassic => 'Clásico';

  @override
  String get themeClassicDesc =>
      'El tema oscuro de Osound. El negro ahorra batería en pantallas OLED.';

  @override
  String get themeColors => 'Colores';

  @override
  String get themeColorsDesc =>
      'Tus colores de acento y de fondo, oscuros o claros.';

  @override
  String get themeArtwork => 'Sigue la canción';

  @override
  String get themeArtworkDesc =>
      'El color de acento sale de la portada de la canción en curso.';

  @override
  String get themeImage => 'Imagen';

  @override
  String get themeImageDesc =>
      'Una imagen de fondo; los colores de la app salen de ella.';

  @override
  String get themeAccent => 'Color de acento';

  @override
  String get themeOtherColor => 'Otro color';

  @override
  String get themeBackground => 'Fondo';

  @override
  String get themeContrastNote =>
      'Los colores se comprueban: un acento demasiado parecido al fondo se aclara u oscurece para que textos y botones sigan legibles.';

  @override
  String get themePicture => 'Imagen';

  @override
  String get themeBlur => 'Desenfocar la imagen';

  @override
  String get themeBlurDesc =>
      'Las listas se leen mejor sobre una imagen desenfocada.';

  @override
  String get themePictureNote =>
      'La imagen se vela para que el texto siempre se lea bien, y se dibuja una sola vez: los temas no gastan batería extra. Tu foto se copia en el almacenamiento de Osound en este dispositivo y nunca sale de él.';

  @override
  String get themePhotoError => 'No se puede usar esta imagen';

  @override
  String get pictureSakura => 'Cerezos en flor';

  @override
  String get pictureStars => 'Noche estrellada';

  @override
  String get pictureAurora => 'Aurora boreal';

  @override
  String get pictureSunset => 'Atardecer';

  @override
  String get pictureOcean => 'Océano';

  @override
  String get pictureMountains => 'Montañas con niebla';

  @override
  String get pictureYourPhoto => 'Tu foto';

  @override
  String tooManySkips(int seconds) {
    return 'Demasiados saltos rápidos: deja sonar esta canción al menos $seconds s';
  }

  @override
  String get closeIdleDescDesktop =>
      'Predeterminado. Cerrar la ventana mientras suena música la mantiene (la ventana se minimiza); sin música, Osound se cierra';

  @override
  String get closeWindowDescDesktop =>
      'Cerrar la ventana cierra Osound, música incluida';

  @override
  String get closeLeaveDescDesktop =>
      'Minimizar o cerrar la ventana: la música también se detiene';

  @override
  String get updatesNoteDesktop =>
      'Se comprueban al abrir la app (una vez, no continuamente), solo desde el repositorio oficial On55db-F/Osound. En un ordenador, «Descargar» abre la página de la versión: elige el archivo de tu sistema e instálalo sobre la versión actual. Tus favoritos, playlists y ajustes se conservan.';

  @override
  String get updateDesktopKeepsData =>
      'Instala la nueva versión sobre esta: tus favoritos, playlists y ajustes se conservan.';

  @override
  String get downloadUpdate => 'Descargar';

  @override
  String get protUpdatesDesktop =>
      'Solo se buscan en el repositorio oficial, por HTTPS. En un ordenador, Osound nunca instala nada por sí mismo: descargas la nueva versión desde su página.';

  @override
  String get protBackupDesktop =>
      'Los datos de Osound se quedan en su propia carpeta en este ordenador y nunca se envían a la nube. Para mover tu biblioteca, usa el archivo de copia de seguridad en Ajustes.';

  @override
  String get equalizerDesktopNote =>
      'El ecualizador solo funciona en Android por ahora: en ordenadores, el reproductor de Osound aún no aplica efectos de audio.';

  @override
  String get soundDoseDesktop =>
      'En un ordenador, usa el limitador de arriba y mantén un volumen del sistema razonable: la mayoría de los sistemas no miden el nivel de tus auriculares.';

  @override
  String get copyAsText => 'Copiar como texto';

  @override
  String get shareTextCopied => 'Copiado: pégalo en cualquier app o mensaje';

  @override
  String get sourcePipePipeTitle => 'PipePipe';

  @override
  String get sourcePipePipeDesc =>
      'Recomendado. Primero los extractores de PipePipe; las instancias públicas de Invidious solo tras 2 intentos fallidos';

  @override
  String get sourcePipePipeLabel => 'PipePipe · recomendado';

  @override
  String get sourcePipePipeInfo => 'Primero PipePipe, luego Invidious';

  @override
  String get sourcePipePipeInfoDesc =>
      'PipePipe encuentra el sonido en este dispositivo. Si falla dos veces con una canción, una instancia pública de Invidious toma el relevo.';

  @override
  String get sourcePipePipeNotHere =>
      'Por ahora PipePipe solo funciona en Android: en este dispositivo se usan las instancias públicas de Invidious.';

  @override
  String get dataServerPipePipe =>
      'Modo PipePipe: el identificador de la canción que escuchas, enviado a YouTube por PipePipe, desde este dispositivo. Tras 2 intentos fallidos, se envía a una instancia pública de Invidious.';
}
