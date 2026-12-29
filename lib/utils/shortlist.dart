import '../models/spa.dart';

enum ShortlistSort { saved, cheapest, area }

extension ShortlistSortLabel on ShortlistSort {
  String get label => switch (this) {
    ShortlistSort.saved => 'Saved order',
    ShortlistSort.cheapest => 'Cheapest',
    ShortlistSort.area => 'By area',
  };
}

List<Spa> sortShortlist(List<Spa> spas, ShortlistSort sort) {
  final sorted = List<Spa>.of(spas);
  switch (sort) {
    case ShortlistSort.saved:
      break;
    case ShortlistSort.cheapest:
      sorted.sort((a, b) => a.minPriceRm.compareTo(b.minPriceRm));
    case ShortlistSort.area:
      sorted.sort((a, b) => a.area.compareTo(b.area));
  }
  return sorted;
}

/// Cheapest and priciest entry price across the shortlist (priced spas only).
({int minRm, int maxRm})? shortlistBudget(List<Spa> spas) {
  final priced = spas.where((s) => s.minPriceRm > 0).toList();
  if (priced.isEmpty) return null;
  var lo = priced.first.minPriceRm;
  var hi = priced.first.maxPriceRm > 0
      ? priced.first.maxPriceRm
      : priced.first.minPriceRm;
  for (final s in priced) {
    if (s.minPriceRm < lo) lo = s.minPriceRm;
    final top = s.maxPriceRm > 0 ? s.maxPriceRm : s.minPriceRm;
    if (top > hi) hi = top;
  }
  return (minRm: lo, maxRm: hi);
}

/// Plain-text shortlist, safe to paste into chats (no PII, no tracking).
String buildShortlistText(List<Spa> spas) {
  final buffer = StringBuffer('My JB spa shortlist (JB SPALAH):\n');
  for (var i = 0; i < spas.length; i++) {
    final s = spas[i];
    buffer.writeln(
      '${i + 1}. ${s.name} – ${s.area} – ${s.priceRangeLabel} – ${s.shortCrossingLabel}',
    );
  }
  return buffer.toString().trimRight();
}
