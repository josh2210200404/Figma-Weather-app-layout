class ForecastDay {
  final DateTime date;
  final double minC;
  final double maxC;
  final String iconCode;
  final String description;

  ForecastDay({
    required this.date,
    required this.minC,
    required this.maxC,
    required this.iconCode,
    required this.description,
  });
}
