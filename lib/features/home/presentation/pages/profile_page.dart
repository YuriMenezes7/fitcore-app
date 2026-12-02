import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/fitcore_ui.dart';
import '../../../auth/data/api_auth_service.dart';
import '../../../auth/data/auth_service.dart';
import '../../../treinos/logic/fitcore_store.dart';

// Perfil e alterações salvos via /api/users/me. Logout revoga sessão no Flask.
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool loading = false;

  Future<void> logout() async {
    if (loading) return;
    final auth = context.read<ApiAuthService>();
    final store = context.read<FitcoreStore>();
    setState(() => loading = true);
    await auth.logout();
    store.clear();
    if (mounted) Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
  }

  Future<void> editProfile() async {
    final auth = context.read<ApiAuthService>();
    final name = TextEditingController(text: auth.currentUserName ?? '');
    final email = TextEditingController(text: auth.currentUserEmail ?? '');
    final key = GlobalKey<FormState>();
    try {
      final result = await showDialog<Map<String, String>>(
        context: context, builder: (dialogContext) => AlertDialog(
          title: const Text('Editar perfil'),
          content: Form(key: key, child: SingleChildScrollView(child: Column(
            mainAxisSize: MainAxisSize.min, children: [
              TextFormField(controller: name, decoration: const InputDecoration(labelText: 'Nome completo'),
                validator: (v) => (v?.trim().length ?? 0) < 3 ? 'Informe o nome completo.' : null),
              TextFormField(controller: email, keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'E-mail'),
                validator: (v) => RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v ?? '')
                  ? null : 'E-mail inválido.'),
            ]))),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancelar')),
            TextButton(onPressed: () {
              if (key.currentState!.validate()) Navigator.pop(dialogContext,
                {'name': name.text.trim(), 'email': email.text.trim()});
            }, child: const Text('Salvar')),
          ],
        ),
      );
      if (result == null || !mounted) return;
      setState(() => loading = true);
      await auth.updateProfile(result['name']!, result['email']!);
      if (mounted) {
        fitMessage(context, 'Perfil atualizado no MySQL.');
        setState(() {});
      }
    } on AuthException catch (e) {
      if (mounted) fitMessage(context, e.message);
    } catch (e) {
      if (mounted) fitMessage(context, e.toString());
    } finally {
      name.dispose(); email.dispose();
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> deleteAccount() async {
    if (loading) return;
    final password = TextEditingController();
    try {
      final supplied = await showDialog<String>(context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Excluir minha conta'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('Todos os seus treinos e histórico serão apagados. Esta ação é irreversível.'),
            TextField(controller: password, obscureText: true,
              decoration: const InputDecoration(labelText: 'Confirme sua senha')),
          ]), actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancelar')),
            TextButton(onPressed: () => Navigator.pop(dialogContext, password.text),
              child: const Text('Excluir', style: TextStyle(color: AppColors.red))),
          ],
        ));
      if (supplied == null || !mounted) return;
      final auth = context.read<ApiAuthService>();
      final store = context.read<FitcoreStore>();
      setState(() => loading = true);
      await auth.deleteAccount(supplied);
      store.clear();
      if (mounted) Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
    } on AuthException catch (e) {
      if (mounted) fitMessage(context, e.message);
    } catch (e) {
      if (mounted) fitMessage(context, e.toString());
    } finally {
      password.dispose();
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.read<ApiAuthService>();
    final store = context.watch<FitcoreStore>();
    return ListView(padding: const EdgeInsets.all(22), children: [
      const FitHeading('Meu Perfil', subtitle: 'Informações da conta autenticada.'),
      const SizedBox(height: 26),
      const Center(child: CircleAvatar(radius: 46, backgroundColor: AppColors.red,
        child: Icon(Icons.person, color: Colors.white, size: 55))),
      const SizedBox(height: 15),
      Center(child: Text(auth.currentUserName ?? 'Atleta',
        style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold))),
      const SizedBox(height: 5),
      Center(child: Text(auth.currentUserEmail ?? '',
        style: const TextStyle(color: AppColors.muted))),
      const SizedBox(height: 27),
      FitSection(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Text('Minhas estatísticas', style: TextStyle(
          fontWeight: FontWeight.bold, fontSize: 18)),
        const SizedBox(height: 13),
        Text('Treinos planejados: ${store.summary.planned}'),
        Text('Treinos concluídos: ${store.summary.completed}'),
        Text('Nesta semana: ${store.summary.week}'),
      ])), const SizedBox(height: 23),
      FitButton('Editar nome e e-mail', icon: Icons.edit,
        onPressed: loading ? null : editProfile),
      const SizedBox(height: 12),
      OutlinedButton.icon(onPressed: loading ? null : logout,
        icon: const Icon(Icons.logout), label: const Text('Sair da conta')),
      const SizedBox(height: 12),
      TextButton.icon(onPressed: loading ? null : deleteAccount,
        icon: const Icon(Icons.delete_forever, color: AppColors.red),
        label: const Text('Excluir minha conta', style: TextStyle(color: AppColors.red))),
      if (loading) const Center(child: CircularProgressIndicator(color: AppColors.red)),
    ]);
  }
}
