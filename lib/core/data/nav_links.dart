import 'package:material_ui/material_ui.dart';

/// One primary nav destination — mirrors `NAV_LINKS` in `navigation.tsx`.
class NavLink {
  const NavLink({
    required this.id,
    required this.name,
    required this.icon,
  });

  final String id;
  final String name;
  final IconData icon;
}

/// Social destination — mirrors `SOCIALS` in `navigation.tsx`.
class SocialLink {
  const SocialLink({
    required this.url,
    required this.label,
    required this.icon,
  });

  final String url;
  final String label;
  final IconData icon;
}

/// Section order and labels. Icons are Material stand-ins for the lucide set
/// used on the website (UserCircle, Award, FolderGit2, Code2, Briefcase, Mail).
abstract final class NavLinks {
  static const List<NavLink> primary = [
    NavLink(id: 'hero', name: 'Home', icon: Icons.person_outline),
    NavLink(id: 'skills', name: 'Skills', icon: Icons.emoji_events_outlined),
    NavLink(id: 'projects', name: 'Projects', icon: Icons.folder_outlined),
    NavLink(id: 'cp', name: 'CP', icon: Icons.code),
    NavLink(id: 'experience', name: 'Experience', icon: Icons.work_outline),
    NavLink(id: 'contact', name: 'Contact', icon: Icons.mail_outline),
  ];

  static const List<SocialLink> socials = [
    SocialLink(
      url: 'https://github.com/shuzeyfa/',
      label: 'GitHub',
      icon: Icons.code_outlined,
    ),
    SocialLink(
      url: 'https://www.linkedin.com/in/huzeyfa-suleyman',
      label: 'LinkedIn',
      icon: Icons.business_outlined,
    ),
  ];

  static NavLink byId(String id) =>
      primary.firstWhere((l) => l.id == id, orElse: () => primary.first);
}
