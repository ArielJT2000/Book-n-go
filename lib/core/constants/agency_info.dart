/// Datos públicos de Book N Go. El perfil de WhatsApp Business
/// trae un nombre de persona que no se muestra en la app.
abstract final class AgencyInfo {
  static const name = 'Book N Go';
  static const pageName = 'Book N Go - Agencia de viajes';
  static const category = 'Agencia de turismo';
  static const tagline = 'Diseñadores de Viajes';
  static const headline = 'Somos tu viaje ideal';
  static const description =
      'Tu libertad para disfrutar la vida. '
      'Diseñamos cada itinerario alrededor de tu comodidad, '
      'tu tiempo y tus sueños de viaje.';
  static const slogan = 'You dream, we plan';
  static const hours = 'Abierto las 24 horas';

  static const address =
      'Barrio Suyapa, 10 calle entre 15 y 16 avenida, local 1, '
      'San Pedro Sula, Cortés, Honduras';
  static const latitude = 15.499000;
  static const longitude = -88.036400;

  static const email = 'hola@bookngo.com.hn';

  /// Teléfono público del sitio.
  static const expertPhone = '50489786795';
  static const expertPhoneLabel = '+504 8978-6795';

  /// WhatsApp del perfil de la agencia.
  static const agencyWhatsApp = '50488465995';
  static const agencyWhatsAppLabel = '+504 8846-5995';

  /// Asesor para seguimiento de compra.
  static const advisorWhatsApp = '50499159703';
  static const advisorWhatsAppLabel = '+504 9915-9703';

  static const instagramUrl = 'https://www.instagram.com/bookngohn';
  static const facebookUrl =
      'https://www.facebook.com/share/1LJJ5FSNrF/?mibextid=wwXIfr';

  static const appleMapsUrl =
      'https://maps.apple.com/place?address=10a%20Calle%20SO,%20San%20Pedro%20Sula,%20Cort%C3%A9s,%20Honduras&coordinate=15.499000,-88.036400&name=10a%20Calle%20SO&map=explore';

  static String get googleMapsUrl =>
      'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude';
}
