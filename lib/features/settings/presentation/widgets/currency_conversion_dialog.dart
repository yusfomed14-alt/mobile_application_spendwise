import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/utils/amount_input_formatter.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../data/services/currency_conversion_service.dart';

/// Choice made by the user when switching currency with existing DB records.
class CurrencySwitchDecision {
  const CurrencySwitchDecision.symbolOnly() : convert = false, rate = null;

  const CurrencySwitchDecision.convert(this.rate) : convert = true;

  final bool convert;
  final double? rate;
}

/// Dialog that queries Gemini (or offline fallback) for an exchange rate and
/// lets the user convert existing amounts or switch only the symbol.
class CurrencyConversionDialog extends StatefulWidget {
  const CurrencyConversionDialog({
    super.key,
    required this.fromSymbol,
    required this.toSymbol,
    required this.apiKey,
    this.conversionService,
  });

  final String fromSymbol;
  final String toSymbol;
  final String apiKey;
  final CurrencyConversionService? conversionService;

  @override
  State<CurrencyConversionDialog> createState() =>
      _CurrencyConversionDialogState();
}

class _CurrencyConversionDialogState extends State<CurrencyConversionDialog> {
  final _rateController = TextEditingController();
  bool _isLoading = true;
  ExchangeRateResult? _result;

  late final CurrencyConversionService _service;

  @override
  void initState() {
    super.initState();
    _service = widget.conversionService ?? CurrencyConversionService();
    _loadRate();
  }

  @override
  void dispose() {
    _rateController.dispose();
    super.dispose();
  }

  Future<void> _loadRate() async {
    setState(() => _isLoading = true);
    final res = await _service.fetchExchangeRate(
      fromSymbol: widget.fromSymbol,
      toSymbol: widget.toSymbol,
      apiKey: widget.apiKey,
    );
    if (!mounted) return;
    setState(() {
      _result = res;
      _rateController.text = CurrencyConversionService.formatRate(res.rate);
      _isLoading = false;
    });
  }

  String _sourceLabel(AppLocalizations l10n) {
    final res = _result;
    if (res == null) return l10n.rateSourceFallback;
    return switch (res.source) {
      ExchangeRateSource.liveMarket => l10n.rateSourceLiveMarket(res.rateDate),
      ExchangeRateSource.geminiSearch => l10n.rateSourceGemini,
      ExchangeRateSource.offlineFallback => l10n.rateSourceFallback,
    };
  }

  double? get _parsedRate {
    final val = double.tryParse(
      _rateController.text.trim().replaceAll(',', '.'),
    );
    if (val == null || val <= 0 || !val.isFinite) return null;
    return val;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fromCode = CurrencyConversionService.codeForSymbol(widget.fromSymbol);
    final toCode = CurrencyConversionService.codeForSymbol(widget.toSymbol);
    final activeRate = _parsedRate;
    final sampleAmount = fromCode == 'IQD' ? 100000.0 : 100.0;
    final isLive = _result?.isLive == true;

    return AlertDialog(
      title: Text(l10n.convertCurrencyTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.convertCurrencyBody(fromCode, toCode),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 14),
            if (_isLoading)
              Row(
                children: [
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(l10n.fetchingRateLabel)),
                ],
              )
            else ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _sourceLabel(l10n),
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: isLive
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.refreshRateTooltip,
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.refresh, size: 18),
                    onPressed: _loadRate,
                  ),
                ],
              ),
              if (_result?.warningMessage != null) ...[
                const SizedBox(height: 4),
                Text(
                  _result!.warningMessage!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 10),
              TextFormField(
                controller: _rateController,
                textDirection: TextDirection.ltr,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: const [
                  AmountInputFormatter(allowDecimal: true, maxDecimalPlaces: 8),
                ],
                decoration: InputDecoration(
                  labelText: l10n.exchangeRateLabel,
                  prefixText: '1 $fromCode = ',
                  suffixText: toCode,
                ),
                onChanged: (_) => setState(() {}),
              ),
              if (activeRate != null) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest
                        .withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${MoneyFormatter.format(sampleAmount, currencySymbol: widget.fromSymbol)} → ${MoneyFormatter.format(CurrencyConversionService.convertAmount(sampleAmount, activeRate, decimalDigits: MoneyFormatter.defaultDecimalDigits(widget.toSymbol), enforcePositive: true), currencySymbol: widget.toSymbol)}',
                    textDirection: TextDirection.ltr,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: () =>
              Navigator.pop(context, const CurrencySwitchDecision.symbolOnly()),
          child: Text(l10n.symbolOnlyAction),
        ),
        FilledButton(
          onPressed: _isLoading || activeRate == null
              ? null
              : () => Navigator.pop(
                  context,
                  CurrencySwitchDecision.convert(activeRate),
                ),
          child: Text(l10n.convertAndSwitchAction),
        ),
      ],
    );
  }
}
