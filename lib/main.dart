import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ColorMixApp());
}

class ColorMixApp extends StatelessWidget {
  const ColorMixApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF6750A4);
    return MaterialApp(
      title: 'ColorMix',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.light),
        scaffoldBackgroundColor: const Color(0xFFF8F7FC),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.dark),
      ),
      themeMode: ThemeMode.system,
      home: const ColorStudioPage(),
    );
  }
}

class ColorStudioPage extends StatefulWidget {
  const ColorStudioPage({super.key});

  @override
  State<ColorStudioPage> createState() => _ColorStudioPageState();
}

class _ColorStudioPageState extends State<ColorStudioPage> {
  final _hexController = TextEditingController();
  final List<Color> _colors = <Color>[
    const Color(0xFF6750A4),
    const Color(0xFF03A9F4),
  ];
  final List<Color> _savedMixes = <Color>[];
  Color? _mixedColor;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSavedMixes();
    _mixColors();
  }

  @override
  void dispose() {
    _hexController.dispose();
    super.dispose();
  }

  Future<void> _loadSavedMixes() async {
    final prefs = await SharedPreferences.getInstance();
    final values = prefs.getStringList('saved_mixes') ?? <String>[];
    if (!mounted) return;
    setState(() {
      _savedMixes
        ..clear()
        ..addAll(values.map(_tryParseHex).whereType<Color>());
    });
  }

  Future<void> _persistSavedMixes() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('saved_mixes', _savedMixes.map(_toHex).toList());
  }

  Color? _tryParseHex(String value) {
    final normalized = value.trim().replaceFirst('#', '');
    if (!RegExp(r'^(?:[0-9a-fA-F]{6}|[0-9a-fA-F]{8})$').hasMatch(normalized)) {
      return null;
    }
    final withAlpha = normalized.length == 6 ? 'FF$normalized' : normalized;
    return Color(int.parse(withAlpha, radix: 16));
  }

  String _toHex(Color color) =>
      '#${color.toARGB32().toRadixString(16).substring(2).toUpperCase()}';

  String _toRgb(Color color) =>
      'RGB(${(color.r * 255).round()}, ${(color.g * 255).round()}, ${(color.b * 255).round()})';

  void _addColor([Color? picked]) {
    final color = picked ?? _tryParseHex(_hexController.text);
    if (color == null) {
      setState(() => _error = 'Enter a valid HEX value, such as #6750A4.');
      return;
    }
    if (_colors.length >= 5) {
      setState(() => _error = 'You can mix up to 5 colors.');
      return;
    }
    setState(() {
      _colors.add(color);
      _hexController.clear();
      _error = null;
      _mixColors();
    });
  }

  Future<void> _pickColor() async {
    var selected = const Color(0xFF6750A4);
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          final hsv = HSVColor.fromColor(selected);
          return AlertDialog(
            title: const Text('Choose a color'),
            content: SizedBox(
              width: 340,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: 76,
                    decoration: BoxDecoration(
                      color: selected,
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  const SizedBox(height: 18),
                  _pickerSlider(
                    context,
                    label: 'Hue',
                    value: hsv.hue,
                    max: 360,
                    onChanged: (value) => setDialogState(() {
                      selected = hsv.withHue(value).toColor();
                    }),
                  ),
                  _pickerSlider(
                    context,
                    label: 'Saturation',
                    value: hsv.saturation,
                    max: 1,
                    onChanged: (value) => setDialogState(() {
                      selected = hsv.withSaturation(value).toColor();
                    }),
                  ),
                  _pickerSlider(
                    context,
                    label: 'Brightness',
                    value: hsv.value,
                    max: 1,
                    onChanged: (value) => setDialogState(() {
                      selected = hsv.withValue(value).toColor();
                    }),
                  ),
                  const SizedBox(height: 8),
                  Text(_toHex(selected), style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  _addColor(selected);
                },
                child: const Text('Add color'),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _pickerSlider(
    BuildContext context, {
    required String label,
    required double value,
    required double max,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelLarge),
        Slider(value: value.clamp(0, max).toDouble(), min: 0, max: max, onChanged: onChanged),
      ],
    );
  }

  void _mixColors() {
    if (_colors.isEmpty) {
      _mixedColor = null;
      return;
    }
    double toLinear(double value) =>
        value <= 0.04045 ? value / 12.92 : math.pow((value + 0.055) / 1.055, 2.4).toDouble();
    double toSrgb(double value) =>
        value <= 0.0031308 ? value * 12.92 : 1.055 * math.pow(value, 1 / 2.4).toDouble() - 0.055;

    final r = _colors.map((c) => toLinear(c.r)).reduce((a, b) => a + b) / _colors.length;
    final g = _colors.map((c) => toLinear(c.g)).reduce((a, b) => a + b) / _colors.length;
    final b = _colors.map((c) => toLinear(c.b)).reduce((a, b) => a + b) / _colors.length;
    _mixedColor = Color.from(
      alpha: 1,
      red: toSrgb(r).clamp(0.0, 1.0).toDouble(),
      green: toSrgb(g).clamp(0.0, 1.0).toDouble(),
      blue: toSrgb(b).clamp(0.0, 1.0).toDouble(),
    );
  }

  List<Color> _palette(double offset) {
    final base = HSVColor.fromColor(_mixedColor ?? _colors.first);
    return List<Color>.generate(
      5,
      (index) => base.withHue((base.hue + offset + (index - 2) * 12 + 360) % 360)
          .withSaturation((base.saturation * (0.72 + (index % 3) * 0.12)).clamp(0.25, 1.0))
          .withValue((base.value * (0.78 + (index % 4) * 0.07)).clamp(0.35, 1.0))
          .toColor(),
    );
  }

  String _harmonyName() {
    if (_colors.length < 2) return 'Add colors to analyze your mix.';

    // Ignore near-neutral colors: their hue is not perceptually meaningful.
    final chromatic = _colors
        .map(HSVColor.fromColor)
        .where((color) => color.saturation >= 0.08)
        .toList();
    if (chromatic.length < 2) {
      return 'Mostly neutral: your mix contains little noticeable hue contrast.';
    }

    // A circular mean handles hues around the 0°/360° boundary correctly.
    final x = chromatic.fold<double>(
      0,
      (sum, color) => sum + math.cos(color.hue * math.pi / 180) * color.saturation,
    );
    final y = chromatic.fold<double>(
      0,
      (sum, color) => sum + math.sin(color.hue * math.pi / 180) * color.saturation,
    );
    if (math.sqrt(x * x + y * y) < 0.05) {
      return 'High contrast: your mix combines strongly different hues for an energetic result.';
    }

    final meanHue = (math.atan2(y, x) * 180 / math.pi + 360) % 360;
    final spread = chromatic.map((color) {
      final difference = (color.hue - meanHue).abs();
      return math.min(difference, 360 - difference);
    }).reduce((a, b) => math.max(a, b).toDouble());

    if (spread < 22) {
      return 'Close harmony: your colors sit near one another on the color wheel.';
    }
    if (spread < 65) {
      return 'Analogous feel: the colors create a smooth, related palette.';
    }
    if (spread < 145) {
      return 'Balanced contrast: there is noticeable variety without extreme opposition.';
    }
    return 'High contrast: your mix combines strongly different hues for an energetic result.';
  }

  void _removeColor(int index) {
    if (_colors.length <= 2) return;
    setState(() {
      _colors.removeAt(index);
      _mixColors();
    });
  }

  Future<void> _saveMix() async {
    final color = _mixedColor;
    if (color == null) return;
    setState(() {
      if (!_savedMixes.any((item) => _toHex(item) == _toHex(color))) {
        _savedMixes.insert(0, color);
      }
    });
    await _persistSavedMixes();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Color saved on this device.')),
    );
  }

  Future<void> _copy(String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$value copied')));
  }

  Color _onColor(Color color) =>
      color.computeLuminance() > 0.48 ? Colors.black : Colors.white;

  Widget _paletteCard(String title, double offset) {
    final colors = _palette(offset);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Row(
              children: colors.map((color) => Expanded(
                child: InkWell(
                  onTap: () => _copy(_toHex(color)),
                  child: Container(
                    height: 42,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              )).toList(),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mixed = _mixedColor;
    return Scaffold(
      appBar: AppBar(
        title: const Text('ColorMix', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: 'About ColorMix',
            onPressed: () => showAboutDialog(
              context: context,
              applicationName: 'ColorMix',
              applicationVersion: '0.3.0',
              applicationLegalese: 'Just Mix It.',
              children: const [Text('An offline-first color studio for Android and iOS.')],
            ),
            icon: const Icon(Icons.info_outline),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            Text('JUST MIX IT.', style: Theme.of(context).textTheme.labelLarge?.copyWith(
              letterSpacing: 2.2, fontWeight: FontWeight.w800,
              color: Theme.of(context).colorScheme.primary,
            )),
            const SizedBox(height: 6),
            Text('Your color studio', style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
            )),
            const SizedBox(height: 22),
            _sectionTitle(context, 'Your colors', '${_colors.length}/5'),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: List.generate(_colors.length, (index) {
                final color = _colors[index];
                return InputChip(
                  avatar: CircleAvatar(backgroundColor: color),
                  label: Text(_toHex(color)),
                  onPressed: () => _copy(_toHex(color)),
                  onDeleted: _colors.length > 2 ? () => _removeColor(index) : null,
                );
              }),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _hexController,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      labelText: 'Add a HEX color',
                      hintText: '#FF7A59',
                      prefixIcon: Icon(Icons.tag),
                    ),
                    onSubmitted: (_) => _addColor(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  tooltip: 'Open color picker',
                  onPressed: _colors.length < 5 ? _pickColor : null,
                  icon: const Icon(Icons.colorize),
                ),
                const SizedBox(width: 6),
                FilledButton(
                  onPressed: _addColor,
                  style: FilledButton.styleFrom(minimumSize: const Size(48, 56)),
                  child: const Icon(Icons.add),
                ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
            const SizedBox(height: 26),
            _sectionTitle(context, 'The result', 'Linear-light blend'),
            const SizedBox(height: 10),
            if (mixed != null)
              Container(
                height: 190,
                decoration: BoxDecoration(
                  color: mixed,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: mixed.withValues(alpha: 0.25),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(20),
                alignment: Alignment.bottomLeft,
                child: Text(
                  _toHex(mixed),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: _onColor(mixed), fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            const SizedBox(height: 12),
            if (mixed != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Column(
                    children: [
                      _copyRow('HEX', _toHex(mixed)),
                      const Divider(height: 1),
                      _copyRow('RGB', _toRgb(mixed)),
                    ],
                  ),
                ),
              ),
            FilledButton.icon(
              onPressed: _saveMix,
              icon: const Icon(Icons.bookmark_add_outlined),
              label: const Text('Save color'),
            ),
            const SizedBox(height: 26),
            _sectionTitle(context, 'Color intelligence', 'On-device analysis'),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: const Icon(Icons.auto_awesome),
                title: const Text('Harmony insight'),
                subtitle: Text(_harmonyName()),
              ),
            ),
            const SizedBox(height: 18),
            _sectionTitle(context, 'Palette ideas', 'Tap a swatch to copy'),
            _paletteCard('Analogous palette', 0),
            _paletteCard('Complementary palette', 180),
            _paletteCard('Triadic palette', 120),
            const SizedBox(height: 26),
            _sectionTitle(context, 'Saved colors', '${_savedMixes.length}'),
            const SizedBox(height: 10),
            if (_savedMixes.isEmpty)
              const Text('Your saved colors will appear here.')
            else
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _savedMixes.map((color) => InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => _copy(_toHex(color)),
                  child: Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Theme.of(context).dividerColor),
                    ),
                  ),
                )).toList(),
              ),
            const SizedBox(height: 24),
            Text(
              'Offline by design • Your colors stay on your device',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title, String trailing) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
        )),
        Text(trailing, style: Theme.of(context).textTheme.labelMedium),
      ],
    );
  }

  Widget _copyRow(String label, String value) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(value),
      trailing: IconButton(
        tooltip: 'Copy $label',
        onPressed: () => _copy(value),
        icon: const Icon(Icons.copy_outlined),
      ),
    );
  }
}
