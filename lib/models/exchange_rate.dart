class ExchangeRateSnapshot {
  const ExchangeRateSnapshot({
    required this.sgdToMyr,
    this.rateDate,
    this.fetchedAt,
    this.sourceLabel = 'Indicative Reference Rate',
    this.isLive = false,
  });

  static const double defaultSgdToMyr = 3.2030;

  final double sgdToMyr;
  final String? rateDate;
  final DateTime? fetchedAt;
  final String sourceLabel;
  final bool isLive;

  double get myrToSgd => sgdToMyr > 0 ? 1.0 / sgdToMyr : 0.0;

  double convertSgdToMyr(num sgdAmount) => sgdAmount * sgdToMyr;

  double convertMyrToSgd(num myrAmount) => myrAmount * myrToSgd;

  String formatSgdFromMyr(num rmAmount, {int decimals = 2}) {
    final sgd = convertMyrToSgd(rmAmount);
    return decimals == 0
        ? sgd.toStringAsFixed(0)
        : sgd.toStringAsFixed(decimals);
  }

  String formatMyrFromSgd(num sgdAmount, {int decimals = 2}) {
    final rm = convertSgdToMyr(sgdAmount);
    return decimals == 0 ? rm.toStringAsFixed(0) : rm.toStringAsFixed(decimals);
  }
}
