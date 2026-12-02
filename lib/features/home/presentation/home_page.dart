import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/fitcore_ui.dart';
import '../../auth/data/auth_service.dart';
import '../../treinos/logic/fitcore_store.dart';
import 'pages/dashboard_page.dart';
import 'pages/history_page.dart';
import 'pages/profile_page.dart';
import '../../treinos/presentation/workouts_page.dart';

// Layout responsivo: menu aberto na extremidade esquerda do PC, inferior no mobile.
class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.authService});
  final AuthService authService;
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int tab = 0;
  static const titles = ['Início', 'Treinos', 'Histórico', 'Perfil'];
  static const icons = [Icons.home_outlined, Icons.fitness_center_outlined,
    Icons.bar_chart_outlined, Icons.person_outline];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<FitcoreStore>().refresh();
    });
  }

  void select(int index) => setState(() => tab = index);

  @override
  Widget build(BuildContext context) {
    final desktop = MediaQuery.sizeOf(context).width >= 900;
    final pages = [
      DashboardPage(onOpenWorkouts: () => select(1)),
      const WorkoutsPage(), const HistoryPage(), const ProfilePage(),
    ];
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(child: Row(children: [
        if (desktop) _sideMenu(),
        Expanded(child: Stack(children: [
          const Positioned.fill(child: IgnorePointer(child: CustomPaint(
            painter: _HomeLinesPainter()))),
          Align(alignment: Alignment.topCenter,
            child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1180),
              child: IndexedStack(index: tab, children: pages))),
        ])),
      ])),
      bottomNavigationBar: desktop ? null : _bottomMenu(),
    );
  }

  Widget _brand() => Row(mainAxisSize: MainAxisSize.min, children: [
    Container(width: 43, height: 43, alignment: Alignment.center,
      decoration: BoxDecoration(color: AppColors.red, borderRadius: BorderRadius.circular(11)),
      child: const FitHalter(color: Colors.black, width: 34)),
    const SizedBox(width: 10),
    const Text.rich(TextSpan(children: [
      TextSpan(text: 'Fit', style: TextStyle(color: AppColors.white)),
      TextSpan(text: 'Core', style: TextStyle(color: AppColors.red)),
    ]), style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
  ]);

  Widget _navIcon(int index, Color color) => index == 1
    ? FitHalter(color: color, width: 27)
    : Icon(icons[index], size: 25, color: color);

  Widget _sideMenu() => Container(
    width: 260, height: double.infinity,
    padding: const EdgeInsets.fromLTRB(18, 28, 18, 24),
    decoration: const BoxDecoration(color: Color(0xFF141414),
      border: Border(right: BorderSide(color: Color(0xFF303030)))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _brand(), const SizedBox(height: 43),
      const Padding(padding: EdgeInsets.fromLTRB(12, 0, 0, 15),
        child: Text('MENU PRINCIPAL', style: TextStyle(color: AppColors.muted,
          fontSize: 11, letterSpacing: 1.5))),
      for (int i = 0; i < titles.length; i++)
        Padding(padding: const EdgeInsets.only(bottom: 9), child: Material(
          color: tab == i ? const Color(0xFF391717) : Colors.transparent,
          borderRadius: BorderRadius.circular(12), child: InkWell(
            onTap: () => select(i), borderRadius: BorderRadius.circular(12),
            child: Padding(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
              child: Row(children: [
                _navIcon(i, tab == i ? AppColors.red : AppColors.muted),
                const SizedBox(width: 14),
                Expanded(child: Text(titles[i], style: TextStyle(fontSize: 15,
                  fontWeight: tab == i ? FontWeight.bold : FontWeight.w500,
                  color: tab == i ? AppColors.red : AppColors.muted))),
                if (tab == i) Container(width: 4, height: 20, color: AppColors.red),
              ])),
          ))),
      const Spacer(), const Divider(color: Color(0xFF303030)),
      const Center(child: Padding(padding: EdgeInsets.only(top: 13),
        child: Text('Força. Foco. Evolução.',
          style: TextStyle(fontSize: 12, color: AppColors.muted)))),
    ]),
  );

  Widget _bottomMenu() => SafeArea(top: false,
    child: Container(color: const Color(0xFF141414),
      child: Row(children: [
        for (int i = 0; i < titles.length; i++)
          Expanded(child: InkWell(onTap: () => select(i),
            child: Padding(padding: const EdgeInsets.symmetric(vertical: 11),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                _navIcon(i, tab == i ? AppColors.red : AppColors.muted),
                const SizedBox(height: 5),
                Text(titles[i], style: TextStyle(fontSize: 11,
                  color: tab == i ? AppColors.red : AppColors.muted)),
              ])))),
      ])));
}

class _HomeLinesPainter extends CustomPainter {
  const _HomeLinesPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, 330);
    canvas.drawRect(rect, Paint()..shader = const LinearGradient(
      colors: [Color(0x44170000), Colors.transparent]).createShader(rect));
    canvas.save();
    canvas.clipRect(rect);
    for (int i = -10; i < 55; i++) {
      final x = i * 40.0;
      canvas.drawLine(Offset(x, -40), Offset(x + 220, 340), Paint()
        ..color = i % 4 == 0 ? const Color(0x55FF1515) : const Color(0x18880000)
        ..strokeWidth = i % 4 == 0 ? 1.0 : 0.6);
    }
    canvas.restore();
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
