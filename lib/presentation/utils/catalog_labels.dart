import 'package:flutter/material.dart';
import '../../domain/entities/equipment.dart';

/// Textos e íconos visibles para el catálogo.
extension EquipmentTypeLabel on EquipmentType {
  String get label => switch (this) {
        EquipmentType.machine => 'Máquina',
        EquipmentType.cable => 'Polea',
        EquipmentType.freeWeight => 'Peso libre',
        EquipmentType.bodyweight => 'Peso corporal',
        EquipmentType.cardio => 'Cardio',
        EquipmentType.other => 'Otro',
      };

  IconData get icon => switch (this) {
        EquipmentType.machine => Icons.precision_manufacturing_outlined,
        EquipmentType.cable => Icons.cable,
        EquipmentType.freeWeight => Icons.fitness_center,
        EquipmentType.bodyweight => Icons.accessibility_new,
        EquipmentType.cardio => Icons.directions_run,
        EquipmentType.other => Icons.category_outlined,
      };
}

/// Rangos de repeticiones sugeridos (PLAN.md §6.5).
const List<(int, int)> repRangePresets = [(4, 6), (6, 8), (8, 12), (12, 15), (15, 20)];

/// Tiempos de descanso sugeridos en segundos (PLAN.md §6.5).
const List<int> restPresetsSeconds = [45, 60, 90, 120, 180, 300];
