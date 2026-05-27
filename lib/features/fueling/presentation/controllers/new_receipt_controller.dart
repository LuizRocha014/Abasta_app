import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/domain/fuel_type.dart';
import '../../domain/entities/new_fuel_entry.dart';
import '../providers/fueling_providers.dart';

enum ReceiptStep { capture, form, done }

class NewReceiptState {
  const NewReceiptState({
    this.step = ReceiptStep.capture,
    this.station = 'Posto Shell Centro',
    this.fuel = FuelType.gasolina,
    this.liters = '38,500',
    this.pricePerLiter = '5,89',
    this.total = '226,75',
    this.km = '',
    this.saving = false,
    this.error,
  });

  final ReceiptStep step;
  final String station;
  final FuelType fuel;
  final String liters;
  final String pricePerLiter;
  final String total;
  final String km;
  final bool saving;
  final String? error;

  NewReceiptState copyWith({
    ReceiptStep? step,
    String? station,
    FuelType? fuel,
    String? liters,
    String? pricePerLiter,
    String? total,
    String? km,
    bool? saving,
    String? error,
    bool clearError = false,
  }) {
    return NewReceiptState(
      step: step ?? this.step,
      station: station ?? this.station,
      fuel: fuel ?? this.fuel,
      liters: liters ?? this.liters,
      pricePerLiter: pricePerLiter ?? this.pricePerLiter,
      total: total ?? this.total,
      km: km ?? this.km,
      saving: saving ?? this.saving,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class NewReceiptController extends Notifier<NewReceiptState> {
  @override
  NewReceiptState build() => const NewReceiptState();

  void reset() => state = const NewReceiptState();

  /// Camera/gallery/manual all advance to the form (the "cupom lido" step).
  void captureDone() => state = state.copyWith(step: ReceiptStep.form);
  void retakePhoto() => state = state.copyWith(step: ReceiptStep.capture);

  void setStation(String v) => state = state.copyWith(station: v);
  void setFuel(FuelType v) => state = state.copyWith(fuel: v);
  void setLiters(String v) => state = state.copyWith(liters: v);
  void setPricePerLiter(String v) => state = state.copyWith(pricePerLiter: v);
  void setTotal(String v) => state = state.copyWith(total: v);
  void setKm(String v) => state = state.copyWith(km: v);

  Future<void> save() async {
    state = state.copyWith(saving: true, clearError: true);

    final draft = NewFuelEntry(
      station: state.station,
      fuel: state.fuel,
      liters: _toDouble(state.liters),
      pricePerLiter: _toDouble(state.pricePerLiter),
      total: _toDouble(state.total),
      km: state.km.trim().isEmpty ? null : _toInt(state.km),
    );

    final result = await ref.read(createEntryProvider).call(draft);
    result.fold(
      (failure) =>
          state = state.copyWith(saving: false, error: failure.message),
      (_) {
        // Refresh dependent screens with the new entry.
        ref.invalidate(dashboardProvider);
        ref.invalidate(entriesProvider);
        state = state.copyWith(saving: false, step: ReceiptStep.done);
      },
    );
  }

  static double _toDouble(String v) {
    final normalized = v.replaceAll('.', '').replaceAll(',', '.');
    return double.tryParse(normalized) ?? 0;
  }

  static int _toInt(String v) =>
      int.tryParse(v.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
}

final newReceiptControllerProvider =
    NotifierProvider<NewReceiptController, NewReceiptState>(
        NewReceiptController.new);
