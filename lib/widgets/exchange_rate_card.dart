import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../state/exchange_rate_controller.dart';
import '../theme/app_theme.dart';

Future<void> showExchangeRateConverterSheet(
  BuildContext context,
  ExchangeRateController controller, {
  double? initialAmount,
  bool startMyrToSgd = true,
}) async {
  controller.ensureLoaded();
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColors.surfaceCard,
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            0,
            16,
            MediaQuery.viewInsetsOf(sheetContext).bottom + 20,
          ),
          child: SingleChildScrollView(
            child: ExchangeRateConverterCard(
              controller: controller,
              initialAmount: initialAmount,
              startMyrToSgd: startMyrToSgd,
              elevatedBorder: false,
            ),
          ),
        ),
      );
    },
  );
}

class ExchangeRateConverterCard extends StatefulWidget {
  const ExchangeRateConverterCard({
    super.key,
    required this.controller,
    this.initialAmount,
    this.startMyrToSgd = true,
    this.elevatedBorder = true,
  });

  final ExchangeRateController controller;
  final double? initialAmount;
  final bool startMyrToSgd;
  final bool elevatedBorder;

  @override
  State<ExchangeRateConverterCard> createState() =>
      _ExchangeRateConverterCardState();
}

class _ExchangeRateConverterCardState extends State<ExchangeRateConverterCard> {
  late bool _isMyrToSgd;
  late final TextEditingController _amountController;

  static const List<int> _quickAmounts = [50, 100, 150, 250];

  @override
  void initState() {
    super.initState();
    _isMyrToSgd = widget.startMyrToSgd;
    final seed = widget.initialAmount;
    final initialText = seed == null
        ? '100'
        : (seed == seed.roundToDouble()
              ? seed.toStringAsFixed(0)
              : seed.toStringAsFixed(2));
    _amountController = TextEditingController(text: initialText);
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _swapDirection() {
    setState(() {
      _isMyrToSgd = !_isMyrToSgd;
    });
  }

  double get _parsedAmount {
    final cleaned = _amountController.text.trim();
    final value = double.tryParse(cleaned);
    if (value == null || value.isNaN || value.isInfinite || value < 0) {
      return 0.0;
    }
    return value;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final snapshot = widget.controller.snapshot;
        final amount = _parsedAmount;
        final converted = _isMyrToSgd
            ? snapshot.convertMyrToSgd(amount)
            : snapshot.convertSgdToMyr(amount);

        final fromLabel = _isMyrToSgd ? 'MYR (RM)' : 'SGD (S\$)';
        final toLabel = _isMyrToSgd ? 'SGD (S\$)' : 'MYR (RM)';
        final formattedResult = _isMyrToSgd
            ? 'S\$ ${converted.toStringAsFixed(2)}'
            : 'RM ${converted.toStringAsFixed(2)}';

        final dateNote = snapshot.rateDate != null
            ? ' • ${snapshot.rateDate}'
            : '';

        final cardContent = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.terracottaSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.currency_exchange_rounded,
                    size: 19,
                    color: AppColors.terracottaInk,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'MYR ⇄ SGD Exchange Rate',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                      Text(
                        snapshot.isLive
                            ? 'Live reference$dateNote'
                            : '${snapshot.sourceLabel}$dateNote',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.muted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Refresh exchange rate',
                  onPressed: widget.controller.isLoading
                      ? null
                      : widget.controller.refresh,
                  icon: widget.controller.isLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.emerald,
                          ),
                        )
                      : const Icon(
                          Icons.refresh_rounded,
                          color: AppColors.emerald,
                        ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _RatePairPill(
                    pair: 'SGD → MYR',
                    rateText:
                        '1 SGD = RM ${snapshot.sgdToMyr.toStringAsFixed(4)}',
                    highlighted: !_isMyrToSgd,
                    onTap: () {
                      setState(() => _isMyrToSgd = false);
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _RatePairPill(
                    pair: 'MYR → SGD',
                    rateText:
                        '1 MYR = S\$ ${snapshot.myrToSgd.toStringAsFixed(4)}',
                    highlighted: _isMyrToSgd,
                    onTap: () {
                      setState(() => _isMyrToSgd = true);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('fx_amount_input'),
                    controller: _amountController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'^\d*\.?\d{0,2}'),
                      ),
                    ],
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: 'Amount ($fromLabel)',
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Material(
                  color: AppColors.emeraldSoft,
                  shape: const CircleBorder(),
                  child: IconButton(
                    key: const Key('fx_swap_button'),
                    tooltip: 'Swap MYR and SGD',
                    onPressed: _swapDirection,
                    icon: const Icon(
                      Icons.swap_horiz_rounded,
                      color: AppColors.emerald,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: _quickAmounts
                  .map((preset) {
                    final prefix = _isMyrToSgd ? 'RM' : 'S\$';
                    return ActionChip(
                      label: Text(
                        '$prefix $preset',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.emerald,
                        ),
                      ),
                      backgroundColor: AppColors.emeraldSoft,
                      side: BorderSide.none,
                      onPressed: () {
                        setState(() {
                          _amountController.text = '$preset';
                        });
                      },
                    );
                  })
                  .toList(growable: false),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.sageMist,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.emerald.withValues(alpha: 0.22),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Converted to $toLabel',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.muted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          formattedResult,
                          key: const Key('fx_converted_output'),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppColors.emerald,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      _isMyrToSgd ? 'MYR → SGD' : 'SGD → MYR',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Indicative mid-market rate (${snapshot.sourceLabel}). Actual card or money-changer rates may include spreads.',
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.muted,
                height: 1.3,
              ),
            ),
          ],
        );

        if (!widget.elevatedBorder) {
          return cardContent;
        }
        return Card(
          child: Padding(padding: const EdgeInsets.all(14), child: cardContent),
        );
      },
    );
  }
}

class _RatePairPill extends StatelessWidget {
  const _RatePairPill({
    required this.pair,
    required this.rateText,
    required this.highlighted,
    required this.onTap,
  });

  final String pair;
  final String rateText;
  final bool highlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: highlighted ? AppColors.emeraldSoft : AppColors.sageMist,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: highlighted ? AppColors.emerald : AppColors.border,
          width: highlighted ? 1.4 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                pair,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: highlighted ? AppColors.emerald : AppColors.muted,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                rateText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
