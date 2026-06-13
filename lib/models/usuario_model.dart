class UsuarioModel {
  final int idUsuario;
  final int idPersona;
  final String nombre;
  final String apellido;
  final String rol;

  UsuarioModel({
    required this.idUsuario,
    required this.idPersona,
    required this.nombre,
    required this.apellido,
    required this.rol,
  });

  factory UsuarioModel.fromJson(Map<String, dynamic> json) {
    return UsuarioModel(
      idUsuario: json['idUsuario'],
      idPersona: json['idPersona'],
      nombre: json['nombre'],
      apellido: json['apellido'],
      rol: json['rol'],
    );
  }
}