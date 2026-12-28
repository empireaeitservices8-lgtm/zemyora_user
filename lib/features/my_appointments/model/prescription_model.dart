class PrescribedMedicine {
  final String name;
  final String details;

  const PrescribedMedicine({
    required this.name,
    required this.details,
  });

  factory PrescribedMedicine.fromJson(Map<String, dynamic> json) {
    final name =
        (json['name'] ?? json['medicine_name'] ?? 'Medicine').toString();
    final parts = <String>[];
    for (final k in ['dosage', 'frequency', 'duration', 'instructions']) {
      final v = json[k]?.toString().trim() ?? '';
      if (v.isNotEmpty) parts.add(v);
    }
    return PrescribedMedicine(
      name: name,
      details: parts.isNotEmpty
          ? parts.join(' · ')
          : (json['details'] ?? '').toString(),
    );
  }
}
