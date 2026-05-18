class DiseaseResult {
  final String diseaseName;
  final double confidenceScore;
  final int severityPercentage;
  final String severityLevel; // Low, Medium, High
  final String organicTreatment;
  final String chemicalTreatment;
  final String tamilAdvice;

  DiseaseResult({
    required this.diseaseName,
    required this.confidenceScore,
    required this.severityPercentage,
    required this.severityLevel,
    required this.organicTreatment,
    required this.chemicalTreatment,
    required this.tamilAdvice,
  });

  factory DiseaseResult.fromJson(Map<String, dynamic> json) {
    int severity = json['severity_pct'] ?? 0;
    String level = severity < 30 ? "Low" : severity < 60 ? "Medium" : "High";
    
    return DiseaseResult(
      diseaseName: json['disease'] ?? "Unknown",
      confidenceScore: 0.95, // Backend placeholder
      severityPercentage: severity,
      severityLevel: level,
      organicTreatment: json['organic_treatment'] ?? "",
      chemicalTreatment: json['chemical_treatment'] ?? "",
      tamilAdvice: json['tamil_advice'] ?? "",
    );
  }

  factory DiseaseResult.mock(String disease, double confidence) {
    int severity = disease == "Healthy Leaf" ? 0 : 45 + (confidence * 40).toInt();
    String level = severity < 30 ? "Low" : severity < 60 ? "Medium" : "High";

    return DiseaseResult(
      diseaseName: disease,
      confidenceScore: confidence,
      severityPercentage: severity,
      severityLevel: level,
      organicTreatment: "வேப்பெண்ணெய் (Neem oil) 5 மிலி/லிட்டர் கலந்து தெளிக்கவும்.",
      chemicalTreatment: "Metalaxyl + Mancozeb பரிந்துரைக்கப்பட்ட அளவு பயன்படுத்தவும்.",
      tamilAdvice: "உங்கள் பயிரில் $disease நோய் கண்டறியப்பட்டுள்ளது. உடனடியாக உரிய சிகிச்சை அளிக்கவும்.",
    );
  }
}
