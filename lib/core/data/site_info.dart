/// Canonical site origin and profile handles, mirrored from
/// `lib/site.ts` in the Next.js repo so links and API paths stay in one place.
abstract final class SiteInfo {
  static const String baseUrl = 'https://huzeyfa-dev.vercel.app';

  static const String githubHandle = 'shuzeyfa';
  static const String codeforcesHandle = 'shuzeyfa';
  static const String leetcodeHandle = 'shuzeyfa';

  static const String githubProfile =
      'https://github.com/$githubHandle';
  static const String codeforcesProfile =
      'https://codeforces.com/profile/$codeforcesHandle';
  static const String leetcodeProfile =
      'https://leetcode.com/u/$leetcodeHandle';

  static const String resumeUrl = 'https://flowcv.com/resume/4rj35k0n1uke';
}
