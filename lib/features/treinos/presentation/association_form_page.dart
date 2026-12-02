import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../shared/widgets/fitcore_ui.dart';
import '../logic/fitcore_store.dart';
import '../models/fitcore_models.dart';

// Vincula um exercício de catálogo a uma ficha, com séries e repetições.
class AssociationFormPage extends StatefulWidget {
  const AssociationFormPage({super.key, required this.workoutId,
    required this.current, this.item});
  final int workoutId;
  final List<WorkoutExerciseModel> current;
  final WorkoutExerciseModel? item;
  @override
  State<AssociationFormPage> createState() => _AssociationFormPageState();
}

class _AssociationFormPageState extends State<AssociationFormPage> {
  final form = GlobalKey<FormState>();
  late int? exerciseId = widget.item?.exerciseId;
  late final order = TextEditingController(text: widget.item?.order.toString() ??
    '${widget.current.fold<int>(0, (max, e) => e.order > max ? e.order : max) + 1}');
  late final sets = TextEditingController(text: widget.item?.sets.toString() ?? '3');
  late final reps = TextEditingController(text: widget.item?.reps ?? '12');
  late final rest = TextEditingController(text: widget.item?.restSeconds.toString() ?? '60');
  late final weight = TextEditingController(text: widget.item?.weight?.toString() ?? '');
  bool saving = false;
  @override
  void dispose() {
    order.dispose(); sets.dispose(); reps.dispose(); rest.dispose(); weight.dispose();
    super.dispose();
  }

  String? checkNumber(String? raw, String label, int min, int max) {
    final n = int.tryParse((raw ?? '').trim());
    if (n == null || n < min || n > max) return '$label: informe de $min a $max.';
    return null;
  }

  Future<void> save() async {
    if (!form.currentState!.validate() || exerciseId == null || saving) return;
    final store = context.read<FitcoreStore>();
    final rawWeight = weight.text.trim().replaceAll(',', '.');
    final kg = rawWeight.isEmpty ? null : double.tryParse(rawWeight);
    if (rawWeight.isNotEmpty && (kg == null || kg < 0 || kg > 9999.99)) {
      fitMessage(context, 'Carga deve estar entre 0 e 9999,99 kg.');
      return;
    }
    setState(() => saving = true);
    try {
      await store.saveAssociation(workoutId: widget.workoutId,
        associationId: widget.item?.associationId, exerciseId: exerciseId!,
        order: int.parse(order.text), sets: int.parse(sets.text),
        reps: reps.text.trim(), rest: int.parse(rest.text), weight: kg);
      if (!mounted) return;
      fitMessage(context, 'Ficha atualizada no MySQL.');
      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) fitMessage(context, e.toString());
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final exercises = context.watch<FitcoreStore>().exercises.where((e) =>
      !widget.current.any((existing) => existing.exerciseId == e.id &&
        existing.associationId != widget.item?.associationId)).toList();
    // Na edição, garante que a seleção pertença às opções recebidas.
    if (!exercises.any((e) => e.id == exerciseId)) exerciseId = null;
    return Scaffold(appBar: AppBar(title: Text(widget.item == null ?
      'Adicionar exercício à ficha' : 'Editar exercício da ficha')),
      body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 650),
        child: ListView(padding: const EdgeInsets.all(20), children: [
          if (exercises.isEmpty) const FitSection(child: Text(
            'Todos os exercícios disponíveis já estão nesta ficha. Cadastre novos exercícios no catálogo.')),
          FitSection(child: Form(key: form, child: Column(children: [
            DropdownButtonFormField<int>(value: exerciseId,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Exercício'),
              items: exercises.map((e) => DropdownMenuItem(
                value: e.id, child: Text('${e.name} (${e.group})',
                  overflow: TextOverflow.ellipsis))).toList(),
              onChanged: (v) => setState(() => exerciseId = v),
              validator: (v) => v == null ? 'Selecione o exercício.' : null),
            TextFormField(controller: order,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Ordem do exercício'),
              validator: (v) => checkNumber(v, 'Ordem', 1, 65535)),
            TextFormField(controller: sets,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Quantidade de séries'),
              validator: (v) => checkNumber(v, 'Séries', 1, 255)),
            TextFormField(controller: reps, maxLength: 30,
              decoration: const InputDecoration(labelText: 'Repetições (ex.: 12 ou 8-12)'),
              validator: (v) => (v?.trim().isEmpty ?? true) ? 'Informe as repetições.' : null),
            TextFormField(controller: rest,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Descanso em segundos'),
              validator: (v) => checkNumber(v, 'Descanso', 0, 65535)),
            TextFormField(controller: weight,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Carga em kg (opcional)')),
            const SizedBox(height: 22),
            FitButton(saving ? 'Salvando...' : 'Salvar exercício na ficha',
              onPressed: saving || exercises.isEmpty ? null : save),
          ]))),
        ]))),
    );
  }
}
