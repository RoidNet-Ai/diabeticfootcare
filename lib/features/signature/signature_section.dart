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
        for (final side in ['L', 'R'])
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  side == 'L'
                      ? (lang == 'ar' ? 'القدم اليسرى' : 'Left foot')
                      : (lang == 'ar' ? 'القدم اليمنى' : 'Right foot'),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final zone in _zones.where((z) => z[0].startsWith(side)))
                      FilterChip(
                        label: Text(lang == 'ar' ? zone[2] : zone[1]),
                        selected: _noted.contains(zone[0]),
                        onSelected: (on) => setState(() {
                          if (on) {
                            _noted.add(zone[0]);
                          } else {
                            _noted.remove(zone[0]);
                          }
                        }),
                      ),
                  ],
                ),
              ],
            ),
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
