/// Igual que UsuarioRespuestaDto del backend.
class Usuario {
  Usuario.fromJson(Map<String, dynamic> j)
      : id = j['id'] as String,
        correo = j['correo'] as String,
        nombre = j['nombre'] as String,
        apellidoP = j['apellidoP'] as String?,
        apellidoM = j['apellidoM'] as String?,
        telefono = j['telefono'] as String?,
        rol = j['rol'] as String, // empleado | jefe | desarrollador
        puesto = j['puesto'] as String,
        sede = j['sede'] as String,
        area = j['area'] as String,
        subarea = j['subarea'] as String?,
        extension = j['extension'] as String?;

  final String id, correo, nombre, rol, puesto, sede, area;
  final String? apellidoP, apellidoM, telefono, subarea, extension;
}
