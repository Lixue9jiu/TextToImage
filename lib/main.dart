import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'dart:math';

import 'package:text_to_image/l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: DrawingScreen(),
      localizationsDelegates: [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: [
        Locale('en'),
        Locale('zh'),
      ],
    );
  }
}

class DrawingScreen extends StatefulWidget {
  const DrawingScreen({super.key});

  @override
  State<DrawingScreen> createState() => _DrawingScreenState();
}

enum Tool {
  black,
  white,
  cyan,
  red,
  blue,
  yellow,
  green,
  orange,
  purple,
  pan,
}

enum MyColors {
  black(0, 0, 0),
  white(255, 255, 255),
  cyan(0, 255, 255),
  red(255, 0, 0),
  blue(0, 0, 255),
  yellow(255, 255, 0),
  green(0, 255, 0),
  orange(255, 165, 0),
  purple(128, 0, 128);

  final int r;
  final int g;
  final int b;

  const MyColors(this.r, this.g, this.b);

  img.ColorRgb8 toColor() => img.ColorRgb8(r, g, b);

  Color toFlutterColor() => Color.fromARGB(255, r, g, b);
}

extension MyColorLocalization on MyColors {
  String localized(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    switch (this) {
      case MyColors.black:
        return loc.colorBlack;
      case MyColors.white:
        return loc.colorWhite;
      case MyColors.cyan:
        return loc.colorCyan;
      case MyColors.red:
        return loc.colorRed;
      case MyColors.blue:
        return loc.colorBlue;
      case MyColors.yellow:
        return loc.colorYellow;
      case MyColors.green:
        return loc.colorGreen;
      case MyColors.orange:
        return loc.colorOrange;
      case MyColors.purple:
        return loc.colorPurple;
    }
  }
}

extension ToolColorExtension on Tool {
  MyColors toMyColor() {
    switch (this) {
      case Tool.black:
        return MyColors.black;
      case Tool.white:
        return MyColors.white;
      case Tool.cyan:
        return MyColors.cyan;
      case Tool.red:
        return MyColors.red;
      case Tool.blue:
        return MyColors.blue;
      case Tool.yellow:
        return MyColors.yellow;
      case Tool.green:
        return MyColors.green;
      case Tool.orange:
        return MyColors.orange;
      case Tool.purple:
        return MyColors.purple;
      case Tool.pan:
        return MyColors.white; // not used
    }
  }
}

class _DrawingScreenState extends State<DrawingScreen> {
  img.Image? canvasImage;

  Map<String, String?> availableFonts = {};

  String selectedFontFamily = "Default";

  Tool currentTool = Tool.black;
  MyColors get currentColor {
    return currentTool.toMyColor();
  }

  @override
  void initState() {
    super.initState();
    createEmptyCanvas(16, 16);
  }

  void createEmptyCanvas(int width, int height, [MyColors fillColor = MyColors.white]) {
    final image = img.Image(width: width, height: height);
    img.fill(image, color: fillColor.toColor());

    setState(() {
      canvasImage = image;
    });
  }

  void cycleTool() {
    showModalBottomSheet(
      context: context,
      builder: (_) => GridView.extent(
        maxCrossAxisExtent: 80,
        shrinkWrap: true,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        padding: const EdgeInsets.all(8),
        childAspectRatio: 1,
        children: Tool.values.map((tool) {
          return GestureDetector(
            onTap: () {
              setState(() => currentTool = tool);
              Navigator.pop(context);
            },
            child: Center(
              child: SizedBox(
                width: 36,
                height: 36,
                child: tool == Tool.pan
                    ? const Icon(Icons.pan_tool, size: 28)
                    : Container(
                        decoration: BoxDecoration(
                          color: tool.toMyColor().toFlutterColor(),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.black),
                        ),
                      ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  void drawPixel(Offset localPosition, Size baseSize) {
    if (canvasImage == null) return;

    final Offset scenePosition = localPosition;

    double pixelWidth =
        baseSize.width / canvasImage!.width;
    double pixelHeight =
        baseSize.height / canvasImage!.height;

    int x = (scenePosition.dx / pixelWidth).floor();
    int y = (scenePosition.dy / pixelHeight).floor();

    if (x >= 0 &&
        y >= 0 &&
        x < canvasImage!.width &&
        y < canvasImage!.height) {
      canvasImage!.setPixel(
        x,
        y,
        currentColor.toColor(),
      );

      setState(() {});
    }
  }

  MyColors findClosestColor(int r, int g, int b, [List<MyColors> palette = MyColors.values]) {
    MyColors closest = MyColors.black;
    int minDistance = 1 << 62; // large number

    for (final color in palette) {
      final int dr = r - color.r;
      final int dg = g - color.g;
      final int db = b - color.b;

      final int distance = dr * dr + dg * dg + db * db;

      if (distance < minDistance) {
        minDistance = distance;
        closest = color;
      }
    }

    return closest;
  }

  void clipImageToPalette(img.Image image, [List<MyColors> palette = MyColors.values]) {
    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        final pixel = image.getPixel(x, y);

        final int r = pixel.r.toInt();
        final int g = pixel.g.toInt();
        final int b = pixel.b.toInt();

        final MyColors nearest = findClosestColor(r, g, b, palette);

        image.setPixelRgb(x, y, nearest.r, nearest.g, nearest.b);
      }
    }
  }

  Future<void> importImage() async {
    FilePickerResult? result =
        await FilePicker.platform.pickFiles(type: FileType.image);

    if (result == null) return;

    File file = File(result.files.single.path!);
    Uint8List bytes = await file.readAsBytes();
    img.Image? decoded = img.decodeImage(bytes);

    if (decoded != null) {
      clipImageToPalette(decoded);
      setState(() {
        canvasImage = decoded;
      });
    }
  }

  Future<void> loadTtfFont(BuildContext context, Function refreshDialog) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['ttf'],
      withData: true,
    );

    if (result == null) return;

    final file = result.files.single;
    final bytes = file.bytes;

    if (bytes == null) return;

    final fontFamilyName = file.name; // Use filename as family

    final loader = FontLoader(fontFamilyName);
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
    await loader.load();

    // ✅ Add to font map
    availableFonts[fontFamilyName] = fontFamilyName;

    selectedFontFamily = fontFamilyName;

    setState(() {});
    refreshDialog();
  }

  DropdownButtonFormField<MyColors> buildColorDropdown(String label, MyColors defaultColor, Function(MyColors) onChanged) {
    return DropdownButtonFormField<MyColors>(
      initialValue: defaultColor,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(),
      ),
      items: MyColors.values.map((color) {
        return DropdownMenuItem(
          value: color,
          child: Row(
            children: [
              Container(
                width: 16,
                height: 16,
                color: color.toFlutterColor(),
              ),
              const SizedBox(width: 8),
              Text(color.localized(context)),
            ],
          ),
        );
      }).toList(),
      onChanged: (value) {
        onChanged(value!);
      },
    );
  }

  Future<void> createImportTextDialog() {
    final loc = AppLocalizations.of(context)!;

    final textController = TextEditingController();
    final marginController = TextEditingController(text: "1");
    final fontSizeController = TextEditingController(text: "14");

    bool blackAndWhite = true;
    MyColors textColor = MyColors.white;
    MyColors backgroundColor = MyColors.black;

    if (availableFonts.isEmpty) {
      availableFonts[loc.defaultFont] = null;
      selectedFontFamily = loc.defaultFont;
    }

    return showDialog<void>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(loc.importFromText),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    // ✅ Text
                    TextField(
                      controller: textController,
                      maxLines: 2,
                      decoration: InputDecoration(
                        labelText: loc.textToImport,
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // ✅ Font dropdown
                    DropdownButtonFormField<String>(
                      initialValue: selectedFontFamily,
                      decoration: InputDecoration(
                        labelText: loc.fontFamily,
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        ...availableFonts.keys.map((fontName) {
                          return DropdownMenuItem(
                            value: fontName,
                            child: Text(fontName),
                          );
                        }),

                        DropdownMenuItem(
                          value: "__load_ttf__",
                          child: Text(loc.loadTTF),
                        ),
                      ],
                      onChanged: (value) async {
                        if (value == "__load_ttf__") {
                          await loadTtfFont(context, () {
                            setDialogState(() {});
                          });
                        } else {
                          setDialogState(() {
                            selectedFontFamily = value!;
                          });
                        }
                      },
                    ),

                    const SizedBox(height: 16),

                    // ✅ Font Size Dropdown
                    TextField(
                      controller: fontSizeController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: loc.fontSize,
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // ✅ Margin input
                    TextField(
                      controller: marginController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: loc.margin,
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // ✅ Text Color
                    buildColorDropdown(loc.textColor, textColor, (value) {
                      setDialogState(() {
                        textColor = value;
                      });
                    }),

                    const SizedBox(height: 16),

                    // ✅ Background Color
                    buildColorDropdown(loc.backgroundColor, backgroundColor, (value) {
                      setDialogState(() {
                        backgroundColor = value;
                      });
                    }),

                    const SizedBox(height: 16),

                    // ✅ Black & White
                    CheckboxListTile(
                      value: blackAndWhite,
                      onChanged: (value) {
                        setDialogState(() {
                          blackAndWhite = value ?? true;
                        });
                      },
                      title: Text(loc.useSingleColor),
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(loc.cancel),
                ),
                TextButton(
                  onPressed: () {
                    final int margin =
                        int.tryParse(marginController.text) ?? 1;
                    final int fontSize = int.tryParse(fontSizeController.text) ?? 14;

                    importText(
                      textController.text,
                      selectedFontFamily,
                      textColor,
                      backgroundColor,
                      blackAndWhite,
                      fontSize,
                      margin,
                    );

                    Navigator.pop(context);
                  },
                  child: Text(loc.confirm),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> importText(
    String text,
    String fontFamily,
    MyColors textColor,
    MyColors backgroundColor,
    [bool singleColor = false,
    int fontSize = 14,
    int margin = 1]
  ) async {
    if (text.isEmpty) return;

    createEmptyCanvas(256, 128, backgroundColor); // temporary canvas for measuring text

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    final width = canvasImage!.width.toDouble();
    final height = canvasImage!.height.toDouble();

    // ✅ Draw background
    final bgPaint = Paint()
      ..color = backgroundColor.toFlutterColor();

    canvas.drawRect(
      Rect.fromLTWH(0, 0, width, height),
      bgPaint,
    );

    // ✅ Setup TextPainter
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: fontSize.toDouble(),
          color: textColor.toFlutterColor(),
          fontFamily: availableFonts[fontFamily], // works with any TTF
        ),
      ),
      textDirection: TextDirection.ltr,
    );

    textPainter.layout(
      maxWidth: width - (margin * 2),
    );

    // ✅ Paint text with margin
    textPainter.paint(
      canvas,
      Offset(margin.toDouble(), margin.toDouble()),
    );

    // ✅ Convert to ui.Image
    final picture = recorder.endRecording();
    final uiImage = await picture.toImage(
      width.toInt(),
      height.toInt(),
    );

    final byteData =
        await uiImage.toByteData(format: ui.ImageByteFormat.rawRgba);

    if (byteData == null) return;

    // ✅ Convert to package:image
    final img.Image newImage = img.Image.fromBytes(
      width: width.toInt(),
      height: height.toInt(),
      bytes: byteData.buffer,
      order: img.ChannelOrder.rgba,
    );

    if (singleColor) {
      clipImageToPalette(newImage, [textColor, backgroundColor]);
    } else {
      clipImageToPalette(newImage);
    }
    
    // ✅ Step 2: Detect bounding box
    int minX = newImage.width;
    int minY = newImage.height;
    int maxX = 0;
    int maxY = 0;

    for (int y = 0; y < newImage.height; y++) {
      for (int x = 0; x < newImage.width; x++) {
        final pixel = newImage.getPixel(x, y);

        if (!(pixel.r == backgroundColor.r && pixel.g == backgroundColor.g && pixel.b == backgroundColor.b)) {
          if (x < minX) minX = x;
          if (y < minY) minY = y;
          if (x > maxX) maxX = x;
          if (y > maxY) maxY = y;
        }
      }
    }

    if (maxX <= minX || maxY <= minY) return;

    // ✅ Apply margin safely
    minX = max(0, minX - margin);
    minY = max(0, minY - margin);
    maxX = min(newImage.width - 1, maxX + margin);
    maxY = min(newImage.height - 1, maxY + margin);

    // ✅ Step 3: Crop to exact bounding box
    final cropped = img.copyCrop(
      newImage,
      x: minX,
      y: minY,
      width: maxX - minX + 1,
      height: maxY - minY + 1,
    );

    setState(() {
      canvasImage = cropped;
    });
  }

  Future<void> exportDialog(
    String exportText,
  ) {
    final loc = AppLocalizations.of(context)!;
    return showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: Text(loc.exportAsTextSuccess),
          content: SizedBox(
            width: double.maxFinite,
            child: TextField(
              controller: TextEditingController(text: exportText),
              readOnly: true,
              enableInteractiveSelection: true,
              maxLines: null,
              style: const TextStyle(fontFamily: "Courier New", fontSize: 14),
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(loc.confirm),
            ),
          ],
        );
      },
    );
  }
    
  Future<void> createCanvasDialog() {
    final loc = AppLocalizations.of(context)!;
    final widthController = TextEditingController(text: "16");
    final heightController = TextEditingController(text: "16");

    MyColors backgroundColor = MyColors.black;

    return showDialog<void>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) { // ✅ This defines it
            return AlertDialog(
              title: Text(loc.createEmptyCanvas),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: widthController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(labelText: loc.width),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: heightController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(labelText: loc.height),
                  ),
                  const SizedBox(height: 16),

                  // ✅ Background Color
                  buildColorDropdown(loc.fillColor, backgroundColor, (color) {
                    setDialogState(() {
                      backgroundColor = color;
                    });
                  }),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel"),
                ),
                TextButton(
                  onPressed: () {
                    final width = int.tryParse(widthController.text) ?? 0;
                    final height = int.tryParse(heightController.text) ?? 0;

                    if (width > 0 && height > 0) {
                      createEmptyCanvas(width, height, backgroundColor);
                    }

                    Navigator.pop(context);
                  },
                  child: const Text("Create"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  
  final Map<img.ColorRgb8, String> colorMap = {
    MyColors.black.toColor(): "0", // black,
    MyColors.white.toColor(): "8", // white,
    MyColors.cyan.toColor(): "9", // cyan,
    MyColors.red.toColor(): "A", // red,
    MyColors.blue.toColor(): "B", // blue,
    MyColors.yellow.toColor(): "C", // yellow,
    MyColors.green.toColor(): "D", // green,
    MyColors.orange.toColor(): "E", // orange,
    MyColors.purple.toColor(): "F", // purple,
  };

  void showExportOptions() {
    final loc = AppLocalizations.of(context)!;

    showModalBottomSheet(
      context: context,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: Text(loc.exportAsOneBitText),
            onTap: () {
              Navigator.pop(context);
              final StringBuffer buffer = StringBuffer();
              for (int y = 0; y < canvasImage!.height; y++) {
                for (int x = 0; x < canvasImage!.width; x++) {
                  final pixel = canvasImage!.getPixel(x, y);
                  buffer.write(colorMap[img.ColorRgb8(pixel.r.toInt(), pixel.g.toInt(), pixel.b.toInt())] ?? pixel);
                }
                buffer.writeln();
              }
              exportDialog(buffer.toString());
            },
          ),
          ListTile(
            title: Text(loc.exportAsFourBitText),
            onTap: () {
              Navigator.pop(context);
              final StringBuffer buffer = StringBuffer();
              int currentPixel = 0;
              for (int y0 = 0; y0 < canvasImage!.height; y0 += 2) {
                for (int x0 = 0; x0 < canvasImage!.width; x0 += 2) {
                  for (int y = y0; y < y0 + 2 && y < canvasImage!.height; y++) {
                    for (int x = x0; x < x0 + 2 && x < canvasImage!.width; x++) {
                      final pixel = canvasImage!.getPixel(x, y);
                      if (pixel.r != 0 || pixel.g != 0 || pixel.b != 0) {
                        currentPixel |= ((x % 2 == 0) ? 1 : 2) << ((y % 2 == 0) ? 0 : 2);
                      }
                      if ((y % 2 == 1 || y == canvasImage!.height - 1) && (x % 2 == 1 || x == canvasImage!.width - 1)) {
                        buffer.write(currentPixel.toRadixString(16).toUpperCase());
                        currentPixel = 0;
                        if (x == canvasImage!.width - 1) {
                          buffer.writeln();
                        }
                      }
                    }
                  }
                }
              }
              exportDialog(buffer.toString());
            },
          ),
        ],
      ),
    );
  }

  void showImportOptions() {
    final loc = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: Text(loc.createEmptyCanvas),
            onTap: () {
              Navigator.pop(context);
              createCanvasDialog();
            },
          ),
          ListTile(
            title: Text(loc.importFromText),
            onTap: () {
              Navigator.pop(context);
              createImportTextDialog();
            },
          ),
          ListTile(
            title: Text(loc.importFromImage),
            onTap: () {
              Navigator.pop(context);
              importImage();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCircleButton({
    Icon? icon,
    Color? color,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: 48,
      height: 48,
      child: FloatingActionButton(
        onPressed: onPressed,
        child: icon ??
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.black),
              ),
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(loc.appTitle, style: TextStyle(color: Colors.white)), backgroundColor: Colors.indigo),
      body: Stack(
        children: [
          // ✅ Canvas layer
          Positioned.fill(
            child: LayoutBuilder(
              builder: (context, constraints) {
                if (canvasImage == null) {
                  return Center(child: Text(loc.noCanvas));
                }

                final imageAspect =
                    canvasImage!.width / canvasImage!.height;

                double availableWidth = constraints.maxWidth;
                double availableHeight = constraints.maxHeight;

                double displayWidth = availableWidth;
                double displayHeight = displayWidth / imageAspect;

                if (displayHeight > availableHeight) {
                  displayHeight = availableHeight;
                  displayWidth = displayHeight * imageAspect;
                }

                final baseSize = Size(displayWidth, displayHeight);

                return InteractiveViewer(
                  minScale: 0.5,
                  maxScale: 10.0,
                  panEnabled: currentTool == Tool.pan,
                  scaleEnabled: currentTool == Tool.pan,
                  boundaryMargin: const EdgeInsets.symmetric(horizontal: 96),
                  child: Center(
                    child: Listener(
                      behavior: HitTestBehavior.opaque,
                      onPointerDown: (event) {
                        if (currentTool != Tool.pan) {
                          drawPixel(event.localPosition, baseSize);
                        }
                      },
                      onPointerMove: (event) {
                        if (currentTool != Tool.pan) {
                          drawPixel(event.localPosition, baseSize);
                        }
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: ClipRect(
                          child: CustomPaint(
                            size: baseSize,
                            painter: PixelPainter(canvasImage),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // ✅ Floating Buttons Layer
          Positioned(
            bottom: 24,
            right: 24,
            child: Column(
              children: [
                _buildCircleButton(
                  icon: currentTool == Tool.pan
                      ? const Icon(Icons.pan_tool, size: 24)
                      : null,
                  color: currentTool == Tool.pan
                      ? null
                      : currentColor.toFlutterColor(),
                  onPressed: cycleTool,
                ),
                const SizedBox(height: 16),
                _buildCircleButton(
                  icon: const Icon(Icons.add, size: 24),
                  onPressed: showImportOptions,
                ),
                const SizedBox(height: 16),
                _buildCircleButton(
                  icon: const Icon(Icons.save_alt, size: 24),
                  onPressed: showExportOptions,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PixelPainter extends CustomPainter {
  final img.Image? image;

  PixelPainter(this.image);

  @override
  void paint(Canvas canvas, Size size) {
    if (image == null) return;

    double pixelWidth = size.width / image!.width;
    double pixelHeight = size.height / image!.height;

    final paint = Paint()
      ..style = PaintingStyle.fill
      ..isAntiAlias = false;

    for (int y = 0; y < image!.height; y++) {
      for (int x = 0; x < image!.width; x++) {
        final pixel = image!.getPixel(x, y);

        paint.color = Color.fromARGB(
          255,
          pixel.r.toInt(),
          pixel.g.toInt(),
          pixel.b.toInt(),
        );

        canvas.drawRect(
          Rect.fromLTWH(
            x * pixelWidth,
            y * pixelHeight,
            pixelWidth,
            pixelHeight,
          ),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}