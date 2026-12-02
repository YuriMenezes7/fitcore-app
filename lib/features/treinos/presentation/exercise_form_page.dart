import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../shared/widgets/fitcore_ui.dart';
import '../logic/fitcore_store.dart';
import '../models/fitcore_models.dart';

class ExerciseFormPage extends StatefulWidget {
  const ExerciseFormPage({super.key, this.exercise});
  final ExerciseModel? exercise;
  @override
  State<ExerciseFormPage> createState() => _ExerciseFormPageState();
}

class _ExerciseFormPageState extends State<ExerciseFormPage> {
  static const groups = ['Peito', 'Costas', 'Pernas', 'Ombros',
    'Bíceps', 'Tríceps', 'Abdômen'];
  final form = GlobalKey<FormState>();
  late final name = TextEditingController(text: widget.exercise?.name ?? '');
  late final description = TextEditingController(text: widget.exercise?.description ?? '');
  late String group = widget.exercise?.group ?? 'Peito';
  bool saving = false;

  @override
  void dispose() {
    name.dispose(); description.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (!form.currentState!.validate() || saving) return;
    final store = context.read<FitcoreStore>();
    setState(() => saving = true);
    try {
      await store.saveExercise(id: widget.exercise?.id, name: name.text.trim(),
        group: group, description: description.text.trim());
      if (!mounted) return;
      fitMessage(context, 'Exercício salvo no MySQL.');
      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) fitMessage(context, e.toString());
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.exercise == null ? 'Cadastrar exercício' : 'Editar exercício')),
    body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 650),
      child: ListView(padding: const EdgeInsets.all(22), children: [
        FitSection(child: Form(key: form, child: Column(children: [
          TextFormField(controller: name, maxLength: 120,
            decoration: const InputDecoration(labelText: 'Nome do exercício'),
            validator: (v) => (v?.trim().length ?? 0) < 2 ? 'Informe o nome.' : null),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(value: group,
            decoration: const InputDecoration(labelText: 'Grupo muscular'),
            items: groups.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
            onChanged: (v) { if (v != null) setState(() => group = v); }),
          const SizedBox(height: 12),
          TextFormField(controller: description, maxLines: 4, maxLength: 2000,
            decoration: const InputDecoration(labelText: 'Descrição (opcional)')),
          const SizedBox(height: 16),
          FitButton(saving ? 'Salvando...' : 'Salvar exercício',
            onPressed: saving ? null : save),
        ]))),
      ]))),
  );
}
