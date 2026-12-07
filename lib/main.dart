// ============================================================================
// Aplicación: KapTure_Pro (versión 1.0.0)
// Autor: Licenciado Carlos A. Bolaños Lapinski — EDUPLAY (2026)
// Licencia: Software de código abierto y uso gratuito para el público en general
// bajo licencia GNU General Public License v3.0 (GPL-3.0).
// El logotipo EDUPLAY identifica el proyecto original.
//
// Plataforma objetivo: Linux (Zorin OS / GTK)
// Componentes y licencias de terceros:
// - Flutter SDK (BSD License)
// - Paquete Dart "image" (MIT License)
// - Utilidades del sistema Linux: gnome-screenshot, xdotool, imagemagick, make
// ============================================================================

import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;

void main() {
  runApp(const KapTureProApp());
}

enum CaptureMode {
  fullScreen(
    title: 'Toda la Pantalla',
    subtitle: 'Captura el escritorio completo.',
    icon: Icons.desktop_windows,
    buttonColor: Color(0xFFDC2626),
    shadowColor: Color(0xFF7F1D1D),
    foregroundColor: Colors.white,
  ),
  activeWindow(
    title: 'Captura la Pantalla Activa',
    subtitle: 'Captura solo la ventana activa.',
    icon: Icons.web_asset,
    buttonColor: Color(0xFF16A34A),
    shadowColor: Color(0xFF14532D),
    foregroundColor: Colors.white,
  ),
  mouseRegion(
    title: 'Seleccionar con el Mouse',
    subtitle: 'Selecciona un área con el puntero.',
    icon: Icons.crop,
    buttonColor: Color(0xFF2563EB),
    shadowColor: Color(0xFF1E3A8A),
    foregroundColor: Colors.white,
  ),
  circularCapture(
    title: 'Capturas Circulares',
    subtitle: 'Recorta la selección en círculo.',
    icon: Icons.radio_button_unchecked,
    buttonColor: Color(0xFFEAB308),
    shadowColor: Color(0xFF713F12),
    foregroundColor: Color(0xFF1E293B),
  );

  const CaptureMode({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.buttonColor,
    required this.shadowColor,
    required this.foregroundColor,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color buttonColor;
  final Color shadowColor;
  final Color foregroundColor;
}

class KapTureProApp extends StatelessWidget {
  const KapTureProApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KapTure_Pro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0284C7),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFBAE6FD),
        useMaterial3: true,
      ),
      home: const KapTureHomePage(),
    );
  }
}

class KapTureHomePage extends StatefulWidget {
  const KapTureHomePage({super.key});

  @override
  State<KapTureHomePage> createState() => _KapTureHomePageState();
}

class _KapTureHomePageState extends State<KapTureHomePage> {
  CaptureMode _selectedMode = CaptureMode.fullScreen;
  CaptureMode? _hoveredMode;
  CaptureMode? _pressedMode;
  int _delaySeconds = 0;
  bool _hideWindowDuringCapture = true;
  bool _isCapturing = false;
  String _statusMessage = 'Listo para capturar en KapTure_Pro.';
  String? _lastSavedFile;

  static const String _logoDiskPath =
      '/home/lapinski/Documentos/KapTure_Pro/assets/images/LogoEduplay.png';

  void _log(String msg) {
    stdout.writeln('[KapTure_Pro] $msg');
  }

  void _showHowItWorksDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFFE0F2FE),
        title: const Row(
          children: [
            Icon(Icons.help_outline, color: Color(0xFF0284C7)),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Cómo funciona — KapTure_Pro',
                style: TextStyle(color: Color(0xFF0F172A), fontSize: 18),
              ),
            ),
          ],
        ),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '1. Elige un modo de captura:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
              SizedBox(height: 4),
              Text(
                '• Toda la Pantalla: captura todo el escritorio.\n'
                '• Captura la Pantalla Activa: captura la ventana enfocada.\n'
                '• Seleccionar con el Mouse: arrastra el puntero sobre la zona deseada.\n'
                '• Capturas Circulares: selecciona un área y la recorta en círculo con fondo transparente (.png).',
                style: TextStyle(color: Color(0xFF1E293B), fontSize: 13),
              ),
              SizedBox(height: 12),
              Text(
                '2. Ajustes y guardado:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
              SizedBox(height: 4),
              Text(
                '• Puedes elegir un retraso en segundos (0 a 10 s) y activar o desactivar "Ocultar ventana al capturar".\n'
                '• Todas las imágenes se guardan en formato PNG dentro de tu carpeta de Imágenes en "KapTure_Pro".',
                style: TextStyle(color: Color(0xFF1E293B), fontSize: 13),
              ),
            ],
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  void _showCopyrightDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFFE0F2FE),
        title: const Row(
          children: [
            Icon(Icons.copyright, color: Color(0xFF0284C7)),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Derechos de autor — KapTure_Pro',
                style: TextStyle(color: Color(0xFF0F172A), fontSize: 18),
              ),
            ),
          ],
        ),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Aplicación: KapTure_Pro (versión 1.0.0)',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Autor: Licenciado Carlos A. Bolaños Lapinski — EDUPLAY (2026).',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF0F172A),
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Software de código abierto y uso gratuito para el público en general bajo licencia GNU General Public License v3.0 (GPL-3.0). El logotipo EDUPLAY identifica el proyecto original.',
                style: TextStyle(color: Color(0xFF1E293B)),
              ),
              SizedBox(height: 12),
              Text(
                'Información técnica y licencias:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
              SizedBox(height: 4),
              Text(
                '• Identidad: EDUPLAY\n'
                '• Plataforma objetivo: Linux (Zorin OS / GTK)\n'
                '• Flutter SDK (BSD License)\n'
                '• Paquete Dart "image" (MIT License)\n'
                '• Utilidades del sistema Linux: gnome-screenshot, xdotool, imagemagick, make.',
                style: TextStyle(color: Color(0xFF1E293B), fontSize: 13),
              ),
            ],
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  Widget _buildEduplayLogo() {
    final diskFile = File(_logoDiskPath);
    if (diskFile.existsSync()) {
      return Image.file(
        diskFile,
        height: 252,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => Image.asset(
          'assets/images/LogoEduplay.png',
          height: 252,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => const Text(
            'EDUPLAY',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
        ),
      );
    }

    return Image.asset(
      'assets/images/LogoEduplay.png',
      height: 252,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => const Text(
        'EDUPLAY',
        style: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: Color(0xFF0F172A),
        ),
      ),
    );
  }

  Future<String> _resolveOutputDir() async {
    final home = Platform.environment['HOME'] ?? '/tmp';
    final esDir = Directory('$home/Imágenes');
    final enDir = Directory('$home/Pictures');
    final baseDir = await esDir.exists()
        ? esDir.path
        : (await enDir.exists() ? enDir.path : home);
    return '$baseDir/KapTure_Pro';
  }

  Future<bool> _hasCommand(String cmd) async {
    final res = await Process.run('which', [cmd]);
    return res.exitCode == 0 && res.stdout.toString().trim().isNotEmpty;
  }

  Future<void> _minimizeWindowIfNeeded() async {
    if (!_hideWindowDuringCapture) return;
    if (await _hasCommand('xdotool')) {
      await Process.run('xdotool', ['getactivewindow', 'windowminimize']);
      await Future.delayed(const Duration(milliseconds: 300));
    }
  }

  Future<void> _restoreWindowIfNeeded() async {
    if (!_hideWindowDuringCapture) return;
    if (await _hasCommand('xdotool')) {
      await Process.run('sh', [
        '-c',
        'xdotool search --name "KapTure_Pro" windowactivate 2>/dev/null || true',
      ]);
    }
  }

  Future<ProcessResult> _runCaptureTool({
    required CaptureMode mode,
    required String outputPath,
  }) async {
    final hasGnomeScreenshot = await _hasCommand('gnome-screenshot');
    final hasImport = await _hasCommand('import');
    _log(
      'Herramientas detectadas -> gnome-screenshot: $hasGnomeScreenshot, import: $hasImport',
    );

    if (hasGnomeScreenshot) {
      switch (mode) {
        case CaptureMode.fullScreen:
          return Process.run('gnome-screenshot', ['-f', outputPath]);
        case CaptureMode.activeWindow:
          return Process.run('gnome-screenshot', ['-w', '-f', outputPath]);
        case CaptureMode.mouseRegion:
        case CaptureMode.circularCapture:
          return Process.run('gnome-screenshot', ['-a', '-f', outputPath]);
      }
    }

    if (hasImport) {
      switch (mode) {
        case CaptureMode.fullScreen:
          return Process.run('import', ['-window', 'root', outputPath]);
        case CaptureMode.activeWindow:
          final winRes = await Process.run('xdotool', ['getactivewindow']);
          final winId = winRes.stdout.toString().trim();
          if (winId.isNotEmpty) {
            return Process.run('import', ['-window', winId, outputPath]);
          }
          return Process.run('import', ['-window', 'root', outputPath]);
        case CaptureMode.mouseRegion:
        case CaptureMode.circularCapture:
          return Process.run('import', [outputPath]);
      }
    }

    return ProcessResult(
      -1,
      1,
      '',
      'Falta instalar gnome-screenshot o imagemagick (sudo apt install -y gnome-screenshot xdotool imagemagick).',
    );
  }

  Future<void> _applyCircularMask(String imagePath) async {
    final file = File(imagePath);
    final bytes = await file.readAsBytes();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return;

    final size = math.min(decoded.width, decoded.height);
    final offsetX = ((decoded.width - size) / 2).round();
    final offsetY = ((decoded.height - size) / 2).round();
    final cropped = img.copyCrop(
      decoded,
      x: offsetX,
      y: offsetY,
      width: size,
      height: size,
    );

    final circleImg = img.Image(
      width: size,
      height: size,
      numChannels: 4,
    );

    final radius = size / 2.0;
    final center = radius;

    for (var y = 0; y < size; y++) {
      for (var x = 0; x < size; x++) {
        final dx = x - center;
        final dy = y - center;
        final dist = math.sqrt(dx * dx + dy * dy);
        if (dist <= radius) {
          final px = cropped.getPixel(x, y);
          circleImg.setPixelRgba(
            x,
            y,
            px.r.toInt(),
            px.g.toInt(),
            px.b.toInt(),
            255,
          );
        } else {
          circleImg.setPixelRgba(x, y, 0, 0, 0, 0);
        }
      }
    }

    await file.writeAsBytes(img.encodePng(circleImg));
  }

  Future<void> _onCapturePressed({CaptureMode? modeOverride}) async {
    if (_isCapturing) return;
    final activeMode = modeOverride ?? _selectedMode;

    _log(
      'Clic en capturar -> modo: ${activeMode.name}, retraso: ${_delaySeconds}s',
    );

    setState(() {
      _selectedMode = activeMode;
      _isCapturing = true;
      _statusMessage = _delaySeconds > 0
          ? 'Capturando "${activeMode.title}" en $_delaySeconds s...'
          : 'Ejecutando "${activeMode.title}"...';
    });

    if (_delaySeconds > 0) {
      await Future.delayed(Duration(seconds: _delaySeconds));
    }

    final outputDirPath = await _resolveOutputDir();
    final outDir = Directory(outputDirPath);
    if (!await outDir.exists()) {
      await outDir.create(recursive: true);
    }
    _log('Carpeta de destino: ${outDir.path}');

    final stamp = DateTime.now()
        .toIso8601String()
        .replaceAll(':', '-')
        .split('.')
        .first;
    final targetPath = '${outDir.path}/kapt_${activeMode.name}_$stamp.png';

    await _minimizeWindowIfNeeded();

    try {
      final result = await _runCaptureTool(
        mode: activeMode,
        outputPath: targetPath,
      );

      await _restoreWindowIfNeeded();

      _log('ExitCode: ${result.exitCode}');
      if (result.stdout.toString().trim().isNotEmpty) {
        _log('Stdout: ${result.stdout.toString().trim()}');
      }
      if (result.stderr.toString().trim().isNotEmpty) {
        _log('Stderr: ${result.stderr.toString().trim()}');
      }

      final savedExists = await File(targetPath).exists();
      if (result.exitCode != 0 || !savedExists) {
        final errText = result.stderr.toString().trim();
        setState(() {
          _isCapturing = false;
          _statusMessage = errText.isNotEmpty
              ? 'Error al capturar: $errText'
              : 'No se guardó el archivo en $targetPath.';
        });
        return;
      }

      if (activeMode == CaptureMode.circularCapture) {
        await _applyCircularMask(targetPath);
      }

      _log('Archivo guardado en: $targetPath');
      setState(() {
        _isCapturing = false;
        _lastSavedFile = targetPath;
        _statusMessage = 'Captura guardada correctamente (${activeMode.title}).';
      });
    } catch (e) {
      await _restoreWindowIfNeeded();
      _log('Excepción: $e');
      setState(() {
        _isCapturing = false;
        _statusMessage = 'Excepción durante la captura: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFBAE6FD),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0284C7),
        foregroundColor: Colors.white,
        elevation: 4,
        title: const Row(
          children: [
            Icon(Icons.camera_enhance),
            SizedBox(width: 10),
            Text('KapTure_Pro'),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: _showHowItWorksDialog,
            icon: const Icon(Icons.help_outline, color: Colors.white, size: 18),
            label: const Text(
              'Cómo funciona',
              style: TextStyle(color: Colors.white),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton.icon(
              onPressed: _showCopyrightDialog,
              icon: const Icon(Icons.copyright, color: Colors.white, size: 18),
              label: const Text(
                'Derechos de autor',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
              decoration: BoxDecoration(
                color: const Color(0xFFE0F2FE),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFF0284C7).withValues(alpha: 0.35),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0369A1).withValues(alpha: 0.25),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Center(child: _buildEduplayLogo()),
            ),
            const SizedBox(height: 14),
            const Text(
              'Selecciona una opción de captura',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 10),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 14,
              childAspectRatio: 3.3,
              children: CaptureMode.values.map((mode) {
                final isSelected = mode == _selectedMode;
                final isHovered = mode == _hoveredMode;
                final isPressed = mode == _pressedMode;

                final double blurRadius = isPressed
                    ? 20
                    : (isHovered ? 16 : (isSelected ? 13 : 9));
                final double spreadRadius = isPressed
                    ? 2
                    : (isHovered ? 1.5 : 0.5);
                final Offset shadowOffset = isPressed
                    ? const Offset(0, 9)
                    : (isHovered
                        ? const Offset(0, 7)
                        : const Offset(0, 4));

                return MouseRegion(
                  cursor: _isCapturing
                      ? SystemMouseCursors.basic
                      : SystemMouseCursors.click,
                  onEnter: (_) {
                    if (!_isCapturing) {
                      setState(() => _hoveredMode = mode);
                    }
                  },
                  onExit: (_) {
                    if (_hoveredMode == mode) {
                      setState(() => _hoveredMode = null);
                    }
                    if (_pressedMode == mode) {
                      setState(() => _pressedMode = null);
                    }
                  },
                  child: GestureDetector(
                    onTapDown: _isCapturing
                        ? null
                        : (_) => setState(() => _pressedMode = mode),
                    onTapUp: _isCapturing
                        ? null
                        : (_) {
                            setState(() => _pressedMode = null);
                            _onCapturePressed(modeOverride: mode);
                          },
                    onTapCancel: () {
                      if (_pressedMode == mode) {
                        setState(() => _pressedMode = null);
                      }
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 140),
                      curve: Curves.easeOut,
                      transform: Matrix4.translationValues(
                        0,
                        isPressed ? 2 : (isHovered ? -2 : 0),
                        0,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            mode.buttonColor.withValues(alpha: 1.0),
                            Color.lerp(
                              mode.buttonColor,
                              Colors.black,
                              isPressed ? 0.22 : (isHovered ? 0.08 : 0.14),
                            )!,
                          ],
                        ),
                        border: Border.all(
                          color: isSelected
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.45),
                          width: isSelected ? 2.5 : 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: mode.shadowColor.withValues(
                              alpha: isPressed ? 0.72 : (isHovered ? 0.62 : 0.48),
                            ),
                            blurRadius: blurRadius,
                            spreadRadius: spreadRadius,
                            offset: shadowOffset,
                          ),
                          if (isPressed || isHovered)
                            BoxShadow(
                              color: Colors.black.withValues(
                                alpha: isPressed ? 0.35 : 0.22,
                              ),
                              blurRadius: 14,
                              offset: const Offset(0, 5),
                            ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              mode.icon,
                              size: 26,
                              color: mode.foregroundColor,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  mode.title,
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.bold,
                                    color: mode.foregroundColor,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  mode.subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: mode.foregroundColor.withValues(
                                      alpha: 0.9,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            Card(
              color: const Color(0xFFE0F2FE),
              elevation: 4,
              shadowColor: const Color(0xFF0369A1).withValues(alpha: 0.35),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Wrap(
                  spacing: 24,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Retraso (seg): ',
                          style: TextStyle(color: Color(0xFF0F172A)),
                        ),
                        DropdownButton<int>(
                          value: _delaySeconds,
                          dropdownColor: const Color(0xFFE0F2FE),
                          style: const TextStyle(color: Color(0xFF0F172A)),
                          items: const [0, 2, 3, 5, 10]
                              .map(
                                (sec) => DropdownMenuItem<int>(
                                  value: sec,
                                  child: Text('$sec s'),
                                ),
                              )
                              .toList(),
                          onChanged: _isCapturing
                              ? null
                              : (val) {
                                  if (val != null) {
                                    setState(() => _delaySeconds = val);
                                  }
                                },
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Checkbox(
                          value: _hideWindowDuringCapture,
                          onChanged: _isCapturing
                              ? null
                              : (val) {
                                  setState(() {
                                    _hideWindowDuringCapture = val ?? true;
                                  });
                                },
                        ),
                        const Text(
                          'Ocultar ventana al capturar',
                          style: TextStyle(color: Color(0xFF0F172A)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _statusMessage,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      if (_lastSavedFile != null)
                        Text(
                          'Archivo guardado: $_lastSavedFile',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton.icon(
                  onPressed: _isCapturing ? null : () => _onCapturePressed(),
                  icon: const Icon(Icons.camera_alt),
                  label: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 8,
                    ),
                    child: Text(
                      _isCapturing ? 'Capturando...' : 'Capturar ahora',
                      style: const TextStyle(fontSize: 15),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}