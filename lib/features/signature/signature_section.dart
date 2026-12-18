import 'package:material_ui/material_ui.dart';

import '../../core/state/app_state.dart';

/// The foot map: twelve zones, tapped where something was found, saved as one
/// check entry. This screen exists only in this app.
class SignatureSection extends StatefulWidget {
  const SignatureSection({super.key, required this.state});

  final AppState state;

  @override
  State<SignatureSection> createState() => _SignatureSectionState();
}

class _SignatureSectionState extends State<SignatureSection> {
  final Set<String> _noted = {};

  /// Where each zone sits on the drawing, as a fraction of the foot box, in the
  /// same order as [_zones]: toes, sole, heel, between toes, nail, top.
  static const _spots = <List<double>>[
    [0.50, 0.14],
    [0.50, 0.55],
    [0.50, 0.84],
    [0.28, 0.23],
    [0.74, 0.06],
    [0.50, 0.36],
  ];

  static const _zoneNames = <List<String>>[
    ['toes', 'أصابع'],
    ['sole', 'أسفل'],
    ['heel', 'كعب'],
    ['between toes', 'بين الأصابع'],
    ['nail', 'ظفر'],
    ['top', 'أعلى'],
  ];

  static const _zones = <List<String>>[
    ['L1', 'Left toes', 'أصابع اليسرى'],
    ['L2', 'Left sole', 'أسفل اليسرى'],
    ['L3', 'Left heel', 'كعب اليسرى'],
    ['L4', 'Left between toes', 'بين أصابع اليسرى'],
    ['L5', 'Left nail', 'ظفر اليسرى'],
    ['L6', 'Left top', 'أعلى اليسرى'],
    ['R1', 'Right toes', 'أصابع اليمنى'],
    ['R2', 'Right sole', 'أسفل اليمنى'],
    ['R3', 'Right heel', 'كعب اليمنى'],
    ['R4', 'Right between toes', 'بين أصابع اليمنى'],
    ['R5', 'Right nail', 'ظفر اليمنى'],
    ['R6', 'Right top', 'أعلى اليمنى'],
  ];

  @override
  void initState() {
    super.initState();
    if (widget.state.showExample) {
      _noted.addAll({'L1', 'R3'});
    }
  }

  Future<void> _save(String lang) async {
    final names = _zones
        .where((zone) => _noted.contains(zone[0]))
        .map((zone) => lang == 'ar' ? zone[2] : zone[1])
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
              ? 'اضغط كل موضع وجدت فيه شيئاً اليوم، ثم احفظ الفحص.'
              : 'Tap every spot where you found something today, then save the check.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final side in ['L', 'R'])
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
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
                        aspectRatio: 0.54,
                        child: LayoutBuilder(builder: (context, box) {
                          final w = box.maxWidth;
                          final h = box.maxHeight;
                          return Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Positioned.fill(
                                child: CustomPaint(
                                  painter: _FootPainter(
                                    scheme.outline,
                                    scheme.surfaceContainerHighest,
                                  ),
                                ),
                              ),
                              for (var i = 0; i < _spots.length; i++)
                                Positioned(
                                  left: _spots[i][0] * w - 15,
                                  top: _spots[i][1] * h - 15,
                                  child: GestureDetector(
                                    onTap: () => setState(() {
                                      final key = '$side${i + 1}';
                                      if (_noted.contains(key)) {
                                        _noted.remove(key);
                                      } else {
                                        _noted.add(key);
                                      }
                                    }),
                                    child: Container(
                                      width: 30,
                                      height: 30,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: _noted.contains('$side${i + 1}')
                                            ? scheme.error
                                            : scheme.surface,
                                        border: Border.all(
                                          color: _noted.contains('$side${i + 1}')
                                              ? scheme.error
                                              : scheme.outlineVariant,
                                        ),
                                      ),
                                      child: Text(
                                        '${i + 1}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: _noted.contains('$side${i + 1}')
                                              ? scheme.onError
                                              : scheme.onSurfaceVariant,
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
          spacing: 8,
          runSpacing: 2,
          children: [
            for (var i = 0; i < _spots.length; i++)
              Text(
                '${i + 1} ${lang == 'ar' ? _zoneNames[i][1] : _zoneNames[i][0]}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          _noted.isEmpty
              ? (lang == 'ar' ? 'لا مواضع محددة' : 'No spots marked')
              : (lang == 'ar'
                  ? 'مواضع محددة: ${_noted.length}'
                  : 'Marked: ${_noted.length}'),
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


/// A foot outline: the heel, the arch and five toes, drawn so the zones sit on
/// a foot rather than on a list.
class _FootPainter extends CustomPainter {
  _FootPainter(this.outline, this.fill);

  final Color outline;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final body = Path()
      ..moveTo(w * 0.30, h * 0.16)
      ..quadraticBezierTo(w * 0.16, h * 0.34, w * 0.26, h * 0.55)
      ..quadraticBezierTo(w * 0.32, h * 0.86, w * 0.52, h * 0.93)
      ..quadraticBezierTo(w * 0.74, h * 0.90, w * 0.76, h * 0.62)
      ..quadraticBezierTo(w * 0.78, h * 0.36, w * 0.72, h * 0.17)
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
      [0.30, 0.13, 0.055],
      [0.41, 0.09, 0.048],
      [0.52, 0.08, 0.044],
      [0.62, 0.10, 0.040],
      [0.71, 0.13, 0.036],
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
