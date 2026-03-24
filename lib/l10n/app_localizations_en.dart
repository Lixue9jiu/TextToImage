// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Text to Image';

  @override
  String get noCanvas => 'No Canvas';

  @override
  String get createEmptyCanvas => 'Create Empty Canvas';

  @override
  String get width => 'Width';

  @override
  String get height => 'Height';

  @override
  String get fillColor => 'Fill Color';

  @override
  String get textColor => 'Text Color';

  @override
  String get backgroundColor => 'Background Color';

  @override
  String get colorBlack => 'Black';

  @override
  String get colorWhite => 'White';

  @override
  String get colorRed => 'Red';

  @override
  String get colorGreen => 'Green';

  @override
  String get colorBlue => 'Blue';

  @override
  String get colorYellow => 'Yellow';

  @override
  String get colorOrange => 'Orange';

  @override
  String get colorPurple => 'Purple';

  @override
  String get colorCyan => 'Cyan';

  @override
  String get exportOptionsTitle => 'Export Options';

  @override
  String get exportAsImage => 'Export as Image';

  @override
  String get exportAsText => 'Export as Text';

  @override
  String get exportAsImageSuccess => 'Image exported successfully!';

  @override
  String get exportAsTextSuccess => 'Text exported successfully!';

  @override
  String exportFailed(Object error) {
    return 'Export failed: $error';
  }

  @override
  String get importOptionsTitle => 'Import Options';

  @override
  String get importFromImage => 'Import from Image';

  @override
  String get importFromText => 'Import from Text';

  @override
  String get defaultFont => 'Default';

  @override
  String get loadTTF => 'Load TTF Font';

  @override
  String get textToImport => 'Text to Import';

  @override
  String get fontFamily => 'Font';

  @override
  String get fontSize => 'Font Size';

  @override
  String get margin => 'Margin';

  @override
  String get importFromImageSuccess => 'Image imported successfully!';

  @override
  String get importFromTextSuccess => 'Text imported successfully!';

  @override
  String importFailed(Object error) {
    return 'Import failed: $error';
  }

  @override
  String get clearCanvas => 'Clear Canvas';

  @override
  String get confirmClear => 'Are you sure you want to clear the canvas?';

  @override
  String get useSingleColor => 'Use only background and text colors';

  @override
  String get exportAsOneBitText => 'Export as 1-bit LED (Colored)';

  @override
  String get exportAsFourBitText => 'Export as 4-bit LED (Black & White)';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';
}
