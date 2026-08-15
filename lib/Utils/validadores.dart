class Validadores {
  Validadores._();

  static final RegExp _correo = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final RegExp _telefono = RegExp(r'^\d{4}-?\d{4}$');
  static final RegExp _placa = RegExp(r'^[A-Za-z]{3}\d{4}$');

  static String? requerido(String? valor, String etiqueta) =>
      (valor == null || valor.trim().isEmpty) ? 'Ingresa $etiqueta' : null;

  static String? nombre(String? valor) {
    if (valor == null || valor.trim().length < 3) return 'Ingresa tu nombre completo';
    return null;
  }

  static String? correo(String? valor) {
    if (valor == null || !_correo.hasMatch(valor.trim())) return 'Ingresa un correo válido';
    return null;
  }

  static String? contrasena(String? valor) {
    if (valor == null || valor.length < 6) return 'Mínimo 6 caracteres';
    return null;
  }

  static String? confirmarContrasena(String? valor, String original) =>
      (valor != original) ? 'Las contraseñas no coinciden' : null;

  static String? telefono(String? valor) {
    if (valor == null || valor.trim().isEmpty) return 'Ingresa tu teléfono';
    if (!_telefono.hasMatch(valor.trim())) return 'Formato: 9999-9999';
    return null;
  }

  static String? placa(String? valor) {
    if (valor == null || valor.trim().isEmpty) return 'Ingresa la placa';
    if (!_placa.hasMatch(valor.trim().replaceAll(' ', '').replaceAll('-', ''))) return 'Formato: HAB1234';
    return null;
  }

  static String? numeroPositivo(String? valor, String etiqueta) {
    final double? n = double.tryParse(valor ?? '');
    if (n == null || n <= 0) return 'Ingresa $etiqueta válido';
    return null;
  }

  static String? anno(String? valor) {
    final int? n = int.tryParse(valor ?? '');
    final int actual = DateTime.now().year;
    if (n == null || n < 1980 || n > actual + 1) return 'Ingresa un año válido';
    return null;
  }
}
