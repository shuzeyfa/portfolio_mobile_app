/// Experience content mirrored from `components/sections/experience.tsx`.
/// Copy, order, and links must stay aligned with that source.
class WorkEntry {
  const WorkEntry({
    required this.title,
    required this.organization,
    required this.location,
    required this.period,
    required this.description,
    required this.technologies,
  });

  final String title;
  final String organization;
  final String location;
  final String period;
  final List<String> description;
  final List<String> technologies;
}

class EducationEntry {
  const EducationEntry({
    required this.degree,
    required this.institution,
    required this.location,
    required this.period,
    required this.description,
    required this.achievements,
  });

  final String degree;
  final String institution;
  final String location;
  final String period;
  final List<String> description;
  final List<String> achievements;
}

class Certification {
  const Certification({
    required this.title,
    required this.issuer,
    required this.date,
    required this.imageAsset,
    required this.imagePath,
    required this.aspectRatio,
    this.credentialUrl,
  });

  final String title;
  final String issuer;
  final String date;

  /// Bundled asset path under `assets/images/certifications/`.
  final String imageAsset;

  /// Origin-relative path on the deployed site (`/embedding-certificate...`),
  /// used for the "Open full size" link.
  final String imagePath;

  /// Intrinsic width / height of the certificate image.
  final double aspectRatio;

  /// Datacamp statement-of-accomplishment URL, when the cert has one.
  final String? credentialUrl;
}

class CertificationGroup {
  const CertificationGroup({required this.title, required this.items});

  final String title;
  final List<Certification> items;
}

abstract final class ExperienceData {
  static const List<WorkEntry> work = [
    WorkEntry(
      title: 'Frontend Developer',
      organization: 'Africa to Silicon Valley (A2SV)',
      location: 'Adama, Ethiopia',
      period: 'Oct – Dec 2025',
      description: [
        'Developed core frontend features for an AI-powered e-commerce '
            'platform using Next.js and TypeScript',
        'Built responsive UI components with Tailwind CSS for a seamless '
            'experience across devices',
        'Integrated the frontend with backend APIs for authentication, '
            'products, and cart functionality',
        'Managed cart, user session, and inventory state with Redux',
        'Collaborated in an agile team and participated in code reviews',
      ],
      technologies: ['Next.js', 'TypeScript', 'Tailwind CSS', 'Redux', 'Vercel'],
    ),
    WorkEntry(
      title: 'Independent Projects',
      organization: 'Self-Initiated',
      location: 'Adama, Ethiopia',
      period: '2024 – 2025',
      description: [
        'Built NoteBook, a private AI-powered note-taking app for capturing '
            'and organizing daily learnings',
        'Developed Islamic Nasheed, a modern web app for browsing and playing '
            'nasheeds with a custom audio player',
        'Created an English speech-to-text app with real-time browser-based '
            'transcription',
        'Shipped a full-featured blog platform with secure BetterAuth '
            'authentication and rich-text editing',
      ],
      technologies: ['Next.js', 'Go', 'Express', 'BetterAuth', 'MongoDB'],
    ),
  ];

  static const List<EducationEntry> education = [
    EducationEntry(
      degree: 'B.Sc. in Software Engineering',
      institution: 'Adama Science and Technology University',
      location: 'Adama, Ethiopia',
      period: '2023 – 2027',
      description: [
        'Focus on Software Engineering and Database Systems',
        'Member of the Computer Science & Engineering Club',
      ],
      achievements: [
        'Delivered multiple team-based software development projects',
        'Participated in programming contests',
      ],
    ),
    EducationEntry(
      degree: 'Software Engineering & Problem Solving',
      institution: 'Africa to Silicon Valley (A2SV)',
      location: 'Adama, Ethiopia',
      period: '2025 – Present',
      description: [
        'Intensive training in data structures, algorithms, and competitive '
            'programming',
        'Hands-on full-stack development with TypeScript, Next.js, Node.js, '
            'and MongoDB',
        'Team projects following Agile methodology and Git workflow',
      ],
      achievements: [
        'Selected participant in the highly competitive A2SV program',
        'Built real-world projects including the ShopAlly AI platform',
      ],
    ),
  ];

  static const List<CertificationGroup> certificationGroups = [
    CertificationGroup(
      title: 'AI & Machine Learning',
      items: [
        Certification(
          title: 'Introduction to Embeddings with the OpenAI API',
          issuer: 'DataCamp',
          date: '2026',
          imageAsset:
              'assets/images/certifications/embedding-certificate_page-0001.webp',
          imagePath: '/embedding-certificate_page-0001.webp',
          aspectRatio: 1600 / 923,
          credentialUrl:
              'https://www.datacamp.com/statement-of-accomplishment/course/'
              'b03b55b0bd1a2a664133eb5cd277278349b5b9ff?raw=1',
        ),
        Certification(
          title: 'Developing AI Systems with OpenAI API',
          issuer: 'DataCamp',
          date: '2026',
          imageAsset:
              'assets/images/certifications/developing-ai-with-open-ai_page-0001.webp',
          imagePath: '/developing-ai-with-open-ai_page-0001.webp',
          aspectRatio: 1600 / 923,
          credentialUrl:
              'https://www.datacamp.com/statement-of-accomplishment/course/'
              'c6c08c712a257f06d5c49a924c2e5eb158f9eeef?raw=1',
        ),
        Certification(
          title: 'LLMOps concepts',
          issuer: 'DataCamp',
          date: '2026',
          imageAsset: 'assets/images/certifications/LLMOPs_page-0001.webp',
          imagePath: '/LLMOPs_page-0001.webp',
          aspectRatio: 1600 / 923,
          credentialUrl:
              'https://www.datacamp.com/statement-of-accomplishment/course/'
              'c6e176b12fce2d6deb0bf842a5dac12d0c73b0ae?raw=1',
        ),
      ],
    ),
    CertificationGroup(
      title: 'Competitive Programming',
      items: [
        Certification(
          title: 'Ethiopian Collegiate Programming Contest',
          issuer: 'ETCPC Ethiopia',
          date: '2024',
          imageAsset: 'assets/images/certifications/etcpc.webp',
          imagePath: '/etcpc.webp',
          aspectRatio: 1027 / 727,
        ),
        Certification(
          title: 'National Competitive Programming Contest',
          issuer: 'ALX Ethiopia',
          date: '2025',
          imageAsset: 'assets/images/certifications/ALX-contest.webp',
          imagePath: '/ALX-contest.webp',
          aspectRatio: 1026 / 726,
        ),
      ],
    ),
  ];

  static List<Certification> get certifications => [
    for (final group in certificationGroups) ...group.items,
  ];
}
