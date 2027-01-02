import 'package:flutter/material.dart';

import '../l10n.dart';
import '../models.dart';

class NameDialog extends StatefulWidget {
  const NameDialog({super.key, required this.label});

  final String label;

  @override
  State<NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<NameDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.isNotEmpty) Navigator.pop(context, name);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        content: TextField(
          controller: _controller,
          autofocus: true,
          decoration: InputDecoration(labelText: widget.label),
          onSubmitted: (_) => _submit(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.t('cancel')),
          ),
          FilledButton(onPressed: _submit, child: Text(context.t('save'))),
        ],
      );
}

class FinishResult {
  const FinishResult(this.store, this.minor);

  final String store;
  final int? minor;
}

const supermarkets = [
  'Bravo',
  'Araz',
  'OBA',
  'Bazarstore',
  'Tamstore',
  'Neptun',
];

class FinishDialog extends StatefulWidget {
  const FinishDialog({super.key, required this.currency, this.suggestedMinor});

  final Currency currency;
  final int? suggestedMinor;

  @override
  State<FinishDialog> createState() => _FinishDialogState();
}

class _FinishDialogState extends State<FinishDialog> {
  final _form = GlobalKey<FormState>();
  late final _paid = TextEditingController(
      text: widget.suggestedMinor == null
          ? ''
          : (widget.suggestedMinor! / 100).toStringAsFixed(2));
  String _store = '';

  @override
  void dispose() {
    _paid.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(context, FinishResult(_store, Money.parseMinor(_paid.text)));
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(context.t('list.finish')),
        content: Form(
          key: _form,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 16,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _store,
                  decoration:
                      InputDecoration(labelText: context.t('field.store')),
                  items: [
                    DropdownMenuItem(
                        value: '', child: Text(context.t('cat.other'))),
                    for (final s in supermarkets)
                      DropdownMenuItem(value: s, child: Text(s)),
                  ],
                  onChanged: (v) => _store = v!,
                ),
                TextFormField(
                  controller: _paid,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: context.t('field.paid'),
                    suffixText: widget.currency.symbol,
                  ),
                  validator: (v) => (v ?? '').trim().isEmpty ||
                          Money.parseMinor(v!) != null
                      ? null
                      : context.t('err.price'),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.t('cancel')),
          ),
          FilledButton(onPressed: _submit, child: Text(context.t('save'))),
        ],
      );
}
