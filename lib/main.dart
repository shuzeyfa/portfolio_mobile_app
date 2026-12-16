import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/theme/portfolio_theme.dart';
import 'package:portfolio/features/home/portfolio_home_page.dart';

void main() {
  runApp(const PortfolioApp());
}

class PortfolioApp extends StatelessWidget {
  const PortfolioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Huzeyfa Suleyman',
      theme: PortfolioTheme.light(),
      darkTheme: PortfolioTheme.dark(),
      themeMode: ThemeMode.dark,
      home: const PortfolioHomePage(),
    );
  }
}
