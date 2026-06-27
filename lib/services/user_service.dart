import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserService {
  static const _firstName      = 'user_first_name';
  static const _lastName       = 'user_last_name';
  static const _name           = 'user_name';
  static const _email          = 'user_email';
  static const _bio            = 'user_bio';
  static const _location       = 'user_location';
  static const _handle         = 'user_handle';
  static const _avatar         = 'user_avatar_index';
  static const _goals          = 'user_goals';
  static const _loggedIn       = 'user_logged_in';
  static const _onboarded      = 'onboarding_complete';
  static const _xp             = 'user_xp';
  static const _streak         = 'user_streak';
  static const _badges         = 'user_badges';
  static const _lastLogin      = 'user_last_login';
  static const _lessonsRead       = 'lessons_read';
  static const _coursesStarted   = 'courses_started';
  static const _bookmarkedCourses = 'bookmarked_courses';

  // Notifier incremented whenever user data changes so screens can react.
  static final refreshNotifier = ValueNotifier<int>(0);
  static void _notifyChange() => refreshNotifier.value++;

  // ─── Auth ────────────────────────────────────────────────────────────────

  static Future<bool> isLoggedIn() async {
    final p = await SharedPreferences.getInstance();
    return p.getBool(_loggedIn) ?? false;
  }

  static Future<bool> isOnboarded() async {
    final p = await SharedPreferences.getInstance();
    return p.getBool(_onboarded) ?? false;
  }

  // ─── Save / update ────────────────────────────────────────────────────────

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
    // Initialise XP/streak only for brand-new accounts.
    if ((p.getInt(_xp) ?? -1) == -1) {
      await p.setInt(_xp, 0);
      await p.setInt(_streak, 0);
      await p.setStringList(_badges, []);
      await p.setStringList(_lessonsRead, []);
      await p.setStringList(_coursesStarted, []);
    }
    _notifyChange();
  }

  static Future<void> updateProfile({
    String? firstName,
    String? lastName,
    String? bio,
    String? location,
    String? handle,
    int? avatarIndex,
    List<String>? goals,
  }) async {
    final p = await SharedPreferences.getInstance();

    final fn = firstName ?? (p.getString(_firstName) ?? '');
    final ln = lastName  ?? (p.getString(_lastName)  ?? '');

    if (firstName != null) await p.setString(_firstName, firstName);
    if (lastName  != null) await p.setString(_lastName,  lastName);

    // Keep combined name in sync.
    if (firstName != null || lastName != null) {
      final combined = [fn, ln].where((s) => s.isNotEmpty).join(' ');
      if (combined.isNotEmpty) await p.setString(_name, combined);
    }

    if (bio         != null) await p.setString(_bio,      bio);
    if (location    != null) await p.setString(_location, location);
    if (handle      != null) await p.setString(_handle,   handle);
    if (avatarIndex != null) await p.setInt(_avatar,      avatarIndex);
    if (goals       != null) await p.setStringList(_goals, goals);
    _notifyChange();
  }

  // ─── Read ─────────────────────────────────────────────────────────────────

  static Future<Map<String, dynamic>> getUser() async {
    final p = await SharedPreferences.getInstance();
    final fullName    = p.getString(_name) ?? 'Learner';
    final storedFirst = p.getString(_firstName) ?? '';
    final storedLast  = p.getString(_lastName)  ?? '';

    String firstName, lastName;
    if (storedFirst.isNotEmpty) {
      firstName = storedFirst;
      lastName  = storedLast;
    } else {
      final parts = fullName.trim().split(' ');
      firstName = parts.isNotEmpty ? parts.first : fullName;
      lastName  = parts.length > 1 ? parts.sublist(1).join(' ') : '';
    }

    return {
      'name':           fullName,
      'firstName':      firstName,
      'lastName':       lastName,
      'email':          p.getString(_email)   ?? '',
      'bio':            p.getString(_bio)     ?? '',
      'location':       p.getString(_location)  ?? '',
      'handle':         p.getString(_handle)  ?? '',
      'avatarIndex':    p.getInt(_avatar)     ?? 0,
      'goals':          p.getStringList(_goals) ?? [],
      'xp':             p.getInt(_xp)         ?? 0,
      'streak':         p.getInt(_streak)     ?? 0,
      'badges':         p.getStringList(_badges)       ?? [],
      'lessonsRead':    p.getStringList(_lessonsRead)  ?? [],
      'coursesStarted': p.getStringList(_coursesStarted) ?? [],
    };
  }

  // ─── XP & progress ───────────────────────────────────────────────────────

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
    _notifyChange();
  }

  /// Returns completion ratio [0.0, 1.0] for a specific course.
  static Future<double> getCourseProgress(
      String courseId, int totalLessons) async {
    if (totalLessons == 0) return 0.0;
    final p = await SharedPreferences.getInstance();
    final read = p.getStringList(_lessonsRead) ?? [];
    int count = 0;
    for (int i = 0; i < totalLessons; i++) {
      if (read.contains('${courseId}_lesson_$i')) count++;
    }
    return count / totalLessons;
  }

  /// Number of distinct courses where at least one lesson has been read.
  static Future<int> getCoursesInProgress() async {
    final p = await SharedPreferences.getInstance();
    final read = p.getStringList(_lessonsRead) ?? [];
    final courseIds = <String>{};
    for (final key in read) {
      final parts = key.split('_lesson_');
      if (parts.length == 2) courseIds.add(parts.first);
    }
    return courseIds.length;
  }

  // ─── Profile completeness ─────────────────────────────────────────────────

  /// Returns a completion ratio [0.0, 1.0] based on filled profile fields.
  static double getProfileCompleteness(Map<String, dynamic> user) {
    int filled = 0;
    if ((user['name']     as String? ?? '').isNotEmpty) filled++;
    if ((user['email']    as String? ?? '').isNotEmpty) filled++;
    if ((user['bio']      as String? ?? '').isNotEmpty) filled++;
    if ((user['location'] as String? ?? '').isNotEmpty) filled++;
    if ((user['handle']   as String? ?? '').isNotEmpty) filled++;
    if (((user['goals'] as List?) ?? []).isNotEmpty)    filled++;
    return filled / 6.0;
  }

  // ─── Streak ───────────────────────────────────────────────────────────────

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
    _notifyChange();
  }

  // ─── Level helpers ────────────────────────────────────────────────────────

  static int getLevel(int xp)           => (xp / 100).floor() + 1;
  static int getXPInLevel(int xp)       => xp % 100;
  static double getLevelProgress(int xp) => (xp % 100) / 100.0;

  // ─── Badges ───────────────────────────────────────────────────────────────

  static Future<void> _checkBadges(SharedPreferences p, int xp) async {
    final badges  = List<String>.from(p.getStringList(_badges) ?? []);
    final lessons = (p.getStringList(_lessonsRead) ?? []).length;
    if (lessons >= 1  && !badges.contains('first_lesson')) badges.add('first_lesson');
    if (lessons >= 5  && !badges.contains('five_lessons'))  badges.add('five_lessons');
    if (lessons >= 10 && !badges.contains('ten_lessons'))   badges.add('ten_lessons');
    if (xp >= 100     && !badges.contains('xp_100'))        badges.add('xp_100');
    if (xp >= 500     && !badges.contains('xp_500'))        badges.add('xp_500');
    if (xp >= 1000    && !badges.contains('xp_1000'))       badges.add('xp_1000');
    final streak = p.getInt(_streak) ?? 0;
    if (streak >= 3  && !badges.contains('streak_3'))  badges.add('streak_3');
    if (streak >= 7  && !badges.contains('streak_7'))  badges.add('streak_7');
    if (streak >= 30 && !badges.contains('streak_30')) badges.add('streak_30');
    await p.setStringList(_badges, badges);
  }

  // ─── Bookmarks ───────────────────────────────────────────────────────────

  static Future<List<String>> getBookmarkedCourses() async {
    final p = await SharedPreferences.getInstance();
    return p.getStringList(_bookmarkedCourses) ?? [];
  }

  static Future<bool> isBookmarked(String courseId) async {
    final bookmarks = await getBookmarkedCourses();
    return bookmarks.contains(courseId);
  }

  static Future<bool> toggleBookmark(String courseId) async {
    final p = await SharedPreferences.getInstance();
    final bookmarks = List<String>.from(
        p.getStringList(_bookmarkedCourses) ?? []);
    final wasBookmarked = bookmarks.contains(courseId);
    if (wasBookmarked) {
      bookmarks.remove(courseId);
    } else {
      bookmarks.add(courseId);
    }
    await p.setStringList(_bookmarkedCourses, bookmarks);
    _notifyChange();
    return !wasBookmarked; // returns new state (true = now bookmarked)
  }

  // ─── Session ──────────────────────────────────────────────────────────────

  static Future<void> logout() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(_loggedIn, false);
    _notifyChange();
  }

  static Future<void> completeOnboarding() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(_onboarded, true);
  }
}
