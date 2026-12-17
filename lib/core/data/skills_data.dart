import 'package:material_ui/material_ui.dart';

/// Brand accent per skill — from `skillMeta` in `components/sections/skills.tsx`.
/// Near-black brands omit a color so they stay visible in dark mode.
abstract final class SkillBrandColors {
  static const Color react = Color(0xFF61DAFB);
  static const Color typescript = Color(0xFF3178C6);
  static const Color tailwind = Color(0xFF06B6D4);
  static const Color redux = Color(0xFF764ABC);
  static const Color go = Color(0xFF00ADD8);
  static const Color gin = Color(0xFF00ACD7);
  static const Color node = Color(0xFF5FA04E);
  static const Color python = Color(0xFF3776AB);
  static const Color postgresql = Color(0xFF4169E1);
  static const Color mongodb = Color(0xFF47A248);
  static const Color mongoose = Color(0xFF880000);
  static const Color redis = Color(0xFFFF4438);
  static const Color docker = Color(0xFF2496ED);
  static const Color githubActions = Color(0xFF2088FF);
  static const Color git = Color(0xFFF05032);
  static const Color lighthouse = Color(0xFFF97316);
}

class SkillItem {
  const SkillItem(this.name, {this.icon, this.brandColor});

  final String name;

  /// Material stand-in for the Simple Icons brand glyph; entries without a
  /// brand logo are text-only chips, matching the site.
  final IconData? icon;
  final Color? brandColor;
}

class SkillCategory {
  const SkillCategory({
    required this.icon,
    required this.title,
    required this.description,
    required this.skills,
  });

  final IconData icon;
  final String title;
  final String description;
  final List<SkillItem> skills;
}

/// Categories, icons, copy, and skill order from `skills.tsx`.
abstract final class SkillsData {
  static const List<SkillCategory> categories = [
    SkillCategory(
      icon: Icons.code,
      title: 'Frontend',
      description: 'Interactive, accessible interfaces',
      skills: [
        SkillItem('Next.js', icon: Icons.javascript),
        SkillItem('React', icon: Icons.science_outlined, brandColor: SkillBrandColors.react),
        SkillItem('TypeScript', icon: Icons.data_object, brandColor: SkillBrandColors.typescript),
        SkillItem('Tailwind CSS', icon: Icons.waves, brandColor: SkillBrandColors.tailwind),
        SkillItem('Redux', icon: Icons.sync_alt, brandColor: SkillBrandColors.redux),
        SkillItem('Zustand'),
        SkillItem('shadcn/ui', icon: Icons.widgets_outlined),
      ],
    ),
    SkillCategory(
      icon: Icons.terminal,
      title: 'Backend',
      description: 'APIs and services',
      skills: [
        SkillItem('Go', icon: Icons.rocket_launch_outlined, brandColor: SkillBrandColors.go),
        SkillItem('Gin', icon: Icons.local_bar_outlined, brandColor: SkillBrandColors.gin),
        SkillItem('Node.js', icon: Icons.hub_outlined, brandColor: SkillBrandColors.node),
        SkillItem('Express', icon: Icons.alt_route),
        SkillItem('Bun', icon: Icons.bakery_dining_outlined),
        SkillItem('Python', icon: Icons.code, brandColor: SkillBrandColors.python),
        SkillItem('REST APIs'),
      ],
    ),
    SkillCategory(
      icon: Icons.storage,
      title: 'Databases',
      description: 'Storage and modeling',
      skills: [
        SkillItem('PostgreSQL', icon: Icons.table_chart_outlined, brandColor: SkillBrandColors.postgresql),
        SkillItem('MongoDB', icon: Icons.eco_outlined, brandColor: SkillBrandColors.mongodb),
        SkillItem('Mongoose', icon: Icons.link, brandColor: SkillBrandColors.mongoose),
        SkillItem('Redis', icon: Icons.bolt_outlined, brandColor: SkillBrandColors.redis),
      ],
    ),
    SkillCategory(
      icon: Icons.cloud_outlined,
      title: 'Cloud & DevOps',
      description: 'Shipping and automation',
      skills: [
        SkillItem('Docker', icon: Icons.view_in_ar_outlined, brandColor: SkillBrandColors.docker),
        SkillItem('GitHub Actions', icon: Icons.play_circle_outline, brandColor: SkillBrandColors.githubActions),
        SkillItem('CI/CD'),
        SkillItem('Vercel', icon: Icons.change_history),
        SkillItem('Git', icon: Icons.call_split, brandColor: SkillBrandColors.git),
      ],
    ),
    SkillCategory(
      icon: Icons.speed,
      title: 'Web Performance',
      description: 'Fast, well-ranked pages',
      skills: [
        SkillItem('SSR'),
        SkillItem('SEO'),
        SkillItem('Lighthouse', icon: Icons.lightbulb_outline, brandColor: SkillBrandColors.lighthouse),
      ],
    ),
    SkillCategory(
      icon: Icons.memory,
      title: 'CS Fundamentals',
      description: 'Problem-solving foundations',
      skills: [
        SkillItem('Data Structures'),
        SkillItem('Algorithms'),
        SkillItem('Competitive Programming'),
        SkillItem('Code Review'),
      ],
    ),
  ];
}
