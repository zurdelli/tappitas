// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String capsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapas',
      one: '1 chapa',
      zero: 'Ninguna chapa',
    );
    return '$_temp0';
  }

  @override
  String get search => 'Buscar';

  @override
  String get statistics => 'Estadísticas';

  @override
  String get settings => 'Ajustes';

  @override
  String get addCap => 'Añadir chapa';

  @override
  String get newCap => 'Nueva chapa';

  @override
  String get editCap => 'Editar chapa';

  @override
  String get sortBy => 'Ordenar por';

  @override
  String get sortAdded => 'Últimas añadidas';

  @override
  String get viewGrid => 'Ver en cuadrícula';

  @override
  String get viewList => 'Ver en lista';

  @override
  String get emptyTitle => 'Tu colección empieza aquí';

  @override
  String get emptyBody => 'Añade tu primera chapa con una foto.';

  @override
  String get loadError => 'No se pudo abrir la colección';

  @override
  String optimizing(int done, int total) {
    return 'Optimizando fotos: $done de $total';
  }

  @override
  String get noName => 'Sin nombre';

  @override
  String get brewery => 'Cervecería';

  @override
  String get model => 'Modelo o texto';

  @override
  String get country => 'País';

  @override
  String get type => 'Tipo';

  @override
  String get color => 'Color';

  @override
  String get date => 'Fecha';

  @override
  String get place => 'Lugar';

  @override
  String get rating => 'Valoración';

  @override
  String get favourite => 'Favorita';

  @override
  String get favourites => 'Favoritas';

  @override
  String get addFavourite => 'Añadir a favoritas';

  @override
  String get removeFavourite => 'Quitar de favoritas';

  @override
  String get none => 'Ninguno';

  @override
  String get save => 'Guardar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Borrar';

  @override
  String get edit => 'Editar';

  @override
  String get clear => 'Quitar';

  @override
  String get clearAll => 'Quitar todo';

  @override
  String get deleteCapTitle => '¿Borrar esta chapa?';

  @override
  String get deleteCapBody => 'No se puede deshacer.';

  @override
  String get photoAdd => 'Añadir foto';

  @override
  String get photoChange => 'Cambiar foto';

  @override
  String get camera => 'Cámara';

  @override
  String get gallery => 'Galería';

  @override
  String get crop => 'Recortar';

  @override
  String get photoRequired => 'Añade una foto para guardar la chapa';

  @override
  String get photoError => 'No se pudo cargar la foto';

  @override
  String get saveError => 'No se pudo guardar el cambio';

  @override
  String alreadyHave(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ya tienes $count parecidas',
      one: 'Ya tienes 1 parecida',
    );
    return '$_temp0';
  }

  @override
  String get findCountry => 'Buscar la cervecería en Google';

  @override
  String get breweryRequired => 'Escribe antes la cervecería';

  @override
  String get useLocation => 'Usar mi ubicación';

  @override
  String get locationError => 'No se pudo obtener la ubicación';

  @override
  String get discardTitle => '¿Descartar los cambios?';

  @override
  String get discard => 'Descartar';

  @override
  String get keepEditing => 'Seguir editando';

  @override
  String get searchHint => 'Cervecería, modelo, lugar…';

  @override
  String get year => 'Año';

  @override
  String get noResults => 'Ninguna chapa coincide con la búsqueda';

  @override
  String get countries => 'Países';

  @override
  String get breweries => 'Cervecerías';

  @override
  String get colors => 'Colores';

  @override
  String get types => 'Tipos';

  @override
  String get years => 'Años';

  @override
  String get places => 'Lugares';

  @override
  String get caps => 'Chapas';

  @override
  String get seeAll => 'Ver todo';

  @override
  String get statsEmpty => 'Añade chapas para ver tus estadísticas';

  @override
  String get theme => 'Tema';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get backup => 'Copia de seguridad';

  @override
  String get exportTitle => 'Exportar colección';

  @override
  String get exportBody => 'Guarda una copia donde elijas';

  @override
  String get importTitle => 'Importar colección';

  @override
  String get importBody => 'Sustituye la colección actual por una copia';

  @override
  String importConfirm(int count) {
    return 'Tus $count chapas actuales se sustituirán por las del archivo.';
  }

  @override
  String get importAction => 'Elegir archivo';

  @override
  String get exportDone => 'Colección exportada';

  @override
  String get exportError => 'No se pudo exportar la colección';

  @override
  String get importDone => 'Colección importada';

  @override
  String get importError => 'El archivo no es una copia válida';

  @override
  String get dangerZone => 'Zona de peligro';

  @override
  String get deleteAll => 'Borrar toda la colección';

  @override
  String deleteAllBody(int count) {
    return 'Se borrarán las $count chapas. Exporta antes una copia si quieres conservarlas.';
  }

  @override
  String get deleteAllAgain => '¿Seguro del todo?';

  @override
  String get deleteAllDone => 'Colección borrada';

  @override
  String get continueAction => 'Continuar';

  @override
  String get about => 'Acerca de';

  @override
  String version(String version) {
    return 'Versión $version';
  }

  @override
  String get aboutBody =>
      'Tappitas te ayuda a catalogar y consultar tu colección de chapas.';

  @override
  String get aboutPrivacy =>
      'Tu colección se guarda en tu dispositivo: sin cuentas, sin anuncios.';

  @override
  String get privacyPolicy => 'Política de privacidad';

  @override
  String get contact => 'Contacto';

  @override
  String get licenses => 'Licencias';

  @override
  String get developedBy => 'Desarrollado por Zurdelli';

  @override
  String get linkError => 'No se pudo abrir el enlace';

  @override
  String get colorPink => 'Rosa';

  @override
  String get colorRed => 'Rojo';

  @override
  String get colorPurple => 'Morado';

  @override
  String get colorBlue => 'Azul';

  @override
  String get colorLightBlue => 'Azul claro';

  @override
  String get colorGreen => 'Verde';

  @override
  String get colorYellow => 'Amarillo';

  @override
  String get colorGold => 'Dorado';

  @override
  String get colorOrange => 'Naranja';

  @override
  String get colorBrown => 'Marrón';

  @override
  String get colorBeige => 'Beis';

  @override
  String get colorWhite => 'Blanco';

  @override
  String get colorGrey => 'Gris';

  @override
  String get colorBlack => 'Negro';

  @override
  String get typeAmber => 'Ámbar (Dubbel, Tripel)';

  @override
  String get typeRed => 'Roja';

  @override
  String get typeAlcoholFree => 'Sin alcohol';

  @override
  String get typeSoftDrink => 'Refresco';

  @override
  String get typeWater => 'Agua';

  @override
  String get typeCider => 'Sidra';

  @override
  String get typeOther => 'Otro';
}
