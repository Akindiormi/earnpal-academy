import 'package:shared_preferences/shared_preferences.dart';

class UserService {
  static const _name        = 'user_name';
  static const _email       = 'user_email';
  static const _bio         = 'user_bio';
  static const _location    = 'user_location';
  static const _handle      = 'user_handle';
  static const _avatar      = 'user_avatar_index';
  static const _goals       = 'user_goals';
  static const _loggedIn    = 'user_logged_in';
  static const _onboarded   = 'onboarding_complete';
  static const _xp          = 'user_xp';
  static const _streak      = 'user_streak';
  static const _badges      = 'user_badges';
  static const _lastLogin   = 'user_last_login';
  static const _lessonsRead = 'lessons_read';
  static const _coursesStarted = 'courses_started';

  static Future<bool> isLoggedIn() async {
    final p = await SharedPreferences.getInstance();
    return p.getBool(_loggedIn) ?? false;
  }

  static Future<bool> isOnboarded() async {
    final p = await SharedPreferences.getInstance();
    return p.getBool(_onboarded) ?? false;
  }

  static Future<void> saveUser({
    required String name,
    required String email,
    String bio = '',
    String location = '',
    String handle = '',
    int avatarIndex = 0,
    List<String> goals = const [],
  }) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_name, name);
    await p.setString(_email, email);
    await p.setString(_bio, bio);
    await p.setString(_location, location);
    await p.setString(_handle, handle);
    await p.setInt(_avatar, avatarIndex);
    await p.setStringList(_goals, goals);
    await p.setBool(_loggedIn, true);
    if ((p.getInt(_xp) ?? -1) == -1) {
      await p.setInt(_xp, 0);
      await p.setInt(_streak, 0);
      await p.setStringList(_badges, []);
      await p.setStringList(_lessonsRead, []);
      await p.setStringList(_coursesStarted, []);
    }
  }

  static Future<Map<String, dynamic>> getUser() async {
    final p = await SharedPreferences.getInstance();
    return {
      'name':           p.getString(_name) ?? 'Learner',
      'email':          p.getString(_email) ?? '',
      'bio':            p.getString(_bio) ?? '',
      'location':       p.getString(_location) ?? '',
      'handle':         p.getString(_handle) ?? '',
      'avatarIndex':    p.getInt(_avatar) ?? 0,
      'goals':          p.getStringList(_goals) ?? [],
      'xp':             p.getInt(_xp) ?? 0,
      'streak':         p.getInt(_streak) ?? 0,
      'badges':         p.getStringList(_badges) ?? [],
      'lessonsRead':    p.getStringList(_lessonsRead) ?? [],
      'coursesStarted': p.getStringList(_coursesStarted) ?? [],
    };
  }

  static Future<void> markLessonRead(String lessonId) async {
    final p = await SharedPreferences.getInstance();
    final read = List<String>.from(p.getStringList(_lessonsRead) ?? []);
    if (!read.contains(lessonId)) {
      read.add(lessonId);
      await p.setStringList(_lessonsRead, read);
      await addXP(10);
    }
  }

  static Future<void> addXP(int amount) async {
    final p = await SharedPreferences.getInstance();
    final current = p.getInt(_xp) ?? 0;
    await p.setInt(_xp, current + amount);
    await _checkBadges(p, current + amount);
  }

  static Future<void> updateStreak() async {
    final p = await SharedPreferences.getInstance();
    final lastLogin = p.getString(_lastLogin) ?? '';
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final yesterday = DateTime.now()
        .subtract(const Duration(days: 1))
        .toIso8601String()
        .substring(0, 10);
    if (lastLogin == today) return;
    if (lastLogin == yesterday) {
      await p.setInt(_streak, (p.getInt(_streak) ?? 0) + 1);
    } else {
      await p.setInt(_streak, 1);
    }
    await p.setString(_lastLogin, today);
  }

  static int getLevel(int xp) => (xp / 100).floor() + 1;
  static int getXPInLevel(int xp) => xp % 100;
  static double getLevelProgress(int xp) => (xp % 100) / 100.0;

  static Future<void> _checkBadges(SharedPreferences p, int xp) async {
    final badges = List<String>.from(p.getStringList(_badges) ?? []);
    final lessons = (p.getStringList(_lessonsRead) ?? []).length;
    if (lessons >= 1  && !badges.contains('first_lesson')) badges.add('first_lesson');
    if (lessons >= 5  && !badges.contains('five_lessons'))  badges.add('five_lessons');
    if (lessons >= 10 && !badges.contains('ten_lessons'))   badges.add('ten_lessons');
    if (xp >= 100     && !badges.contains('xp_100'))        badges.add('xp_100');
    if (xp >= 500     && !badges.contains('xp_500'))        badges.add('xp_500');
    if (xp >= 1000    && !badges.contains('xp_1000'))       badges.add('xp_1000');
    final streak = p.getInt(_streak) ?? 0;
    if (streak >= 3   && !badges.contains('streak_3'))      badges.add('streak_3');
    if (streak >= 7   && !badges.contains('streak_7'))      badges.add('streak_7');
    if (streak >= 30  && !badges.contains('streak_30'))     badges.add('streak_30');
    await p.setStringList(_badges, badges);
  }

  static Future<void> logout() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(_loggedIn, false);
  }

  static Future<void> completeOnboarding() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(_onboarded, true);
  }
}
