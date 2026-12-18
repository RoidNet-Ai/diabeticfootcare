import 'package:material_ui/material_ui.dart';

import '../../core/state/app_state.dart';

/// The foot map: a drawn foot, left and right, where the region of each spot is
/// the tap target and the dot is only the marker. Saved as one check entry.
/// This screen exists only in this app.
class SignatureSection extends StatefulWidget {
  const SignatureSection({super.key, required this.state});

  final AppState state;

  @override
  State<SignatureSection> createState() => _SignatureSectionState();
}

class _SignatureSectionState extends State<SignatureSection> {
  final Set<String> _noted = {};

  /// Zone order, the label in both languages, and the region of the foot box
  /// that the tap target covers: x0, y0, x1, y1 as fractions.
  static const _zones = <List<dynamic>>[
    ['1', 'Big toe', 'الإبهام', 0.20, 0.08, 0.36, 0.28],
    ['2', 'Second toe', 'الإصبع الثاني', 0.36, 0.06, 0.50, 0.25],
    ['3', 'Third toe', 'الإصبع الثالث', 0.50, 0.06, 0.64, 0.24],
    ['4', 'Fourth toe', 'الإصبع الرابع', 0.64, 0.07, 0.78, 0.25],
    ['5', 'Little toe', 'الإصبع الخنصر', 0.78, 0.09, 0.96, 0.28],
    ['6', 'Top of foot', 'أعلى القدم', 0.24, 0.28, 0.80, 0.50],
    ['7', 'Sole', 'أسفل القدم', 0.24, 0.50, 0.80, 0.76],
    ['8', 'Heel', 'الكعب', 0.28, 0.76, 0.76, 0.99],
  ];

  @override
  void initState() {
    super.initState();
    if (widget.state.showExample) {
      _noted.addAll({'L1', 'R8'});
    }
  }

  String _name(List<dynamic> zone, String lang) =>
      lang == 'ar' ? zone[2] as String : zone[1] as String;

  Future<void> _save(String lang) async {
    final names = _zones
        .where((zone) => _noted.contains(zone[0] as String))
        .map((zone) => _name(zone, lang))
        .join(', ');
    await widget.state.addEntry(LogEntry(
      date: DateTime.now(),
      values: {'check': _noted.isEmpty ? 'clean' : 'issue'},
      note: _noted.isEmpty
          ? (lang == 'ar' ? 'فحص كامل، لا ملاحظات' : 'Full check, nothing found')
          : names,
    ));
    if (!mounted) return;
    setState(_noted.clear);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(lang == 'ar' ? 'حُفظ الفحص.' : 'Check saved.'),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final lang = widget.state.lang;
    final scheme = Theme.of(context).colorScheme;
    final marked = _zones
        .where((zone) => _noted.contains(zone[0] as String))
        .map((zone) => _name(zone, lang))
        .join(lang == 'ar' ? '، ' : ', ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          lang == 'ar' ? 'خريطة القدم' : 'Foot map',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(
          lang == 'ar'
              ? 'اضغط أي جزء من القدم عند الموضع الذي وجدت فيه شيئاً اليوم، ثم احفظ الفحص.'
              : 'Tap anywhere on a part of the foot where you found something today, then save the check.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 10),
        Column(
          children: [
            for (final side in ['L', 'R'])
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                  child: Column(
                    children: [
                      Text(
                        side == 'L'
                            ? (lang == 'ar' ? 'القدم اليسرى' : 'Left foot')
                            : (lang == 'ar' ? 'القدم اليمنى' : 'Right foot'),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      AspectRatio(
                        aspectRatio: 1.25,
                        child: LayoutBuilder(builder: (context, box) {
                          final w = box.maxWidth;
                          final h = box.maxHeight;
                          return Stack(
                            children: [
                              Positioned.fill(
                                child: IgnorePointer(
                                  child: CustomPaint(
                                    painter: _FootPainter(
                                      scheme.outline,
                                      scheme.surfaceContainerHighest,
                                      scheme.surface,
                                    ),
                                  ),
                                ),
                              ),
                              for (final zone in _zones)
                                Positioned(
                                  left: (zone[3] as double) * w,
                                  top: (zone[4] as double) * h,
                                  width: ((zone[5] as double) - (zone[3] as double)) * w,
                                  height: ((zone[6] as double) - (zone[4] as double)) * h,
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () => setState(() {
                                      final key = '$side${zone[0]}';
                                      if (_noted.contains(key)) {
                                        _noted.remove(key);
                                      } else {
                                        _noted.add(key);
                                      }
                                    }),
                                    child: Center(
                                      child: Container(
                                        width: 22,
                                        height: 22,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: _noted.contains('$side${zone[0]}')
                                              ? scheme.error
                                              : scheme.surface,
                                          border: Border.all(
                                            color:
                                                _noted.contains('$side${zone[0]}')
                                                    ? scheme.error
                                                    : scheme.outlineVariant,
                                          ),
                                        ),
                                        child: Text(
                                          zone[0] as String,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color:
                                                _noted.contains('$side${zone[0]}')
                                                    ? scheme.onError
                                                    : scheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          );
                        }),
                      ),
                    ],
                  ),
                ),
          ],
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 10,
          runSpacing: 2,
          children: [
            for (final zone in _zones)
              Text(
                '${zone[0]} ${_name(zone, lang)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          _noted.isEmpty
              ? (lang == 'ar' ? 'لا مواضع محددة' : 'No spots marked')
              : (lang == 'ar'
                  ? 'محدد (${_noted.length}): $marked'
                  : 'Marked (${_noted.length}): $marked'),
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: () => _save(lang),
          child: Text(lang == 'ar' ? 'احفظ الفحص' : 'Save check'),
        ),
      ],
    );
  }
}

/// A foot outline: heel, arch and five toes, drawn so the zones sit on a foot
/// rather than on a list.
class _FootPainter extends CustomPainter {
  _FootPainter(this.outline, this.fill, this.surface);

  final Color outline;
  final Color fill;
  final Color surface;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final body = Path()
      ..moveTo(w * 0.26, h * 0.28)
      ..quadraticBezierTo(w * 0.18, h * 0.40, w * 0.26, h * 0.58)
      ..quadraticBezierTo(w * 0.32, h * 0.88, w * 0.52, h * 0.97)
      ..quadraticBezierTo(w * 0.74, h * 0.92, w * 0.76, h * 0.64)
      ..quadraticBezierTo(w * 0.78, h * 0.40, w * 0.74, h * 0.26)
      ..close();
    canvas.drawPath(body, Paint()..color = fill.withValues(alpha: 0.55));
    canvas.drawPath(
      body,
      Paint()
        ..color = outline.withValues(alpha: 0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    final toePaint = Paint()..color = surface;
    final toeStroke = Paint()
      ..color = outline.withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;
    const toes = <List<double>>[
      [0.28, 0.20, 0.090],
      [0.43, 0.175, 0.062],
      [0.57, 0.165, 0.056],
      [0.71, 0.175, 0.050],
      [0.865, 0.20, 0.043],
    ];
    for (final toe in toes) {
      final rect = Rect.fromCircle(
        center: Offset(toe[0] * w, toe[1] * h),
        radius: toe[2] * w,
      );
      canvas.drawOval(rect, toePaint);
      canvas.drawOval(rect, toeStroke);
    }
  }

  @override
  bool shouldRepaint(covariant _FootPainter old) =>
      old.outline != outline || old.fill != fill || old.surface != surface;
}
