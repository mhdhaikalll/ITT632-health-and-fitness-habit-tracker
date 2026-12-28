import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:health_fitness_tracker/app/session.dart';
import 'package:health_fitness_tracker/core/date_key_service.dart';
import 'package:health_fitness_tracker/core/strings.dart';
import 'package:health_fitness_tracker/core/validators.dart';
import 'package:health_fitness_tracker/data/food/food_search_service.dart';
import 'package:health_fitness_tracker/domain/food_item.dart';
import 'package:health_fitness_tracker/domain/log_entry.dart';
import 'package:health_fitness_tracker/features/log/application/food_search_controller.dart';
import 'package:health_fitness_tracker/features/log/presentation/forms/simple_forms.dart';

/// Meal logging (APP-06, PRD-01 §3.6): Open Food Facts search (P2) on
/// submit only, or manual entry. Local Malaysian dishes are shown first.
class MealForm extends ConsumerStatefulWidget {
  const MealForm({super.key, required this.date, this.editing});

  final String date;
  final LogEntry? editing;

  @override
  ConsumerState<MealForm> createState() => _MealFormState();
}

class _MealFormState extends ConsumerState<MealForm>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(
    length: 2,
    vsync: this,
    initialIndex: widget.editing == null ? 0 : 1,
  );
  late MealType _mealType =
      widget.editing?.mealType ??
      MealType.forHour(
        DateKeyService.localHour(DateTime.now(), ref.read(timezoneProvider)),
      );

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _saveMeal({
    required String name,
    required MealNutrition n,
    required String source,
    double? servingG,
  }) {
    saveLog(
      context,
      ref,
      type: LogType.meal,
      date: widget.date,
      editing: widget.editing,
      value: {
        'name': name.length > 120 ? name.substring(0, 120) : name,
        'mealType': _mealType.name,
        'kcal': n.kcal,
        'proteinG': n.proteinG,
        'carbsG': n.carbsG,
        'fatG': n.fatG,
        'servingG': ?servingG,
        'source': source,
      },
    );
  }

  Future<void> _openServing(FoodItem item) async {
    final grams = await showModalBottomSheet<double>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => ServingEditor(item: item),
    );
    if (grams == null || !mounted) return;
    _saveMeal(
      name: item.brand == null ? item.name : '${item.name} (${item.brand})',
      n: scaleFood(item, grams),
      // Local dishes are typed-in reference values, not Open Food Facts data.
      source: item.local ? 'manual' : 'off',
      servingG: grams,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: DropdownButtonFormField<MealType>(
            key: const Key('meal-type'),
            initialValue: _mealType,
            decoration: const InputDecoration(labelText: Strings.mealTypeLabel),
            items: [
              for (final m in MealType.values)
                DropdownMenuItem(
                  value: m,
                  child: Text(Strings.mealType(m.name)),
                ),
            ],
            onChanged: (v) => setState(() => _mealType = v ?? _mealType),
          ),
        ),
        TabBar(
          controller: _tabs,
          tabs: const [
            Tab(text: Strings.searchTab),
            Tab(text: Strings.manualTab),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabs,
            children: [
              _SearchTab(
                onPick: _openServing,
                onManual: () => _tabs.animateTo(1),
              ),
              _ManualTab(
                editing: widget.editing,
                onSave: (name, n, servingG) => _saveMeal(
                  name: name,
                  n: n,
                  source:
                      (widget.editing?.value['source'] as String?) ?? 'manual',
                  servingG: servingG,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SearchTab extends ConsumerStatefulWidget {
  const _SearchTab({required this.onPick, required this.onManual});

  final void Function(FoodItem item) onPick;
  final VoidCallback onManual;

  @override
  ConsumerState<_SearchTab> createState() => _SearchTabState();
}

class _SearchTabState extends ConsumerState<_SearchTab>
    with AutomaticKeepAliveClientMixin {
  final _query = TextEditingController();

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  // Search runs on submit only, never per keystroke (OFF-04, AGENT.md §6.6).
  void _submit() {
    FocusScope.of(context).unfocus();
    ref.read(foodSearchControllerProvider.notifier).submit(_query.text);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final state = ref.watch(foodSearchControllerProvider);
    final theme = Theme.of(context);
    final all = [...state.localMatches, ...state.items];
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  key: const Key('food-query'),
                  controller: _query,
                  textInputAction: TextInputAction.search,
                  decoration: const InputDecoration(
                    labelText: Strings.foodSearchHint,
                    prefixIcon: Icon(Icons.search),
                  ),
                  onSubmitted: (_) => _submit(),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                key: const Key('food-search'),
                onPressed: state.busy ? null : _submit,
                child: Text(
                  state.phase == FoodSearchPhase.cooldown
                      ? Strings.cooldown(state.cooldownSeconds)
                      : Strings.searchAction,
                ),
              ),
            ],
          ),
        ),
        if (state.phase == FoodSearchPhase.loading ||
            state.phase == FoodSearchPhase.cooldown)
          const LinearProgressIndicator(key: Key('food-loading')),
        if (state.phase == FoodSearchPhase.error)
          Padding(
            key: const Key('food-error'),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                Text(state.error ?? Strings.foodSearchUnavailable),
                TextButton(
                  onPressed: widget.onManual,
                  child: const Text(Strings.enterManually),
                ),
              ],
            ),
          ),
        if (state.source == FoodResultSource.cache)
          Text(Strings.fromCache, style: theme.textTheme.bodySmall),
        if (state.source == FoodResultSource.staleCache)
          Text(Strings.fromStaleCache, style: theme.textTheme.bodySmall),
        Expanded(
          child: state.phase == FoodSearchPhase.idle
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      Strings.foodSearchIdle,
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : (state.phase == FoodSearchPhase.results && all.isEmpty)
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(Strings.noFoodResults),
                      TextButton(
                        onPressed: widget.onManual,
                        child: const Text(Strings.enterManually),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  key: const Key('food-results'),
                  itemCount: all.length,
                  itemBuilder: (_, i) {
                    final item = all[i];
                    return ListTile(
                      leading: item.local
                          ? const Icon(Icons.rice_bowl_outlined)
                          : null,
                      title: Text(item.name),
                      subtitle: Text(
                        [
                          if (item.brand != null) item.brand!,
                          Strings.kcalPer100g(item.kcalPer100g),
                          if (item.local) Strings.approximate,
                          if (item.incomplete) Strings.incomplete,
                        ].join(' · '),
                      ),
                      onTap: () => widget.onPick(item),
                    );
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text(
            Strings.offAttribution,
            style: theme.textTheme.labelSmall,
          ),
        ),
      ],
    );
  }
}

/// Grams editor that scales calories and macros live (PRD-01 §3.6).
class ServingEditor extends StatefulWidget {
  const ServingEditor({super.key, required this.item});

  final FoodItem item;

  @override
  State<ServingEditor> createState() => _ServingEditorState();
}

class _ServingEditorState extends State<ServingEditor> {
  late final _grams = TextEditingController(
    text: (widget.item.servingG ?? 100).round().toString(),
  );
  final _form = GlobalKey<FormState>();

  @override
  void dispose() {
    _grams.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final grams = Validators.parseDouble(_grams.text) ?? 0;
    final n = scaleFood(widget.item, grams);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.item.name,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (widget.item.incomplete) const Text(Strings.incompleteNote),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('serving-grams'),
              controller: _grams,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: Strings.servingLabel,
                suffixText: 'g',
              ),
              validator: Validators.servingG,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            Text(
              Strings.servingSummary(n.kcal, n.proteinG, n.carbsG, n.fatG),
              key: const Key('serving-summary'),
            ),
            const SizedBox(height: 16),
            FilledButton(
              key: const Key('serving-save'),
              onPressed: () {
                if (_form.currentState?.validate() ?? false) {
                  Navigator.pop(context, grams);
                }
              },
              child: const Text(Strings.save),
            ),
          ],
        ),
      ),
    );
  }
}

class _ManualTab extends StatefulWidget {
  const _ManualTab({required this.onSave, this.editing});

  final LogEntry? editing;
  final void Function(String name, MealNutrition n, double? servingG) onSave;

  @override
  State<_ManualTab> createState() => _ManualTabState();
}

class _ManualTabState extends State<_ManualTab>
    with AutomaticKeepAliveClientMixin {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.editing?.mealName);
  late final _kcal = TextEditingController(text: _fmt(widget.editing?.kcal));
  late final _p = TextEditingController(text: _fmt(widget.editing?.proteinG));
  late final _c = TextEditingController(text: _fmt(widget.editing?.carbsG));
  late final _f = TextEditingController(text: _fmt(widget.editing?.fatG));

  static String _fmt(double? v) =>
      v == null ? '' : (v == v.roundToDouble() ? '${v.toInt()}' : '$v');

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    for (final c in [_name, _kcal, _p, _c, _f]) {
      c.dispose();
    }
    super.dispose();
  }

  double _num(TextEditingController c) => Validators.parseDouble(c.text) ?? 0;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            key: const Key('meal-name'),
            controller: _name,
            decoration: const InputDecoration(labelText: Strings.mealNameLabel),
            validator: Validators.mealName,
          ),
          const SizedBox(height: 12),
          TextFormField(
            key: const Key('meal-kcal'),
            controller: _kcal,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: Strings.calories,
              suffixText: 'kcal',
            ),
            validator: Validators.kcal,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final (c, label) in [
                (_p, Strings.protein),
                (_c, Strings.carbs),
                (_f, Strings.fat),
              ]) ...[
                Expanded(
                  child: TextFormField(
                    controller: c,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: label,
                      suffixText: 'g',
                    ),
                    validator: Validators.optionalGrams,
                  ),
                ),
                if (c != _f) const SizedBox(width: 8),
              ],
            ],
          ),
          const SizedBox(height: 16),
          FilledButton(
            key: const Key('meal-save'),
            onPressed: () {
              if (!(_form.currentState?.validate() ?? false)) return;
              widget.onSave(
                _name.text.trim(),
                MealNutrition(
                  kcal: _num(_kcal).round(),
                  proteinG: _num(_p),
                  carbsG: _num(_c),
                  fatG: _num(_f),
                ),
                widget.editing?.value['servingG'] is num
                    ? (widget.editing!.value['servingG'] as num).toDouble()
                    : null,
              );
            },
            child: const Text(Strings.save),
          ),
        ],
      ),
    );
  }
}
