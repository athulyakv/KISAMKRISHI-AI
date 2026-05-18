import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/localization/app_strings.dart';
import '../../core/providers/history_provider.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'package:file_picker/file_picker.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../../core/localization/app_strings.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_scaffold.dart';
import '../../core/widgets/neu_button.dart';
import 'widgets/soil_charts.dart';

class SoilAnalyzerScreen extends ConsumerStatefulWidget {
  const SoilAnalyzerScreen({super.key});
  static const routePath = '/soil';

  @override
  ConsumerState<SoilAnalyzerScreen> createState() => _SoilAnalyzerScreenState();
}

class _SoilAnalyzerScreenState extends ConsumerState<SoilAnalyzerScreen> {
  double _n = 140;
  double _p = 45;
  double _k = 120;
  double _ph = 6.8;
  double _moisture = 22;
  double _oc = 0.7;

  final _nCtrl = TextEditingController();
  final _pCtrl = TextEditingController();
  final _kCtrl = TextEditingController();
  final _phCtrl = TextEditingController();
  final _moistureCtrl = TextEditingController();
  final _ocCtrl = TextEditingController();

  Map<String, dynamic>? _result;
  bool _isLoading = false;
  late FlutterTts _flutterTts;
  bool _isPlaying = false;

  static const String baseUrl = 'http://127.0.0.1:8000'; 

  @override
  void initState() {
    super.initState();
    final cache = Hive.box<Map>('cache');
    _result = cache.get('soil_last')?.cast<String, dynamic>();
    _initTts();
  }
  
  void _initTts() async {
    _flutterTts = FlutterTts();
    await _flutterTts.setLanguage("ta-IN");
    await _flutterTts.setSpeechRate(0.5);
    _flutterTts.setCompletionHandler(() {
      setState(() => _isPlaying = false);
    });
  }

  @override
  void dispose() {
    _nCtrl.dispose();
    _pCtrl.dispose();
    _kCtrl.dispose();
    _phCtrl.dispose();
    _moistureCtrl.dispose();
    _ocCtrl.dispose();
    _flutterTts.stop();
    super.dispose();
  }

  Future<void> _analyze() async {
    setState(() => _isLoading = true);
    try {
      final req = {
        'n': _n,
        'p': _p,
        'k': _k,
        'ph': _ph,
        'moisture': _moisture,
        'organic_carbon': _oc,
      };

      final res = await http.post(
        Uri.parse('$baseUrl/ai/soil/analyze'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(req),
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final out = <String, dynamic>{
          'score': data['soil_score'],
          'fertilizer': data['recommendation']['fertilizer'],
          'organic_plan': data['recommendation']['organic_plan'],
          'crops': data['recommendation']['suitable_crops'],
          'classification': data['soil_classification'],
          'cost': data['estimated_cost'],
          'schedule': data['split_schedule'],
          'micro': data['micronutrients'],
          'tips': data['yield_tips'],
          'req': req,
        };
        Hive.box<Map>('cache').put('soil_last', out);
        setState(() => _result = out);

        // Add to history
        ref.read(historyProvider.notifier).addItem(
          titleKey: 'history_soil',
          subtitle: '${data['soil_score']}',
          icon: Icons.science_rounded,
        );
      } else {
        _showError('Analysis failed: ${res.statusCode}');
      }
    } catch (e) {
      _showError('Network error: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _uploadAndOcr() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;

    final file = result.files.single;
    if (file.path == null && file.bytes == null) return;

    setState(() => _isLoading = true);
    try {
      final req = http.MultipartRequest('POST', Uri.parse('$baseUrl/ai/soil/ocr'));
      
      if (file.bytes != null) {
        req.files.add(http.MultipartFile.fromBytes('report', file.bytes!, filename: file.name));
      } else {
        req.files.add(await http.MultipartFile.fromPath('report', file.path!));
      }
      
      final res = await req.send();
      if (res.statusCode == 200) {
        final body = await res.stream.bytesToString();
        final data = jsonDecode(body);
        setState(() {
          _n = (data['n'] as num?)?.toDouble() ?? _n;
          _p = (data['p'] as num?)?.toDouble() ?? _p;
          _k = (data['k'] as num?)?.toDouble() ?? _k;
          _ph = (data['ph'] as num?)?.toDouble() ?? _ph;
          _moisture = (data['moisture'] as num?)?.toDouble() ?? _moisture;
          _oc = (data['oc'] as num?)?.toDouble() ?? _oc;
        });
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('OCR Data extracted successfully!')));
      } else {
        _showError('OCR failed: ${res.statusCode}');
      }
    } catch (e) {
      _showError('Upload error: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: AppColors.danger));
  }
  
  void _speakResult() async {
    if (_result == null) return;
    if (_isPlaying) {
      await _flutterTts.stop();
      setState(() => _isPlaying = false);
      return;
    }
    
    setState(() => _isPlaying = true);
    final crops = (_result!['crops'] as List).join(', ');
    final textToSpeak = "உங்கள் மண் பகுப்பாய்வு முடிந்தது. "
        "மண்ணின் தரம் ${_result!['score']} சதவீதம். "
        "பரிந்துரைக்கப்படும் பயிர்கள்: $crops. "
        "திட்டம்: ${_result!['organic_plan']}.";
        
    await _flutterTts.speak(textToSpeak);
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    return GradientScaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(s.t('smart_soil_analyzer')),
        actions: [
          if (_result != null)
            IconButton(
              icon: Icon(_isPlaying ? Icons.stop_circle_rounded : Icons.volume_up_rounded),
              onPressed: _speakResult,
              tooltip: 'Listen to advice',
            )
        ],
      ),
      body: _isLoading 
          ? const Center(child: CircularProgressIndicator())
          : ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
        children: [
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      s.t('input_parameters'),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                    ),
                    IconButton(
                      icon: const Icon(Icons.document_scanner_rounded, color: AppColors.primaryGreen),
                      tooltip: 'Upload Report (OCR)',
                      onPressed: _uploadAndOcr,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _NutrientSlider(label: s.t('nitrogen'), value: _n, min: 0, max: 250, onChanged: (v) => setState(() => _n = v)),
                const SizedBox(height: 12),
                _NutrientSlider(label: s.t('phosphorus'), value: _p, min: 0, max: 120, onChanged: (v) => setState(() => _p = v)),
                const SizedBox(height: 12),
                _NutrientSlider(label: s.t('potassium'), value: _k, min: 0, max: 250, onChanged: (v) => setState(() => _k = v)),
                const SizedBox(height: 12),
                _NutrientSlider(label: s.t('ph_value'), value: _ph, min: 0, max: 14, onChanged: (v) => setState(() => _ph = v)),
                const SizedBox(height: 12),
                _NutrientSlider(label: s.t('soil_moisture'), value: _moisture, min: 0, max: 100, onChanged: (v) => setState(() => _moisture = v)),
                const SizedBox(height: 12),
                _NutrientSlider(label: s.t('organic_carbon'), value: _oc, min: 0, max: 3, onChanged: (v) => setState(() => _oc = v)),
                const SizedBox(height: 20),
                NeuButton(label: s.t('analyze_soil'), icon: Icons.auto_awesome_rounded, onPressed: _analyze),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (_result != null) _buildResultCard(),
        ],
      ),
    );
  }
  
  Widget _buildResultCard() {
    final score = (_result?['score'] as int?) ?? 0;
    final req = _result?['req'] as Map<String, dynamic>?;
    final n = (req?['n'] as num?)?.toDouble() ?? 0;
    final p = (req?['p'] as num?)?.toDouble() ?? 0;
    final k = (req?['k'] as num?)?.toDouble() ?? 0;
    final ph = (req?['ph'] as num?)?.toDouble() ?? 0;
    
    final s = ref.watch(stringsProvider);
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(s.t('assessment_result'), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
              if (_result!['classification'] != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: AppColors.primaryGreen, borderRadius: BorderRadius.circular(20)),
                  child: Text(_result!['classification'], style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                ),
            ],
          ),
          const SizedBox(height: 16),
          SoilHealthGauge(score: score),
          const SizedBox(height: 16),
          
          Text(s.t('ph_scale'), style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          PhScaleIndicator(ph: ph),
          const SizedBox(height: 24),

          Text(s.t('npk_profile'), style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
          NpkBarChart(n: n, p: p, k: k),
          const SizedBox(height: 24),
          
          Text(s.t('suitable_crops'), style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: ((_result!['crops'] as List).cast<String>()).map((c) => Chip(
              label: Text(c, style: const TextStyle(fontWeight: FontWeight.bold)),
              backgroundColor: AppColors.primaryGreen.withValues(alpha: 0.1),
            )).toList(),
          ),
          const SizedBox(height: 16),
          
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.gold.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.gold.withValues(alpha: 0.3))),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(s.t('est_fertilizer_cost'), style: const TextStyle(fontWeight: FontWeight.bold)),
                Text('₹${_result!['cost']?.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.soilBrown, fontSize: 18)),
              ],
            ),
          ),
          const SizedBox(height: 16),

          Text(s.t('fertilizer_schedule'), style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          _Kv(text: 'Urea (N)', value: '${_result!['fertilizer']['urea_kg_per_acre']} kg'),
          _Kv(text: 'DAP (P)', value: '${_result!['fertilizer']['dap_kg_per_acre']} kg'),
          _Kv(text: 'MOP (K)', value: '${_result!['fertilizer']['mop_kg_per_acre']} kg'),
          if (_result!['fertilizer']['application_advice'] != null)
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 4),
              child: Text(
                _result!['fertilizer']['application_advice'],
                style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: AppColors.primaryGreen.withOpacity(0.8)),
              ),
            ),
          const Divider(),
          ...(_result!['schedule'] as List).map((s) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(children: [const Icon(Icons.calendar_today, size: 12, color: AppColors.soilBrown), const SizedBox(width: 8), Expanded(child: Text(s, style: const TextStyle(fontSize: 12)))]),
          )),
          const SizedBox(height: 16),

          Text(s.t('advanced_tips'), style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          ...(_result!['tips'] as List).map((t) => _Kv(text: t, value: 'Tip')),
          const SizedBox(height: 8),
          Text('${s.t('micronutrients')}:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.danger)),
          ...(_result!['micro'] as List).map((m) => Text('• $m', style: const TextStyle(fontSize: 12))),
          
          const SizedBox(height: 16),
          Text(s.t('organic_plan'), style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
          Text('${_result!['organic_plan']}', style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _NutrientSlider extends StatelessWidget {
  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  const _NutrientSlider({required this.label, required this.value, required this.min, required this.max, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    Color activeColor = AppColors.primaryGreen;
    if (value < max * 0.3) activeColor = AppColors.danger;
    else if (value < max * 0.6) activeColor = AppColors.warning;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(value.toStringAsFixed(value > 10 ? 0 : 1), style: TextStyle(fontWeight: FontWeight.w900, color: activeColor)),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 8,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
          ),
          child: Slider(
            value: value,
            min: min,
            max: max,
            activeColor: activeColor,
            inactiveColor: activeColor.withValues(alpha: 0.2),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}

class _Kv extends StatelessWidget {
  const _Kv({required this.text, required this.value});
  final String text;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          const Icon(Icons.eco_rounded, size: 16, color: AppColors.primaryGreen),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontWeight: FontWeight.w700))),
          if (value != 'Tip') Text(value, style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.primaryGreen)),
        ],
      ),
    );
  }
}
