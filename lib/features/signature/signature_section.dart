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

  /// Zone order, the label in both languages, the region of the foot box the
  /// tap target covers for the left foot (x0, y0, x1, y1), and where its dot
  /// sits. The right foot is the mirror of these.
  static const _zones = <List<dynamic>>[
    ['1', 'Big toe', 'الإبهام', 0.70, 0.14, 0.86, 0.38, 0.78, 0.26],
    ['2', 'Second toe', 'الإصبع الثاني', 0.56, 0.12, 0.70, 0.36, 0.63, 0.24],
    ['3', 'Third toe', 'الإصبع الثالث', 0.42, 0.12, 0.56, 0.35, 0.49, 0.235],
    ['4', 'Fourth toe', 'الإصبع الرابع', 0.28, 0.12, 0.42, 0.36, 0.35, 0.245],
    ['5', 'Little toe', 'الإصبع الخنصر', 0.14, 0.15, 0.28, 0.38, 0.21, 0.28],
    ['6', 'Top of foot', 'أعلى القدم', 0.20, 0.38, 0.80, 0.60, 0.50, 0.48],
    ['7', 'Sole', 'أسفل القدم', 0.24, 0.60, 0.76, 0.80, 0.50, 0.70],
    ['8', 'Heel', 'الكعب', 0.30, 0.80, 0.72, 0.99, 0.50, 0.89],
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
    final names = <String>[
      for (final side in ['L', 'R'])
        for (final zone in _zones)
          if (_noted.contains('$side${zone[0]}'))
            '${_name(zone, lang)} (${side == 'L' ? (lang == 'ar' ? 'يسرى' : 'left') : (lang == 'ar' ? 'يمنى' : 'right')})',
    ].join(lang == 'ar' ? '، ' : ', ');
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
    final marked = <String>[
      for (final side in ['L', 'R'])
        for (final zone in _zones)
          if (_noted.contains('$side${zone[0]}'))
            '${_name(zone, lang)} (${side == 'L' ? (lang == 'ar' ? 'يسرى' : 'left') : (lang == 'ar' ? 'يمنى' : 'right')})',
    ].join(lang == 'ar' ? '، ' : ', ');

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
        for (final side in ['L', 'R'])
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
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
                  aspectRatio: 1.15,
                  child: LayoutBuilder(builder: (context, box) {
                    final w = box.maxWidth;
                    final h = box.maxHeight;
                    final mirror = side == 'R';
                    return Stack(
                      children: [
                        Positioned.fill(
                          child: IgnorePointer(
                            child: CustomPaint(
                              painter: _FootPainter(
                                scheme.outline,
                                scheme.surfaceContainerHighest,
                                scheme.surface,
                                mirror,
                              ),
                            ),
                          ),
                        ),
                        for (final zone in _zones)
                          Positioned(
                            left: (mirror
                                    ? 1 - (zone[5] as double)
                                    : (zone[3] as double)) *
                                w,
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
                              child: Align(
                                alignment: Alignment.center,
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
                                      color: _noted.contains('$side${zone[0]}')
                                          ? scheme.error
                                          : scheme.outlineVariant,
                                    ),
                                  ),
                                  child: Text(
                                    zone[0] as String,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: _noted.contains('$side${zone[0]}')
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

/// A foot from above: heel, arch on the inner side, and five toes drawn into
/// the silhouette with sizes stepping down from the big toe to the little one.
/// The right foot is the same shape mirrored.
class _FootPainter extends CustomPainter {
  _FootPainter(this.outline, this.fill, this.surface, this.mirror);

  final Color outline;
  final Color fill;
  final Color surface;
  final bool mirror;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    if (mirror) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    final w = size.width;
    final h = size.height;

    final body = Path()
      ..moveTo(w * 0.86, h * 0.34)
      ..quadraticBezierTo(w * 0.56, h * 0.50, w * 0.70, h * 0.72)
      ..quadraticBezierTo(w * 0.66, h * 0.92, w * 0.50, h * 0.97)
      ..quadraticBezierTo(w * 0.34, h * 0.94, w * 0.26, h * 0.80)
      ..quadraticBezierTo(w * 0.18, h * 0.60, w * 0.14, h * 0.40)
      ..lineTo(w * 0.14, h * 0.32)
      ..lineTo(w * 0.86, h * 0.32)
      ..close();

    final fillPaint = Paint()..color = fill.withValues(alpha: 0.55);
    final strokePaint = Paint()
      ..color = outline.withValues(alpha: 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    canvas.drawPath(body, fillPaint);
    canvas.drawPath(body, strokePaint);

    // Toes: the big toe first at the inner side, stepping down to the little
    // toe, each sitting on the top edge so the silhouette carries them.
    const toes = <List<double>>[
      [0.78, 0.26, 0.085, 0.105],
      [0.63, 0.24, 0.062, 0.082],
      [0.49, 0.235, 0.058, 0.076],
      [0.35, 0.245, 0.052, 0.068],
      [0.21, 0.28, 0.048, 0.058],
    ];
    final toeFill = Paint()..color = surface;
    for (final toe in toes) {
      final rect = Rect.fromCenter(
        center: Offset(toe[0] * w, toe[1] * h),
        width: toe[2] * 2 * w,
        height: toe[3] * 2 * h,
      );
      canvas.drawOval(rect, toeFill);
      canvas.drawOval(rect, strokePaint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _FootPainter old) =>
      old.outline != outline ||
      old.fill != fill ||
      old.surface != surface ||
      old.mirror != mirror;
}
