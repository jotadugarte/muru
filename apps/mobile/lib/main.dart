import 'package:flutter/material.dart';
import 'package:muru_data/muru_data.dart';
import 'package:muru_mobile/household_bootstrap.dart';

void main() {
  final db = MuruDatabase.memory();
  final bootstrap = HouseholdBootstrap(CimientosRepository(db));
  runApp(MuruSmokeApp(bootstrap: bootstrap));
}
