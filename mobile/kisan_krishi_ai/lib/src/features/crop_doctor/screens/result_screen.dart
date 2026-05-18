import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/localization/app_strings.dart';

import '../providers/crop_doctor_provider.dart';

class ResultScreen extends ConsumerStatefulWidget {
  final Uint8List imageBytes;

  const ResultScreen({Key? key, required this.imageBytes}) : super(key: key);

  @override
  ConsumerState<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends ConsumerState<ResultScreen> with SingleTickerProviderStateMixin {
  // final FlutterTts flutterTts = FlutterTts();
  late TabController _tabController;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    // _initTts();
  }

  Future<void> _initTts() async {
    /*
    await flutterTts.setLanguage("ta-IN"); // Tamil
    await flutterTts.setSpeechRate(0.5);
    
    flutterTts.setCompletionHandler(() {
      if (mounted) {
        setState(() {
          _isPlaying = false;
        });
      }
    });
    */
  }

  Future<void> _playVoice(String text) async {
    /*
    if (_isPlaying) {
      await flutterTts.stop();
      setState(() => _isPlaying = false);
    } else {
      setState(() => _isPlaying = true);
      await flutterTts.speak(text);
    }
    */
  }

  @override
  void dispose() {
    // flutterTts.stop();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(cropDoctorProvider);

    final s = ref.watch(stringsProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('analysis_result')),
        backgroundColor: Colors.green.shade800,
        elevation: 0,
      ),
      body: state.isProcessing
          ? _buildLoadingState()
          : state.error != null
              ? _buildErrorState(state.error!)
              : state.result != null
                  ? _buildResultState(state)
                  : const Center(child: Text("No data")),
    );
  }

  Widget _buildLoadingState() {
    final s = ref.watch(stringsProvider);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: Colors.green),
          const SizedBox(height: 20),
          Text(s.t('analyzing_crop'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    final s = ref.watch(stringsProvider);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 60),
            const SizedBox(height: 16),
            Text(error, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: Text(s.t('try_again')),
            )
          ],
        ),
      ),
    );
  }

  // Helper: get disease color per class
  Color _getDiseaseColor(String disease) {
    switch (disease) {
      case "Healthy Leaf":      return const Color(0xFF2E7D32);
      case "Downy Mildew":      return const Color(0xFF1565C0);
      case "Rust":              return const Color(0xFFBF360C);
      case "Ergot":             return const Color(0xFF4A148C);
      case "Smut":              return const Color(0xFF37474F);
      case "Blast":             return const Color(0xFFE65100);
      case "Leaf Spot":         return const Color(0xFF827717);
      case "Invalid Crop":      return const Color(0xFFB71C1C);
      default:                  return const Color(0xFF2E7D32);
    }
  }

  // Helper: get disease icon per class
  IconData _getDiseaseIcon(String disease) {
    switch (disease) {
      case "Healthy Leaf":      return Icons.check_circle_outline;
      case "Downy Mildew":      return Icons.water_drop;
      case "Rust":              return Icons.grain;
      case "Ergot":             return Icons.coronavirus;
      case "Smut":              return Icons.cloud;
      case "Blast":             return Icons.whatshot;
      case "Leaf Spot":         return Icons.blur_on;
      case "Invalid Crop":      return Icons.warning_amber_rounded;
      default:                  return Icons.eco;
    }
  }

  Widget _buildResultState(CropDoctorState state) {
    final s = ref.watch(stringsProvider);
    final result = state.result!;
    final isHealthy = result.diseaseName == "Healthy Leaf";
    final isInvalid = result.diseaseName == "Invalid Crop" || result.diseaseName == "Not Kambu";
    final diseaseColor = _getDiseaseColor(result.diseaseName);
    final diseaseIcon = _getDiseaseIcon(result.diseaseName);
    final severityColor = result.severityLevel == "Low"
        ? Colors.green
        : (result.severityLevel == "Medium" ? Colors.orange : Colors.red);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Header Card (dynamic color + icon per disease) ──
          Container(
            color: diseaseColor,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Image.memory(widget.imageBytes,
                      height: 200, width: double.infinity, fit: BoxFit.cover),
                ),
                const SizedBox(height: 18),
                Icon(diseaseIcon, color: Colors.white, size: 48),
                const SizedBox(height: 8),
                Text(
                  result.diseaseName,
                  style: const TextStyle(
                      fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                // Status badge
                if (isInvalid)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(20)),
                    child: const Text(
                      "Please upload a Kambu leaf photo",
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                  )
                else if (isHealthy)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                        color: Colors.greenAccent.shade700,
                        borderRadius: BorderRadius.circular(20)),
                    child: const Text("Your Kambu crop is healthy!",
                        style: TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold)),
                  )
                else
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                            color: Colors.white24,
                            borderRadius: BorderRadius.circular(20)),
                        child: Text(
                          "Confidence: ${(result.confidenceScore * 100).toStringAsFixed(1)}%",
                          style: const TextStyle(
                              color: Colors.white, fontWeight: FontWeight.w500),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                            color: severityColor,
                            borderRadius: BorderRadius.circular(20)),
                        child: Text("Severity: ${result.severityLevel}",
                            style: const TextStyle(
                                color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                // Tamil advice + audio
                if (!isInvalid) ...[
                  const SizedBox(height: 14),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white12,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      result.tamilAdvice,
                      style: const TextStyle(
                          color: Colors.white, fontSize: 14, height: 1.6),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: () => _playVoice(result.tamilAdvice),
                    icon: Icon(_isPlaying ? Icons.stop : Icons.volume_up),
                    label: Text(
                        _isPlaying ? s.t('stop_audio') : s.t('listen_tamil')),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: diseaseColor,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30)),
                    ),
                  ),
                ],
              ],
            ),
          ),

          if (!isHealthy && !isInvalid) ...[
            // ── Treatment Tabs (color-coded per disease) ──
            Container(
              color: Colors.white,
              child: TabBar(
                controller: _tabController,
                labelColor: diseaseColor,
                unselectedLabelColor: Colors.grey,
                indicatorColor: diseaseColor,
                tabs: [
                  Tab(text: s.t('organic_treatment')),
                  Tab(text: s.t('chemical_treatment')),
                ],
              ),
            ),
            SizedBox(
              height: 230,
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildTreatmentCard(
                      result.organicTreatment, Icons.eco, const Color(0xFF2E7D32)),
                  _buildTreatmentCard(
                      result.chemicalTreatment, Icons.science, diseaseColor),
                ],
              ),
            ),
          ],

          // Nearby Shops
          if (state.nearbyShops != null && state.nearbyShops!.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.t('nearby_shops'),
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  ...state.nearbyShops!.map((shop) => Card(
                    elevation: 2,
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      leading: const Icon(Icons.store, color: Colors.blue),
                      title: Text(shop.name),
                      trailing: Text("${shop.distanceKm} km"),
                    ),
                  )).toList(),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTreatmentCard(String text, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Card(
        elevation: 0,
        color: color.withOpacity(0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: BorderSide(color: color.withOpacity(0.5)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 30),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (text.contains('[BEST FOR LOW]'))
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        margin: const EdgeInsets.only(bottom: 4),
                        decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(4)),
                        child: const Text('RECOMMENDED FOR LOW SEVERITY', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                    if (text.contains('[FAST SOLUTION]'))
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        margin: const EdgeInsets.only(bottom: 4),
                        decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(4)),
                        child: const Text('IMMEDIATE ACTION REQUIRED', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                    Text(
                      text.replaceAll('[BEST FOR LOW] ', '').replaceAll('[FAST SOLUTION] ', ''),
                      style: const TextStyle(fontSize: 16, height: 1.5, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
