/// Sesión local de la demo. El catálogo no exige cuenta.
enum SessionKind { guest, account }

abstract final class AppSession {
  static SessionKind kind = SessionKind.guest;

  static bool get isGuest => kind == SessionKind.guest;

  static void enterAsGuest() => kind = SessionKind.guest;

  static void enterAccount() => kind = SessionKind.account;
}
