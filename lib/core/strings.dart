import 'package:health_fitness_tracker/domain/api_models.dart';
import 'package:health_fitness_tracker/domain/log_entry.dart';
import 'package:health_fitness_tracker/domain/profile.dart';

/// Every user-facing string in the app lives here (AGENT.md §8).
///
/// No other file may contain literal UI copy. Wellness wording only: no
/// diagnosis, treatment or medical claims (AGENT.md §6.9).
abstract final class Strings {
  static const appName = 'VitalHabit';

  static const disclaimer =
      'General wellness guidance only. Not medical advice.';
  static const disclaimerAcknowledge =
      'I understand this is general wellness guidance, not medical advice.';

  // Attribution (NFR-08, APP-14)
  static const offAttribution =
      'Food data from Open Food Facts contributors (ODbL)';
  static const offAttributionDetail =
      'openfoodfacts.org — an open, collaborative food database.';
  static const openWeatherAttribution = 'Weather data by OpenWeather';
  static const openWeatherDetail =
      'openweathermap.org — current weather and city lookup.';
  static const firebaseAttribution = 'Sign-in, sync and reminders by Firebase';
  static const firebaseDetail =
      'Google Firebase Authentication, Firestore '
      'and Cloud Messaging.';
  static const localFoodsAttribution = 'Malaysian dishes (approximate)';
  static const localFoodsDetail =
      'Typical values per serving based on the Malaysian Food Composition '
      'Database (MyFCD). Recipes vary.';
  static const dataSources = 'Data sources';

  // Auth (PRD-01 §3.1)
  static const loginTitle = 'Welcome back';
  static const signUpTitle = 'Create your account';
  static const emailLabel = 'Email';
  static const passwordLabel = 'Password';
  static const confirmPasswordLabel = 'Confirm password';
  static const signInAction = 'Sign in';
  static const signUpAction = 'Sign up';
  static const signOutAction = 'Sign out';
  static const continueWithGoogle = 'Continue with Google';
  static const forgotPassword = 'Forgot password?';
  static const noAccountPrompt = 'New here? Create an account';
  static const haveAccountPrompt = 'Already have an account? Sign in';
  static const passwordTooShort = 'Use at least 8 characters.';
  static const passwordsDoNotMatch = 'Passwords do not match.';
  static const resetEmailSent = 'Check your inbox for a reset link.';
  static const showPassword = 'Show password';
  static const hidePassword = 'Hide password';

  // Error mapping — never show raw exception text.
  static const errWrongPassword = 'That password is not correct.';
  static const errUserNotFound = 'No account found for that email.';
  static const errEmailInUse = 'An account already exists for that email.';
  static const errInvalidEmail = 'Enter a valid email address.';
  static const errWeakPassword = 'Choose a stronger password.';
  static const errTooManyRequests = 'Too many attempts. Try again later.';
  static const errNoNetwork =
      'No connection. Check your internet and try again.';
  static const errGoogleCancelled = 'Google sign-in was cancelled.';
  static const errUnknown = 'Something went wrong. Please try again.';
  static const errApiValidation = 'Some values are out of range. Check them.';
  static const errApiAuth = 'Your session expired. Please sign in again.';
  static const errCityNotFound =
      'We could not find that city. Try another spelling or a nearby city.';
  static const errProfileIncomplete = 'Finish setting up your profile first.';
  static const errProviderUnavailable =
      'A data service is unavailable right now. Try again shortly.';
  static const errNotFound = 'That item is no longer available.';
  static const errServer = 'The server had a problem. Try again shortly.';
  static const errApiTimeout =
      'The server is waking up. This can take up to 30 seconds — try again.';
  static const errApiNotConfigured =
      'The VitalHabit server address is not set in this build.';
  static const foodSearchUnavailable =
      'Food search is unavailable. Enter it manually.';

  // Validation
  static const valEnterNumber = 'Enter a number.';
  static const valWholeNumber = 'Enter a whole number.';
  static String valRange(num min, num max) =>
      'Enter a value from ${_n(min)} to ${_n(max)}.';
  static const valCity = 'Enter a city name (2–80 characters).';
  static const valMealName = 'Enter a name (up to 120 characters).';
  static const valFoodQuery = 'Type at least 2 characters.';

  // Navigation
  static const navDashboard = 'Today';
  static const navLog = 'Log';
  static const navWeekly = 'Weekly';
  static const navProfile = 'Profile';

  // Onboarding (PRD-01 §3.2)
  static const onboardingTitle = 'About you';
  static String onboardingStepTitle(int step) =>
      const ['About you', 'Lifestyle and city', 'Your goal'][step];
  static String onboardingProgress(int step) => 'Step ${step + 1} of 3';
  static const onboardingContinue = 'Continue';
  static const onboardingBack = 'Back';
  static const onboardingFinish = 'See my targets';
  static const sexLabel = 'Sex';
  static String sex(String s) =>
      const {'female': 'Female', 'male': 'Male', 'other': 'Other'}[s] ?? s;
  static const ageLabel = 'Age';
  static const heightLabel = 'Height';
  static const weightLabel = 'Weight';
  static const activityLevelLabel = 'Activity level';
  static String activityLevel(String a) =>
      const {
        'sedentary': 'Sedentary',
        'light': 'Lightly active',
        'moderate': 'Moderately active',
        'active': 'Active',
        'very_active': 'Very active',
      }[a] ??
      a;
  static String activityLevelHint(String a) =>
      const {
        'sedentary': 'Mostly sitting, little exercise',
        'light': 'Light exercise 1–3 days a week',
        'moderate': 'Moderate exercise 3–5 days a week',
        'active': 'Hard exercise 6–7 days a week',
        'very_active': 'Physical job or training twice a day',
      }[a] ??
      '';
  static const cityLabel = 'City';
  static const cityHelper = 'Used for the weather tip. No GPS is used.';
  static String goal(String g) =>
      const {'lose': 'Lose', 'maintain': 'Maintain', 'gain': 'Gain'}[g] ?? g;
  static String weeklyRate(double kg) =>
      'Weekly rate: ${kg.toStringAsFixed(1)} kg';
  static const fastRateNote = 'Faster changes are harder to sustain.';
  static const locationSkipped =
      'City lookup is unavailable. You can set your city later in Profile.';

  // Targets (PRD-01 §3.3)
  static const targetsTitle = 'Your targets';
  static const calorieTargetLabel = 'Daily calorie target';
  static String bmrTdee(int bmr, int tdee) =>
      'BMR $bmr kcal · daily energy use $tdee kcal';
  static const waterTargetLabel = 'Base water target';
  static const startTracking = 'Start tracking';
  static const targetsUpdated = 'Targets updated.';
  static String targetsLine(int kcal, int water) =>
      '${kcal.toString()} kcal · ${ml(water)} water';

  // Units
  static String kcal(int v) => '$v kcal';
  static String ml(int v) => '$v ml';
  static String grams(int v) => '$v g';
  static String gramsOf(int v, int target) => '$v / $target g';
  static String mlOf(int v, int goal) => '$v / $goal ml';
  static String hours(double h) =>
      '${h == h.roundToDouble() ? h.toInt() : h.toStringAsFixed(1)} h';
  static String kcalPer100g(double v) => '${v.round()} kcal/100 g';

  // States
  static const loading = 'Loading…';
  static const retry = 'Retry';
  static const errorGeneric = 'Something went wrong.';
  static const emptyDashboard = 'Log your first meal or water';
  static const emptyLogDay = 'Nothing logged on this day yet.';
  static const offlineBanner = 'Offline — showing saved data';
  static const updating = 'Updating…';
  static const pendingSync = 'waiting to sync';

  // Dashboard (PRD-01 §3.4)
  static const addLog = 'Add';
  static const healthScore = 'Health score';
  static const scoreNotYet = 'Log something to see your score';
  static String scoreSemantics(int score, String label) =>
      'Health score $score out of 100, $label';
  static const tapForBreakdown = 'Tap for the breakdown';
  static const scoreBreakdown = 'Score breakdown';
  static const componentCalories = 'Calories';
  static const componentWater = 'Water';
  static const componentExercise = 'Exercise';
  static const componentSleep = 'Sleep';
  static const componentStreak = 'Streak';
  static String componentWeight(String name, int weight) => '$name ($weight%)';
  static const calories = 'Calories';
  static String ofTarget(int target) => 'of $target';
  static String kcalLeft(int v) => '$v kcal left';
  static String kcalOver(int v) => '$v kcal over target';
  static const protein = 'Protein';
  static const carbs = 'Carbs';
  static const fat = 'Fat';
  static const water = 'Water';
  static String waterGoalRaised(int bonus) =>
      'Goal raised by $bonus ml for today\'s heat';
  static String waterAdded(int v) => 'Added $v ml of water';
  static const streakLabel = 'Streak';
  static String streakDays(int d) => d == 1 ? '1 day' : '$d days';
  static String streakSummary(int current, int longest) =>
      '${streakDays(current)} (best ${streakDays(longest)})';

  // Day Line (dashboard route of four stops)
  static const stopHydrate = 'Hydrate';
  static const stopFuel = 'Fuel';
  static const stopMove = 'Move';
  static const stopRest = 'Rest';
  static const stopReached = 'reached';
  static const stopNotYet = 'not reached yet';
  static String dateLine(DateTime d) =>
      '${const ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'][d.weekday - 1]} '
      '${d.day} ${const ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'][d.month - 1]}';
  static String scoreLine(int score) => 'Score $score of 100';
  static String waterToGo(int v) => '$v ml to go';
  static const waterDone = 'Goal reached. Nicely done.';
  static String kcalOfTarget(int v, int target) => '$v of $target kcal';
  static const fuelNone = 'No meals logged yet';
  static const moveNone = 'No workout logged yet';
  static const moveHint = 'A short walk counts.';
  static const restHint = 'Aim for 7 to 9 hours.';
  static const statusReady = 'Ready when you are';
  static String statusLine(String label, int score) => '$label · $score';
  static const moveDone = 'Activity logged. Nice work.';
  static String moveValue(int minutes, int burned) => '$minutes min';
  static String moveBurned(int burned) => '≈$burned kcal burned. Nice work.';
  static const restNone = 'Log last night\'s sleep';
  static const restDone = 'Sleep logged';
  static const addMeal = 'Add meal';
  static const addWorkout = 'Add workout';
  static const addSleep = 'Log sleep';
  static const dayLineSemantics = 'Today\'s route';

  // Weather (WX-02)
  static String weatherHeadline(double tempC, String condition) =>
      '${tempC.toStringAsFixed(1)} °C · $condition';
  static String bonusMl(int v) => '+$v ml';
  static const weatherStale = 'Last weather saved today';

  // Logs (PRD-01 §3.5–3.9)
  static String logType(String t) =>
      const {
        'water': 'Water',
        'meal': 'Meal',
        'workout': 'Workout',
        'sleep': 'Sleep',
        'weight': 'Weight',
      }[t] ??
      t;
  static String addLogTitle(String t) => 'Add ${logType(t).toLowerCase()}';
  static String editLogTitle(String t) => 'Edit ${logType(t).toLowerCase()}';
  static String forDate(String dateKey) => 'For $dateKey';
  static String dayChip(String dateKey, String today) {
    if (dateKey == today) return 'Today';
    final d = DateTime.parse(dateKey);
    return '${weekdayShort(d.weekday - 1)} ${d.day}/${d.month}';
  }

  static String logTitle(LogEntry e) => switch (e.type) {
    LogType.water => ml(e.waterMl),
    LogType.meal => '${e.mealName} · ${kcal(e.kcal.round())}',
    LogType.workout =>
      '${activity(e.activity)} · ${e.durationMin} min'
          '${e.kcalBurned > 0 ? ' · ≈${e.kcalBurned} kcal' : ''}',
    LogType.sleep => hours(e.sleepHours),
    LogType.weight => '${e.weightKg.toStringAsFixed(1)} kg',
  };
  static const logSaved = 'Saved.';
  static const logUpdated = 'Updated.';
  static const logDeleted = 'Entry deleted.';
  static const undo = 'Undo';
  static const save = 'Save';
  static const cancel = 'Cancel';
  static const quickAdd = 'Quick add';
  static const customAmount = 'Custom amount';
  static const sleepWakeNote = 'Sleep counts on the day you woke up.';
  static const recalcTitle = 'Update your targets?';
  static const recalcBody =
      'Your weight changed by more than 5% since your targets were set.';
  static const recalculate = 'Recalculate';
  static const notNow = 'Not now';

  // Workout (PRD-01 §3.7)
  static const activityLabel = 'Activity';
  static String activity(String a) =>
      const {
        'walking': 'Walking',
        'jogging': 'Jogging',
        'running': 'Running',
        'cycling': 'Cycling',
        'swimming': 'Swimming',
        'strength': 'Strength training',
        'yoga': 'Yoga',
        'hiit': 'HIIT',
        'badminton': 'Badminton',
        'football': 'Football',
        'other': 'Other',
      }[a] ??
      a;
  static const durationLabel = 'Duration';
  static const estimating = 'Estimating…';
  static String burnEstimate(int kcal) => '≈ $kcal kcal burned';
  static const burnUnavailable =
      'Estimate unavailable right now. Minutes still count.';
  static const burnUnavailableSaved =
      'Saved without a calorie estimate. Minutes still count.';

  // Meal (PRD-01 §3.6)
  static const mealTypeLabel = 'Meal';
  static String mealType(String m) =>
      const {
        'breakfast': 'Breakfast',
        'lunch': 'Lunch',
        'dinner': 'Dinner',
        'snack': 'Snack',
      }[m] ??
      m;
  static const searchTab = 'Search';
  static const manualTab = 'Manual';
  static const foodSearchHint = 'Search foods, e.g. oats';
  static const searchAction = 'Search';
  static String cooldown(int s) => 'Wait ${s}s';
  static const foodSearchIdle =
      'Type a food and press Search. Malaysian dishes appear first.';
  static const noFoodResults = 'No matches found.';
  static const enterManually = 'Enter manually';
  static const fromCache = 'Saved results (no new request)';
  static const fromStaleCache = 'Older saved results — food search is offline';
  static const approximate = 'approximate';
  static const incomplete = 'incomplete';
  static const incompleteNote =
      'Some nutrients are missing for this item and count as 0.';
  static const servingLabel = 'Serving';
  static String servingSummary(int kcal, double p, double c, double f) =>
      '$kcal kcal · P ${p.toStringAsFixed(1)} g · '
      'C ${c.toStringAsFixed(1)} g · F ${f.toStringAsFixed(1)} g';
  static const mealNameLabel = 'Name';

  // Weekly (PRD-01 §3.10)
  static String weekRange(String start, String end) {
    String f(String k) {
      final p = k.split('-');
      if (p.length != 3) return k;
      const m = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      return '${int.parse(p[2])} ${m[int.parse(p[1]) - 1]}';
    }

    return '${f(start)} – ${f(end)}';
  }

  static const previousWeek = 'Previous week';
  static const nextWeek = 'Next week';
  static const buildingReport = 'Building your weekly report…';
  static const avgScore = 'Average score';
  static const daysLogged = 'Days logged';
  static const bestDay = 'Best day';
  static const worstDay = 'Lowest day';
  static String dayScore(DayScore d) => '${d.date} · ${d.score ?? '–'}';
  static String weekdayShort(int i) =>
      const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][i % 7];
  static String trendText(List<DayScore> trend) =>
      'Scores: ${[for (var i = 0; i < trend.length; i++) '${weekdayShort(i)} ${trend[i].score ?? 'not logged'}'].join(', ')}.';
  static const insightsTitle = 'Insights';
  static const nothingToFlag = 'Nothing to flag this week';
  static String severity(String s) => s == 'warn' ? 'Worth a look' : 'Tip';
  static const suggestionTitle = 'Suggested for next week';
  static String suggestionNumbers(int kcal, int water, String goal) =>
      '${Strings.goal(goal)}: $kcal kcal · ${ml(water)} water a day';
  static const accept = 'Accept';
  static const keepCurrent = 'Keep current';

  // Profile and settings (PRD-01 §3.11)
  static const yourProfile = 'Your profile';
  static String profileSummary(Profile p) => [
    if (p.age != null) '${p.age} y',
    if (p.heightCm != null) '${p.heightCm!.round()} cm',
    if (p.weightKg != null) '${p.weightKg!.toStringAsFixed(1)} kg',
    if (p.goal != null) goal(p.goal!),
  ].join(' · ');
  static const editProfile = 'Edit profile';
  static const editProfileHint = 'Saving recalculates your targets';
  static const saveAndRecalculate = 'Save and recalculate';
  static const cityNotSet = 'Not set — weather tips are off';
  static const cityUpdated = 'City updated.';
  static const reminderLabel = 'Daily reminder';
  static const reminderTimeLabel = 'Reminder time';
  static const reminderWindowNote =
      'Reminders are only sent between 07:00 and 22:30.';
  static String reminderClamped(String time) =>
      'Set to $time to stay within 07:00–22:30.';
  static const timezoneLabel = 'Time zone';

  // Configuration error (Firebase config files absent)
  static const configErrorTitle = 'Firebase is not configured';
  static const configErrorBody =
      'Add google-services.json (Android) and GoogleService-Info.plist (iOS), '
      'then restart the app. These files are kept out of git on purpose.';

  // About (PRD-01 §3.11)
  static const aboutTitle = 'About';
  static const appVersionLabel = 'Version';

  static String _n(num v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();
}
