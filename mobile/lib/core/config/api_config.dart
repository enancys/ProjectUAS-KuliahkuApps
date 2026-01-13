class ApiConfig {
  // ==============================
  // BASE URL
  // ==============================

  /// Android Emulator
  static const String baseUrl = "https://b4a9f2622528.ngrok-free.app/api";

  // static const String baseUrl = "http://192.168.1.10:8000/api";

  // ==============================
  // AUTH API
  // ==============================
  static const String login = "/login";
  static const String register = "/register";
  static const String logout = "/logout";

  // ==============================
  // USER API
  // ==============================
  static const String users = "/users";

  // ==============================
  // COURSES API
  // ==============================
  static const String courses = "/courses";

  // ==============================
  // SCHEDULE API
  // ==============================
  static const String schedules = "/schedules";

  // ==============================
  // TASK API
  // ==============================
  static const String tasks = "/tasks";

  // ==============================
  // MATERIAL API (BANK MATERI)
  // ==============================
  static const String materials = "/materials";
}
