import 'dart:developer';

import 'package:ampora/modal/VehicleDetailsModal.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class VehicleProvider extends ChangeNotifier {
  Vehicle? _vehicle;

  Vehicle? get vehicle => _vehicle;

  // Method to set the vehicle (used when user enter data in VehicleDetailsScreen)
  void setVehicle(Vehicle vehicle) {
    _vehicle = vehicle;
    _calculateEfficiency();
    notifyListeners();
  }

  // Update Battery Swaps
  void updateSwaps(int swaps) {
    if (_vehicle != null) {
      _vehicle!.batterySwaps = swaps;
      _calculateEfficiency();
      notifyListeners();
    }
  }

  // Update Charging Cycles
  void updateChargingCycles(int cycles) {
    if (_vehicle != null) {
      _vehicle!.chargingCycles = cycles;
      _calculateEfficiency();
      notifyListeners();
    }
  }

  // Internal method to calculate battery efficiency
  void _calculateEfficiency() {
    if (_vehicle == null) return;

    double original = _vehicle!.originalRange.toDouble();
    double current = _vehicle!.currentRange.toDouble();
    double age = _vehicle!.batteryAge.toDouble();
    double cycles = _vehicle!.chargingCycles.toDouble();
    double swaps = _vehicle!.batterySwaps.toDouble();

    double efficiency = 0.0;
    if (original > 0) {
      efficiency = (current / original) * 100;
      efficiency -= cycles * 0.05;
      efficiency -= (age / 12) * 1.0;
      efficiency -= swaps * 0.02;

      if (efficiency < 0) efficiency = 0;
      if (efficiency > 100) efficiency = 100;
    }

    _vehicle!.batteryEfficiency = efficiency;
  }

  Future<Vehicle?> fetchVehicle() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;
    log("$user");

    log("${user.uid}");

    final doc =
        await FirebaseFirestore.instance
            .collection('vehicles')
            .doc(user.uid)
            .get();

    if (!doc.exists) return null;

    final data = doc.data()!;
    return Vehicle(
      make: data['make'],
      model: data['model'],
      year: data['year'],
      vehicletype: data['vehicletype'],
      batteryCapacity: data['batteryCapacity'],
      originalRange: data['originalRange'],
      currentRange: data['currentRange'],
      batteryAge: data['batteryAge'],
      chargingCycles: data['chargingCycles'],
      batterySwaps: data['batterySwaps'],
      chargingType: data['chargingType'],
      registrationNumber: data['registrationNumber'],
      batteryEfficiency: data['batteryEfficiency'].toDouble(),
    );
  }
}
