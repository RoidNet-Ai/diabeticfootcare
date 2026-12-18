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
    ['1', 'Big toe', 'الإبهام', 0.20, 0.02, 0.42, 0.21],
    ['2', 'Second toe', 'الإصبع الثاني', 0.42, 0.01, 0.56, 0.18],
    ['3', 'Third toe', 'الإصبع الثالث', 0.56, 0.01, 0.68, 0.17],
    ['4', 'Fourth toe', 'الإصبع الرابع', 0.68, 0.02, 0.80, 0.18],
    ['5', 'Little toe', 'الإصبع الخنصر', 0.80, 0.04, 0.95, 0.21],
    ['6', 'Top of foot', 'أعلى القدم', 0.28, 0.21, 0.78, 0.46],
    ['7', 'Sole', 'أسفل القدم', 0.26, 0.46, 0.78, 0.73],
    ['8', 'Heel', 'الكعب', 0.30, 0.73, 0.74, 0.97],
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
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final side in ['L', 'R'])
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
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
                        aspectRatio: 0.56,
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
  _FootPainter(this.outline, this.fill);

  final Color outline;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final body = Path()
      ..moveTo(w * 0.30, h * 0.20)
      ..quadraticBezierTo(w * 0.20, h * 0.36, w * 0.27, h * 0.56)
      ..quadraticBezierTo(w * 0.33, h * 0.86, w * 0.52, h * 0.95)
      ..quadraticBezierTo(w * 0.72, h * 0.90, w * 0.75, h * 0.62)
      ..quadraticBezierTo(w * 0.77, h * 0.38, w * 0.72, h * 0.20)
      ..close();
    canvas.drawPath(body, Paint()..color = fill.withValues(alpha: 0.55));
    canvas.drawPath(
      body,
      Paint()
        ..color = outline.withValues(alpha: 0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    final toePaint = Paint()..color = fill.withValues(alpha: 0.9);
    final toeStroke = Paint()
      ..color = outline.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    const toes = <List<double>>[
      [0.31, 0.15, 0.075],
      [0.47, 0.11, 0.052],
      [0.60, 0.10, 0.047],
      [0.72, 0.11, 0.042],
      [0.85, 0.15, 0.038],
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
      old.outline != outline || old.fill != fill;
}
