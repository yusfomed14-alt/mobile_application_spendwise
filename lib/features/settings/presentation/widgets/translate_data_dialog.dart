import 'package:material_ui/material_ui.dart';

import '../../../../core/database/spendwise_database.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../data/services/text_translation_service.dart';

/// Choice made when switching app language with existing translatable records.
enum TranslateSwitchOutcome { cancelled, interfaceOnly, translated }

/// Dialog that prompts or runs API translation for all stored expense titles,
/// notes, and custom category names across English, Kurdish Sorani, and Arabic.
class TranslateDataDialog extends StatefulWidget {
  const TranslateDataDialog({
    super.key,
    required this.database,
    required this.targetLanguageCode,
    required this.sourceLanguageHint,
    required this.apiKey,
    this.askBeforeTranslating = true,
    this.translationService,
  });

  final SpendWiseDatabase database;
  final String targetLanguageCode;
  final String sourceLanguageHint;
  final String apiKey;
  final bool askBeforeTranslating;
  final TextTranslationService? translationService;

  @override
  State<TranslateDataDialog> createState() => _TranslateDataDialogState();
}

class _TranslateDataDialogState extends State<TranslateDataDialog> {
  bool _isTranslating = false;
  int _done = 0;
  int _total = 0;
  late final TextTranslationService _service;

  @override
  void initState() {
    super.initState();
    _service = widget.translationService ?? TextTranslationService();
    if (!widget.askBeforeTranslating) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _runTranslation());
    }
  }

  Future<void> _runTranslation() async {
    if (!mounted) return;
    setState(() {
      _isTranslating = true;
      _done = 0;
      _total = 0;
    });

    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final texts = await widget.database.fetchTranslatableTexts();
    if (!mounted) return;

    if (texts.isEmpty) {
      await widget.database.applyTextTranslations(
        translations: const {},
        targetLanguageCode: widget.targetLanguageCode,
      );
      if (!mounted) return;
      Navigator.pop(context, TranslateSwitchOutcome.translated);
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.nothingToTranslateMsg)),
      );
      return;
    }

    final result = await _service.translateBatch(
      texts,
      targetLang: widget.targetLanguageCode,
      sourceLanguageHint: widget.sourceLanguageHint,
      apiKey: widget.apiKey,
      onProgress: (done, total) {
        if (!mounted) return;
        setState(() {
          _done = done;
          _total = total;
        });
      },
    );

    final updatedRows = await widget.database.applyTextTranslations(
      translations: result.translations,
      targetLanguageCode: widget.targetLanguageCode,
    );

    if (!mounted) return;
    Navigator.pop(context, TranslateSwitchOutcome.translated);

    final targetName = l10n.languageDisplayName(widget.targetLanguageCode);
    final String feedback;
    if (updatedRows == 0 && result.failedCount > 0) {
      feedback = l10n.translationPartialError;
    } else if (updatedRows == 0) {
      feedback = l10n.nothingToTranslateMsg;
    } else {
      final srcLabel = l10n.translationSourceLabel(
        result.source == TranslationApiSource.gemini ? 'gemini' : 'mymemory',
      );
      feedback =
          '${l10n.translatedSummaryMsg(updatedRows, targetName)} • $srcLabel';
    }
    messenger.showSnackBar(SnackBar(content: Text(feedback)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final targetName = l10n.languageDisplayName(widget.targetLanguageCode);
    final progressValue = _total > 0 ? (_done / _total).clamp(0.0, 1.0) : null;

    return AlertDialog(
      title: Text(
        _isTranslating
            ? l10n.translateDataTitle
            : l10n.translateLanguageDialogTitle,
      ),
      content: SingleChildScrollView(
        child: _isTranslating
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.translatingProgress(_done, _total)),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(value: progressValue),
                ],
              )
            : Text(l10n.translateLanguageDialogBody(targetName)),
      ),
      actionsOverflowButtonSpacing: 8,
      actions: _isTranslating
          ? const []
          : [
              TextButton(
                onPressed: () =>
                    Navigator.pop(context, TranslateSwitchOutcome.cancelled),
                child: Text(l10n.cancel),
              ),
              OutlinedButton(
                onPressed: () => Navigator.pop(
                  context,
                  TranslateSwitchOutcome.interfaceOnly,
                ),
                child: Text(l10n.interfaceOnlyAction),
              ),
              FilledButton.icon(
                onPressed: _runTranslation,
                icon: const Icon(Icons.translate_rounded, size: 18),
                label: Text(l10n.translateAllAction),
              ),
            ],
    );
  }
}
