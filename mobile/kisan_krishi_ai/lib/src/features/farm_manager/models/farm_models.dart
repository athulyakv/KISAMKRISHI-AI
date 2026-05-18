

enum ExpenseCategory { Seeds, Fertilizer, Pesticide, Labor, Equipment, Other }
enum GrowthStage { Sowing, Germination, Vegetative, Flowering, Harvest }

class FarmField {
  final String id;
  final String name;
  final String? location;
  final double sizeAcres;
  final String soilType;
  final String irrigationType;
  final DateTime createdAt;

  FarmField({
    required this.id,
    required this.name,
    this.location,
    required this.sizeAcres,
    required this.soilType,
    required this.irrigationType,
    required this.createdAt,
  });

  factory FarmField.fromJson(Map<String, dynamic> json) => FarmField(
    id: json['id'],
    name: json['name'],
    location: json['location'],
    sizeAcres: (json['size_acres'] as num).toDouble(),
    soilType: json['soil_type'],
    irrigationType: json['irrigation_type'],
    createdAt: DateTime.parse(json['created_at']),
  );
}

class CropCycle {
  final String id;
  final String fieldId;
  final String cropType;
  final DateTime sowingDate;
  final DateTime? expectedHarvestDate;
  final GrowthStage currentStage;
  final int ageDays;

  CropCycle({
    required this.id,
    required this.fieldId,
    required this.cropType,
    required this.sowingDate,
    this.expectedHarvestDate,
    required this.currentStage,
    required this.ageDays,
  });

  factory CropCycle.fromJson(Map<String, dynamic> json) => CropCycle(
    id: json['id'],
    fieldId: json['field_id'],
    cropType: json['crop_type'],
    sowingDate: DateTime.parse(json['sowing_date']),
    expectedHarvestDate: json['expected_harvest_date'] != null ? DateTime.parse(json['expected_harvest_date']) : null,
    currentStage: GrowthStage.values.firstWhere((e) => e.toString().split('.').last == json['current_stage']),
    ageDays: json['age_days'],
  );
}

class FarmExpense {
  final String id;
  final String cropCycleId;
  final ExpenseCategory category;
  final double amount;
  final String? description;
  final DateTime date;

  FarmExpense({
    required this.id,
    required this.cropCycleId,
    required this.category,
    required this.amount,
    this.description,
    required this.date,
  });

  factory FarmExpense.fromJson(Map<String, dynamic> json) => FarmExpense(
    id: json['id'],
    cropCycleId: json['crop_cycle_id'],
    category: ExpenseCategory.values.firstWhere((e) => e.toString().split('.').last == json['category']),
    amount: (json['amount'] as num).toDouble(),
    description: json['description'],
    date: DateTime.parse(json['date']),
  );
}

class FarmAnalytics {
  final double totalExpenses;
  final double totalRevenue;
  final double netProfit;
  final double roi;
  final double expectedYield;
  final Map<String, double> expenseBreakdown;

  FarmAnalytics({
    required this.totalExpenses,
    required this.totalRevenue,
    required this.netProfit,
    required this.roi,
    required this.expectedYield,
    required this.expenseBreakdown,
  });

  factory FarmAnalytics.fromJson(Map<String, dynamic> json) => FarmAnalytics(
    totalExpenses: (json['total_expenses'] as num).toDouble(),
    totalRevenue: (json['total_revenue'] as num).toDouble(),
    netProfit: (json['net_profit'] as num).toDouble(),
    roi: (json['roi'] as num).toDouble(),
    expectedYield: (json['expected_yield'] as num).toDouble(),
    expenseBreakdown: Map<String, double>.from(json['expense_breakdown'].map((k, v) => MapEntry(k, (v as num).toDouble()))),
  );
}
