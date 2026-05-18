import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/disease_result.dart';
import '../services/ai_service.dart';
import '../services/location_service.dart';
import '../../../core/providers/history_provider.dart';

final aiServiceProvider = Provider<AIService>((ref) {
  final service = getService();
  service.loadModel(); 
  ref.onDispose(() => service.dispose());
  return service;
});

final locationServiceProvider = Provider<LocationService>((ref) => LocationService());

class CropDoctorState {
  final bool isProcessing;
  final DiseaseResult? result;
  final List<ShopLocation>? nearbyShops;
  final String? error;

  CropDoctorState({
    this.isProcessing = false,
    this.result,
    this.nearbyShops,
    this.error,
  });

  CropDoctorState copyWith({
    bool? isProcessing,
    DiseaseResult? result,
    List<ShopLocation>? nearbyShops,
    String? error,
  }) {
    return CropDoctorState(
      isProcessing: isProcessing ?? this.isProcessing,
      result: result ?? this.result,
      nearbyShops: nearbyShops ?? this.nearbyShops,
      error: error ?? this.error,
    );
  }
}

class CropDoctorNotifier extends StateNotifier<CropDoctorState> {
  final AIService _aiService;
  final LocationService _locationService;
  final Ref _ref;

  CropDoctorNotifier(this._aiService, this._locationService, this._ref) : super(CropDoctorState());

  Future<void> analyzeImage(Uint8List imageBytes) async {
    state = state.copyWith(isProcessing: true, error: null);

    try {
      final result = await _aiService.predict(imageBytes);
      final shops = await _locationService.getNearbyFertilizerShops();

      state = state.copyWith(
        isProcessing: false,
        result: result,
        nearbyShops: shops,
      );

      // Add to history
      _ref.read(historyProvider.notifier).addItem(
        titleKey: 'history_disease',
        subtitle: result.diseaseName,
        icon: Icons.bug_report_rounded,
      );
    } catch (e) {
      state = state.copyWith(
        isProcessing: false,
        error: e.toString(),
      );
    }
  }

  void reset() {
    state = CropDoctorState();
  }
}

final cropDoctorProvider = StateNotifierProvider<CropDoctorNotifier, CropDoctorState>((ref) {
  final aiService = ref.watch(aiServiceProvider);
  final locationService = ref.watch(locationServiceProvider);
  return CropDoctorNotifier(aiService, locationService, ref);
});
