/// Project entries mirrored from `components/sections/projects.tsx`.
/// Copy, tags, links, and order must stay aligned with that source.
class Project {
  const Project({
    required this.title,
    required this.description,
    required this.image,
    required this.tags,
    required this.demo,
    this.github,
    this.githubBackend,
    required this.featured,
  });

  final String title;
  final String description;

  /// Asset path under `assets/images/projects/`.
  final String image;
  final List<String> tags;
  final String demo;
  final String? github;
  final String? githubBackend;
  final bool featured;
}

abstract final class ProjectsData {
  static const List<Project> all = [
    Project(
      title: 'PharmaLink — Medicine Finder for Ethiopia',
      description:
          'Finding a specific medicine in Ethiopia usually means phoning or '
          'walking between pharmacies one at a time. I built the platform end '
          'to end — geolocation search across brand and generic names, '
          'real-time stock and ETB price comparison, and a bilingual '
          'Amharic/English interface — on a Go/Gin API backed by MongoDB and '
          'Redis. Patients can now confirm both availability and price before '
          'traveling to a pharmacy.',
      image: 'assets/images/projects/pharmalink.webp',
      tags: [
        'Next.js',
        'TypeScript',
        'Tailwind CSS',
        'Go',
        'Gin',
        'MongoDB',
        'Redis',
        'Firebase',
        'Geolocation',
      ],
      demo: 'https://pharmalink-ethiopia.vercel.app/',
      featured: true,
    ),
    Project(
      title: 'ShopAlly AI — E-commerce Shopping Assistant',
      description:
          'Ethiopian shoppers hit three compounding barriers in global '
          'e-commerce: currency conversion, unfamiliar sellers, and weak '
          'product discovery. Working on a team, I owned core frontend '
          'features — bilingual Amharic/English support, real-time ETB '
          'conversion, and the AI-driven product search flow — with Redux '
          'managing cart, session, and inventory state against a Go backend. '
          'Built and shipped during the A2SV engineering program.',
      image: 'assets/images/projects/shopally.webp',
      tags: ['Next.js', 'Redux', 'Tailwind CSS', 'Go', 'MongoDB'],
      github: 'https://github.com/ShopAlly-AI',
      demo: 'https://shop-ally-ai.vercel.app',
      featured: true,
    ),
    Project(
      title: 'A2SV Application Portal',
      description:
          "A2SV recruits engineers across Africa in cycles, so the application "
          "flow has to hold up for thousands of candidates at once. I built "
          "the portal's NextAuth authentication, its multi-phase application "
          "flow, and the program and alumni sections in Next.js and "
          "TypeScript, with Redux handling form and session state. It runs "
          "as the program's official entry point, serving thousands of "
          "applicants per cycle.",
      image: 'assets/images/projects/akil-project.webp',
      tags: [
        'Next.js',
        'TypeScript',
        'Tailwind CSS',
        'React',
        'Redux',
        'NextAuth',
      ],
      demo: 'https://a2sv-akil-project.vercel.app/',
      featured: true,
    ),
    Project(
      title: 'ASEB Energy — Corporate Website',
      description:
          'ASEB Energy needed a public site covering hybrid solar, wind, '
          'hydro, and biomass work across three distinct content areas: power '
          'solutions, regional pilot projects, and TVET training programs. I '
          'delivered the full responsive build in Next.js and TypeScript, '
          'with Framer Motion driving the section reveals. Shipped as a '
          'client engagement and now their live site.',
      image: 'assets/images/projects/aseb-energy.webp',
      tags: ['Next.js', 'TypeScript', 'Tailwind CSS', 'Framer Motion'],
      demo: 'https://ethio-hybrid-energy-eight.vercel.app/',
      featured: true,
    ),
    Project(
      title: 'NoteBook — AI-Powered Note Taking',
      description:
          'Getting AI help while writing usually means leaving the editor for '
          'a chat window and losing your place. I built both halves — a '
          'rich-text Next.js client and a JWT-secured Go/Gin REST API over '
          'MongoDB — with summarization and explanations running through Groq '
          'inline. The assistance stays inside the editor instead of in a '
          'separate tool.',
      image: 'assets/images/projects/notebook-img.webp',
      tags: ['Next.js', 'TypeScript', 'Go', 'Gin', 'MongoDB', 'Groq AI', 'Zod'],
      demo: 'https://your-note-taker.vercel.app/',
      featured: true,
    ),
    Project(
      title: 'BlogCraft — Social Blogging Platform',
      description:
          'Most side-project blogs stub out authentication; I built this one '
          'around the full account lifecycle — email verification, password '
          'reset, and sessions through BetterAuth. I added Cloudinary image '
          'uploads, per-user likes and comments, Redis-cached feeds, and rate '
          'limiting on the Express API.',
      image: 'assets/images/projects/BlogCraft.webp',
      tags: [
        'Next.js',
        'Express',
        'BetterAuth',
        'MongoDB',
        'Redis',
        'Cloudinary',
      ],
      github: 'https://github.com/shuzeyfa/BlopPost-with-betterAuth-fixedOne',
      demo: 'https://blogcraft-with-betterauth.vercel.app/',
      featured: false,
    ),
    Project(
      title: 'Islamic Nasheed Player',
      description:
          'Audio apps tend to break the moment navigation unmounts the player. '
          'I lifted playback, queue, and track position into Zustand so they '
          'survive route changes, and built the transport controls and a '
          'mobile-first layout around it.',
      image: 'assets/images/projects/nasheed-player.webp',
      tags: ['Next.js', 'TypeScript', 'Zustand', 'Tailwind CSS'],
      github: 'https://github.com/shuzeyfa/Islamic-Nasheed',
      demo: 'https://islamic-nasheed.vercel.app/',
      featured: false,
    ),
    Project(
      title: 'Speech to Text Transcriber',
      description:
          'Browser speech recognition is fast but only handles a live '
          'microphone. I built a transcriber that covers both paths — live '
          'capture through the Web Speech API and uploaded audio files '
          'through GroqCloud — returning copyable text either way.',
      image: 'assets/images/projects/audio-to-text.webp',
      tags: ['Next.js', 'Tailwind CSS', 'GroqCloud', 'Web Speech API'],
      github: 'https://github.com/shuzeyfa/English-AudioSpeech-to-Text',
      demo: 'https://english-audio-speech-to-text.vercel.app/',
      featured: false,
    ),
  ];

  static List<Project> get featured =>
      all.where((project) => project.featured).toList(growable: false);

  static List<Project> get others =>
      all.where((project) => !project.featured).toList(growable: false);
}
