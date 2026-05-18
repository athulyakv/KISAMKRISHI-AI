import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'package:lottie/lottie.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_scaffold.dart';
import '../../core/widgets/neu_button.dart';
import 'widgets/irrigation_charts.dart';
import 'services/weather_service.dart';
import '../../core/localization/app_strings.dart';
import '../../core/providers/history_provider.dart';

class IrrigationScreen extends ConsumerStatefulWidget {
  const IrrigationScreen({super.key});
  static const routePath = '/irrigation';

  @override
  ConsumerState<IrrigationScreen> createState() => _IrrigationScreenState();
}

class _IrrigationScreenState extends ConsumerState<IrrigationScreen> {
  Map<String, dynamic>? _plan;
  bool _isLoading = false;
  WeatherData? _weather;
  List<WeatherForecast> _forecast = [];
  String _selectedStage = 'Vegetative';
  double _soilMoisture = 0.25;
  
  late FlutterTts _flutterTts;
  bool _isSpeaking = false;

  final List<String> _stages = ['Seedling', 'Vegetative', 'Flowering', 'Maturity'];

  static const String baseUrl = 'http://127.0.0.1:8000';

  @override
  void initState() {
    super.initState();
    _plan = Hive.box<Map>('cache').get('irrigation_last')?.cast<String, dynamic>();
    _initTts();
    _fetchWeather();
  }

  void _initTts() {
    _flutterTts = FlutterTts();
    _flutterTts.setLanguage("ta-IN");
    _flutterTts.setCompletionHandler(() => setState(() => _isSpeaking = false));
  }

  Future<void> _fetchWeather() async {
    final service = WeatherService();
    final weather = await service.getCurrentWeather();
    final forecast = await service.get5DayForecast();
    if (mounted) {
      setState(() {
        _weather = weather;
        _forecast = forecast;
      });
      // Auto-generate plan on load once weather is ready
      _generatePlan();
    }
  }

  Future<void> _generatePlan() async {
    setState(() => _isLoading = true);
    try {
      final req = {
        'crop_type': 'Kambu',
        'growth_stage': _selectedStage,
        'soil_moisture': _soilMoisture,
        'temp_c': _weather?.temp ?? 30,
        'humidity': _weather?.humidity ?? 60,
        'rain_probability': _weather?.rainProb ?? 0.1,
      };

      final res = await http.post(
        Uri.parse('$baseUrl/ai/irrigation/recommend'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(req),
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        Hive.box<Map>('cache').put('irrigation_last', data);
        setState(() => _plan = Map<String, dynamic>.from(data));
        
        // Add to history
        ref.read(historyProvider.notifier).addItem(
          titleKey: 'history_irrigation',
          subtitle: '${data['liters_per_acre']}',
          icon: Icons.water_drop_rounded,
        );
      }
    } catch (e) {
      debugPrint('Error generating plan: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _speakAdvice() async {
    if (_plan == null) return;
    if (_isSpeaking) {
      await _flutterTts.stop();
      setState(() => _isSpeaking = false);
      return;
    }
    setState(() => _isSpeaking = true);
    await _flutterTts.speak(_plan!['tamil_advice']);
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    return GradientScaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(s.t('smart_irrigation')),
        actions: [
          if (_plan != null)
            IconButton(
              icon: Icon(_isSpeaking ? Icons.stop_circle_rounded : Icons.volume_up_rounded),
              onPressed: _speakAdvice,
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
        children: [
          _buildWeatherHeader(),
          const SizedBox(height: 14),
          _buildForecastSection(),
          const SizedBox(height: 14),
          _buildInputCard(),
          const SizedBox(height: 14),
          if (_isLoading)
            const Center(child: CircularProgressIndicator())
          else if (_plan != null)
            _buildDecisionCard(),
          const SizedBox(height: 14),
          _buildWaterUsageCard(),
        ],
      ),
    );
  }

  Widget _buildWeatherHeader() {
    final s = ref.watch(stringsProvider);
    return GlassCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _weather?.condition ?? s.t('fetching_weather'),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  '${_weather?.temp.round() ?? "--"}°C • ${s.t('humidity')}: ${_weather?.humidity.round() ?? "--"}%',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const Icon(Icons.wb_sunny_rounded, color: AppColors.gold, size: 40)
              .animate(onPlay: (controller) => controller.repeat())
              .shimmer(duration: 2.seconds, color: Colors.white30)
              .shake(hz: 0.5),
        ],
      ),
    );
  }

  Widget _buildInputCard() {
    final s = ref.watch(stringsProvider);
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.t('field_status'), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                flex: 1,
                child: MoistureCircularGauge(moisture: _soilMoisture),
              ),
              const SizedBox(width: 20),
              Expanded(
                flex: 2,
                child: Column(
                  children: [
                    Text('${s.t('soil_moisture')}: ${(_soilMoisture * 100).round()}%'),
                    Slider(
                      value: _soilMoisture,
                      onChanged: (v) => setState(() => _soilMoisture = v),
                      activeColor: AppColors.skyBlue,
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: _selectedStage,
                      decoration: InputDecoration(
                        labelText: s.t('growth_stage'),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      items: _stages.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                      onChanged: (v) => setState(() => _selectedStage = v!),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          NeuButton(label: s.t('get_advice'), icon: Icons.water_drop_rounded, onPressed: _generatePlan),
        ],
      ),
    );
  }

  Widget _buildDecisionCard() {
    final water = _plan!['water_today'] == true;
    final color = water ? AppColors.skyBlue : AppColors.warning;
    
    final s = ref.watch(stringsProvider);
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(s.t('decision'), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
              if (_plan!['rain_skip_alert'])
                Chip(label: Text(s.t('rain_skip'), style: const TextStyle(fontSize: 10, color: Colors.white)), backgroundColor: Colors.blueAccent),
            ],
          ),
          const SizedBox(height: 16),
          Center(
            child: Column(
              children: [
                Icon(water ? Icons.water_drop_rounded : Icons.sunny, color: color, size: 80)
                    .animate(onPlay: (controller) => controller.repeat())
                    .scale(duration: 1.seconds, begin: const Offset(0.9, 0.9), end: const Offset(1.1, 1.1), curve: Curves.easeInOut)
                    .then()
                    .scale(duration: 1.seconds, begin: const Offset(1.1, 1.1), end: const Offset(0.9, 0.9), curve: Curves.easeInOut),
                const SizedBox(height: 10),
                Text(
                  water ? s.t('yes_water') : s.t('no_water'),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900, color: color),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _StatRow(label: s.t('liters_per_acre'), value: '${_plan!['liters_per_acre']} L', icon: Icons.straighten),
          _StatRow(label: s.t('next_irrigation'), value: '${s.t('today')} ${_plan!['next_irrigation_days']}', icon: Icons.calendar_today),
          _StatRow(label: s.t('reasoning'), value: _plan!['reasoning'], icon: Icons.info_outline),
          const Divider(),
          Text(
            _plan!['tamil_advice'],
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primaryGreen),
          ),
          if (_plan!['drought_warning'])
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text('⚠️ ${s.t('drought_warning')}', style: TextStyle(color: AppColors.danger, fontWeight: FontWeight.bold, fontSize: 12)),
            ),
          const SizedBox(height: 14),
          _buildSavingTips(),
        ],
      ),
    );
  }

  Widget _buildSavingTips() {
    final tips = [
      {'icon': Icons.timer_outlined, 'tip': 'Irrigate in the early morning to reduce evaporation loss.'},
      {'icon': Icons.grass_rounded, 'tip': 'Use mulching to retain soil moisture for 30% longer.'},
      {'icon': Icons.settings_input_antenna_rounded, 'tip': 'Check drip nozzles regularly for blocks to ensure even watering.'},
    ];

    final s = ref.watch(stringsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(s.t('water_saving_tips'), style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(height: 10),
        SizedBox(
          height: 100,
          child: PageView.builder(
            itemCount: tips.length,
            itemBuilder: (context, index) {
              return GlassCard(
                child: Row(
                  children: [
                    Icon(tips[index]['icon'] as IconData, color: AppColors.gold, size: 30),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Text(
                        tips[index]['tip'] as String,
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const Center(
          child: Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text('Swipe for more tips •', style: TextStyle(fontSize: 10, color: Colors.white54)),
          ),
        ),
      ],
    );
  }

  Widget _buildForecastSection() {
    final s = ref.watch(stringsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(s.t('forecast_5day'), style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(height: 10),
        SizedBox(
          height: 100,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _forecast.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final f = _forecast[index];
              return GlassCard(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      index == 0 ? s.t('today') : '${f.date.day}/${f.date.month}',
                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Icon(_getWeatherIcon(f.condition), size: 20, color: AppColors.skyBlue),
                    const SizedBox(height: 6),
                    Text('${f.temp.round()}°C', style: const TextStyle(fontWeight: FontWeight.w900)),
                    Text('${(f.rainProb * 100).round()}% 💧', style: const TextStyle(fontSize: 10, color: Colors.blueAccent)),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  IconData _getWeatherIcon(String condition) {
    condition = condition.toLowerCase();
    if (condition.contains('cloud')) return Icons.cloud_rounded;
    if (condition.contains('rain')) return Icons.water_drop_rounded;
    if (condition.contains('clear')) return Icons.wb_sunny_rounded;
    return Icons.wb_cloudy_rounded;
  }

  Widget _buildWaterUsageCard() {
    final s = ref.watch(stringsProvider);
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.t('water_usage_tracker'), style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 16),
          const WaterUsageChart(),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${s.t('weekly_savings')}:', style: const TextStyle(fontWeight: FontWeight.bold)),
              Text('4,500 Liters 💧', style: TextStyle(color: AppColors.success, fontWeight: FontWeight.w900)),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatRow({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.soilBrown.withValues(alpha: 0.6)),
          const SizedBox(width: 10),
          Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700))),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}
