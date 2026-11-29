import 'package:dio/dio.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:get/get.dart';

import '../../core/api_client.dart';
import '../../core/models.dart';
import '../../core/theme.dart';
import '../../widgets/design_bits.dart';
import '../../widgets/localized_text.dart';
import '../../widgets/primitives.dart';
import 'reader_lab_painter.dart';

class ReaderLabView extends StatefulWidget {
  const ReaderLabView(this.topic, {super.key});
  final Topic topic;
  @override
  State<ReaderLabView> createState() => _ReaderLabViewState();
}

class _ReaderLabViewState extends State<ReaderLabView>
    with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  late final AnimationController _ctrl;
  Json? _spec;
  final _values = <String, dynamic>{};
  bool _loading = true;
  String? _error;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat();
    _fetchSpec();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _fetchSpec() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final api = Get.find<ApiClient>();
    if (api.dio.options.baseUrl.isEmpty) {
      setState(() {
        _loading = false;
        _error = 'সার্ভার সংযোগ ছাড়া এই ল্যাব লোড করা যাচ্ছে না।';
      });
      return;
    }
    try {
      final numStr = widget.topic.data['number']?.toString() ?? '';
      final lessonNum = int.tryParse(numStr.split('.').last) ?? 1;
      final res = await api.dio.get<dynamic>(
        'labs/${widget.topic.chapterId}/',
        queryParameters: {'lesson': lessonNum},
        options: Options(extra: {'public': true}),
      );
      final body = Map<String, dynamic>.from(res.data as Map);
      final spec = body['spec'] is Map
          ? Map<String, dynamic>.from(body['spec'] as Map)
          : maps(body['rive_specs']).firstOrNull;
      if (spec == null) {
        setState(() {
          _loading = false;
          _error = 'এই পাঠের জন্য ল্যাব স্পেক পাওয়া যায়নি।';
        });
        return;
      }
      _values.clear();
      for (final inp in maps(spec['inputs'])) {
        final name = inp['name']?.toString() ?? '';
        if (name.isNotEmpty) {
          _values[name] = inp['default'];
        }
      }
      if (mounted) {
        setState(() {
          _spec = spec;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = ApiClient.message(e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null || _spec == null) {
      return PageFrame(
        children: [
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const LText(
                  'ভার্চুয়াল ল্যাব',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                LText(_error ?? 'ল্যাব পাওয়া যায়নি।'),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: _fetchSpec,
                  icon: const Icon(Icons.refresh),
                  label: const LText('আবার চেষ্টা করো'),
                ),
              ],
            ),
          ),
        ],
      );
    }

    final colors = Theme.of(context).colorScheme;
    final artboard = _spec!['artboard']?.toString() ?? '';
    final formulaStr = _spec!['formula']?.toString() ?? '';
    final specTitle = _spec!['title']?.toString() ?? widget.topic.title;
    final inputs = maps(_spec!['inputs']);
    final paused = _values['isPaused'] == true;
    final disableAnim = MediaQuery.disableAnimationsOf(context);
    if (paused && _ctrl.isAnimating) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _ctrl.isAnimating) _ctrl.stop();
      });
    } else if (!paused && !_ctrl.isAnimating && !disableAnim) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_ctrl.isAnimating) _ctrl.repeat();
      });
    }

    return PageFrame(
      children: [
        Wrap(spacing: 8, runSpacing: 6, children: [TagPill(specTitle, color: SutroTheme.lavender)]),
        if (formulaStr.isNotEmpty) ...[
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: SutroTheme.lavender.withValues(alpha: .28),
              borderRadius: BorderRadius.circular(14),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Math.tex(
                formulaStr.contains('\\') ? formulaStr : formulaStr,
                textStyle: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: colors.onSurface,
                ),
                onErrorFallback: (_) =>
                    Text(formulaStr, style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ),
        ],
        const SizedBox(height: 10),
        SurfaceCard(
          padding: 14,
          child: SizedBox(
            height: 230,
            width: double.infinity,
            child: ClipRect(
              child: AnimatedBuilder(
                animation: _ctrl,
                builder: (_, _) => CustomPaint(
                  painter: RiveSpecPainter(
                    artboard: artboard,
                    t: _ctrl.value,
                    values: _values,
                    ink: colors.onSurface,
                    grid: colors.outlineVariant,
                    formula: _spec!['formula']?.toString() ?? '',
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        SurfaceCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const LText('ল্যাব কন্ট্রোল', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              ...inputs.map(_buildControl),
            ],
          ),
        ),
        if ((_spec!['rigging_notes']?.toString() ?? '').isNotEmpty) ...[
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: SutroTheme.lavender.withValues(alpha: .35),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Eyebrow('সিমুলেশন নোট'),
                const SizedBox(height: 6),
                Text(_spec!['rigging_notes'].toString()),
              ],
            ),
          ),
        ],
      ],
    );
  }

  static const _labels = <String, String>{
    'scaleA': 'a (আনুভূমিক স্কেল / Scale)',
    'shearB': 'b (শিয়ার / Shear)',
    'xPos': 'x (বিন্দুর অবস্থান)',
    'slices': 'আয়তক্ষেত্র সংখ্যা (n)',
    'calcMode': 'মোড (অন্তরজ / যোগজ)',
    'angleDeg': 'θ (কোণ / ডিগ্রি)',
    'showWave': 'সাইন তরঙ্গ দেখাও',
    'radius': 'r (ব্যাসার্ধ / Radius)',
    'eccentricity': 'e (উৎকেন্দ্রিকতা)',
    'slopeM': 'm (ঢাল / Slope)',
    'interceptC': 'c (y-ছেদক)',
    'realX': 'x (বাস্তব অংশ)',
    'imagY': 'y (কাল্পনিক অংশ)',
    'baseLen': 'b (ভূমি / Base)',
    'heightLen': 'h (উচ্চতা / Height)',
    'nItems': 'n (পদসংখ্যা)',
    'ratioR': 'r (সাধারণ অনুপাত)',
    'showFormulaSteps': 'সূত্রের ধাপ দেখাও',
    'isPaused': 'অ্যানিমেশন থামাও',
  };

  Widget _buildControl(Json inp) {
    final name = inp['name']?.toString() ?? '';
    final label = _labels[name] ?? name;
    final type = inp['type']?.toString() ?? 'Number';
    if (type == 'Trigger') {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: ActionChip(
          avatar: const Icon(Icons.bolt, size: 16),
          label: Text(label),
          onPressed: () => setState(() {
            if (name == 'snapToAxis' && _values['angleDeg'] is num) {
              final cur = (_values['angleDeg'] as num).toDouble();
              _values['angleDeg'] = ((cur / 90).round() * 90) % 360;
            }
          }),
        ),
      );
    }
    if (type == 'Boolean') {
      return SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        value: _values[name] == true,
        onChanged: (v) => setState(() => _values[name] = v),
      );
    }
    final enumList = inp['enum'];
    if (enumList is List && enumList.isNotEmpty) {
      final cur = (_values[name] as num?)?.round() ?? 0;
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Wrap(
          spacing: 8,
          children: List.generate(
            enumList.length,
            (i) => ChoiceChip(
              label: Text(enumList[i].toString()),
              selected: cur == i,
              onSelected: (_) => setState(() => _values[name] = i),
            ),
          ),
        ),
      );
    }
    final note = inp['note']?.toString() ?? '';
    if (note.contains('=')) {
      final opts = note
          .split(',')
          .map((p) => p.trim().split('='))
          .where((a) => a.length == 2)
          .toList();
      final cur = (_values[name] as num?)?.round() ?? 0;
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Wrap(
          spacing: 8,
          children: opts
              .map(
                (o) => ChoiceChip(
                  label: Text(o[1].trim()),
                  selected: cur == int.tryParse(o[0].trim()),
                  onSelected: (_) => setState(() => _values[name] = int.tryParse(o[0].trim()) ?? 0),
                ),
              )
              .toList(),
        ),
      );
    }
    final min = (inp['min'] as num?)?.toDouble() ?? 0;
    final max = (inp['max'] as num?)?.toDouble() ?? 100;
    final val = ((_values[name] as num?)?.toDouble() ?? min).clamp(min, max);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            Text(
              val.toStringAsFixed(val % 1 == 0 ? 0 : 1),
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        Slider(value: val, min: min, max: max, onChanged: (v) => setState(() => _values[name] = v)),
      ],
    );
  }
}
