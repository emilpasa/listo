import 'package:flutter/material.dart';

import '../l10n.dart';
import '../models.dart';
import '../store.dart';

class ItemEditor extends StatefulWidget {
  const ItemEditor({super.key, this.item});

  /// Null when adding a new product.
  final Item? item;

  @override
  State<ItemEditor> createState() => _ItemEditorState();
}

class _ItemEditorState extends State<ItemEditor> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.item?.name);
  late final _quantity = TextEditingController(
      text: formatQuantity(widget.item?.quantity ?? 1));
  late final _price = TextEditingController(
      text: widget.item?.price == null
          ? ''
          : (widget.item!.price!.minor / 100).toStringAsFixed(2));
  late Unit _unit = widget.item?.unit ?? Unit.pcs;
  late Category _category = widget.item?.category ?? Category.other;

  @override
  void dispose() {
    _name.dispose();
    _quantity.dispose();
    _price.dispose();
    super.dispose();
  }

  double? _parseQuantity(String text) {
    final q = double.tryParse(text.trim().replaceAll(',', '.'));
    return q != null && q.isFinite && q >= 0.001 && q <= 100000 ? q : null;
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final store = StoreScope.of(context);
    final minor = Money.parseMinor(_price.text);
    // An existing price keeps the currency it was entered in.
    final currency = widget.item?.price?.currency ?? store.currency;
    store.upsertItem(Item(
      id: widget.item?.id ?? store.newId(),
      name: _name.text.trim(),
      quantity: _parseQuantity(_quantity.text)!,
      unit: _unit,
      category: _category,
      purchased: widget.item?.purchased ?? false,
      price: minor == null ? null : Money(minor, currency),
    ));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final currency =
        widget.item?.price?.currency ?? StoreScope.of(context).currency;
    return Scaffold(
      appBar: AppBar(
        title: Text(context.t(widget.item == null ? 'list.add' : 'list.edit')),
        actions: [
          TextButton(
            key: const Key('item-save'),
            onPressed: _save,
            child: Text(context.t('save')),
          ),
        ],
      ),
      body: Form(
        key: _form,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            spacing: 16,
            children: [
              TextFormField(
                key: const Key('item-name'),
                controller: _name,
                autofocus: widget.item == null,
                textCapitalization: TextCapitalization.sentences,
                decoration:
                    InputDecoration(labelText: context.t('field.name')),
                validator: (v) => (v ?? '').trim().isEmpty
                    ? context.t('err.required')
                    : null,
              ),
              TextFormField(
                controller: _quantity,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration:
                    InputDecoration(labelText: context.t('field.quantity')),
                validator: (v) => _parseQuantity(v ?? '') == null
                    ? context.t('err.number')
                    : null,
              ),
              DropdownButtonFormField<Unit>(
                initialValue: _unit,
                decoration:
                    InputDecoration(labelText: context.t('field.unit')),
                items: [
                  for (final u in Unit.values)
                    DropdownMenuItem(
                        value: u, child: Text(context.t('unit.${u.name}'))),
                ],
                onChanged: (v) => _unit = v!,
              ),
              DropdownButtonFormField<Category>(
                initialValue: _category,
                decoration:
                    InputDecoration(labelText: context.t('field.category')),
                items: [
                  for (final c in Category.values)
                    DropdownMenuItem(
                        value: c, child: Text(context.t('cat.${c.name}'))),
                ],
                onChanged: (v) => _category = v!,
              ),
              TextFormField(
                controller: _price,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: context.t('field.price'),
                  suffixText: currency.symbol,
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
    );
  }
}
