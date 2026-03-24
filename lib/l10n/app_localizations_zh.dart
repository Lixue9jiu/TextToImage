// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => '图像转数据';

  @override
  String get noCanvas => '没有画布';

  @override
  String get createEmptyCanvas => '创建空画布';

  @override
  String get width => '宽度';

  @override
  String get height => '高度';

  @override
  String get fillColor => '填充颜色';

  @override
  String get textColor => '文本颜色';

  @override
  String get backgroundColor => '背景颜色';

  @override
  String get colorBlack => '黑色';

  @override
  String get colorWhite => '白色';

  @override
  String get colorRed => '红色';

  @override
  String get colorGreen => '绿色';

  @override
  String get colorBlue => '蓝色';

  @override
  String get colorYellow => '黄色';

  @override
  String get colorOrange => '橙色';

  @override
  String get colorPurple => '紫色';

  @override
  String get colorCyan => '青色';

  @override
  String get exportOptionsTitle => '导出选项';

  @override
  String get exportAsImage => '导出为图像';

  @override
  String get exportAsText => '导出为文本';

  @override
  String get exportAsImageSuccess => '图像导出成功！';

  @override
  String get exportAsTextSuccess => '文本导出成功！';

  @override
  String exportFailed(Object error) {
    return '导出失败：$error';
  }

  @override
  String get importOptionsTitle => '导入选项';

  @override
  String get importFromImage => '从图像导入';

  @override
  String get importFromText => '从文本导入';

  @override
  String get defaultFont => '默认';

  @override
  String get loadTTF => '加载 TTF 字体';

  @override
  String get textToImport => '要导入的文本';

  @override
  String get fontFamily => '字体';

  @override
  String get fontSize => '字体大小';

  @override
  String get margin => '边距';

  @override
  String get importFromImageSuccess => '图像导入成功！';

  @override
  String get importFromTextSuccess => '文本导入成功！';

  @override
  String importFailed(Object error) {
    return '导入失败：$error';
  }

  @override
  String get clearCanvas => '清空画布';

  @override
  String get confirmClear => '确定要清空画布吗？';

  @override
  String get useSingleColor => '仅使用背景色和文本色';

  @override
  String get exportAsOneBitText => '导出为 1-bit LED (彩色)';

  @override
  String get exportAsFourBitText => '导出为 4-bit LED (黑白)';

  @override
  String get cancel => '取消';

  @override
  String get confirm => '确定';
}
