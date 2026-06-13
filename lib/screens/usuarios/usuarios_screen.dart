import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../config/api_config.dart';

class UsuariosScreen extends StatefulWidget {
  const UsuariosScreen({super.key});

  @override
  State<UsuariosScreen> createState() => _UsuariosScreenState();
}

class _UsuariosScreenState extends State<UsuariosScreen> {
  bool loading = true;

  List usuarios = [];
  List filtrados = [];
  List roles = [];

  int? idUsuarioEditando;
  int? idPersonaEditando;
  int? idRolSeleccionado;

  final buscarController = TextEditingController();
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    cargarTodo();
  }

  Future<void> cargarTodo() async {
    setState(() => loading = true);
    await cargarUsuarios();
    await cargarRoles();
    setState(() => loading = false);
  }

  Future<void> cargarUsuarios() async {
    final response = await http.get(
      Uri.parse("${ApiConfig.baseUrl}/usuarios/listar_usuarios.php"),
    );

    final data = jsonDecode(response.body);

    if (data is List) {
      usuarios = data;
      filtrados = data;
    } else {
      usuarios = [];
      filtrados = [];
    }
  }

  Future<void> cargarRoles() async {
    final response = await http.get(
      Uri.parse("${ApiConfig.baseUrl}/usuarios/datos_formulario.php"),
    );

    final data = jsonDecode(response.body);

    if (data["success"] == true) {
      roles = data["roles"];
    }
  }

  void buscar() {
    final texto = buscarController.text.toLowerCase();

    setState(() {
      filtrados = usuarios.where((u) {
        return u["username"].toString().toLowerCase().contains(texto) ||
            "${u["nombres"] ?? ""} ${u["apellidoPaterno"] ?? ""}"
                .toLowerCase()
                .contains(texto) ||
            u["rol"].toString().toLowerCase().contains(texto);
      }).toList();
    });
  }

  void limpiar() {
    buscarController.clear();
    setState(() => filtrados = usuarios);
  }

  void limpiarFormulario() {
    idUsuarioEditando = null;
    idPersonaEditando = null;
    idRolSeleccionado = null;
    usernameController.clear();
    passwordController.clear();
  }

  Future<void> editarUsuario() async {
    if (idUsuarioEditando == null || usernameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Ingrese el nombre de usuario")),
      );
      return;
    }

    final response = await http.post(
      Uri.parse("${ApiConfig.baseUrl}/usuarios/editar_usuario.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "idUsuario": idUsuarioEditando,
        "idPersona": idPersonaEditando,
        "username": usernameController.text.trim(),
        "password": passwordController.text.trim(),
        "idRol": idRolSeleccionado,
      }),
    );

    final data = jsonDecode(response.body);

    if (data["success"] == true) {
      Navigator.pop(context);
      limpiarFormulario();
      await cargarTodo();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(data["error"] ?? "No se pudo editar")),
      );
    }
  }

  Future<void> eliminar(int idUsuario) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Eliminar usuario"),
        content: const Text("¿Está segura que desea eliminar este usuario?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancelar"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Eliminar"),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    final response = await http.post(
      Uri.parse("${ApiConfig.baseUrl}/usuarios/eliminar_usuario.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"idUsuario": idUsuario}),
    );

    final data = jsonDecode(response.body);

    if (data["success"] == true) {
      await cargarTodo();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(data["error"] ?? "No se pudo eliminar")),
      );
    }
  }

  void modalEditar(Map u) {
    limpiarFormulario();

    idUsuarioEditando = int.parse(u["idUsuario"].toString());
    idPersonaEditando = u["idPersona"] == null
        ? null
        : int.tryParse(u["idPersona"].toString());

    idRolSeleccionado = u["idRol"] == null
        ? null
        : int.tryParse(u["idRol"].toString());

    usernameController.text = u["username"].toString();

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (contextDialog, setStateDialog) {
          return AlertDialog(
            title: const Text("Editar Usuario"),
            content: SizedBox(
              width: 430,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    TextField(
                      controller: usernameController,
                      decoration: const InputDecoration(
                        labelText: "Usuario",
                      ),
                    ),
                    TextField(
                      controller: passwordController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: "Nueva contraseña opcional",
                      ),
                    ),
                    DropdownButtonFormField<int>(
                      value: idRolSeleccionado,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: "Rol",
                      ),
                      items: roles.map<DropdownMenuItem<int>>((r) {
                        return DropdownMenuItem(
                          value: int.parse(r["idRol"].toString()),
                          child: Text(r["nombre"].toString()),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setStateDialog(() {
                          idRolSeleccionado = value;
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(contextDialog),
                child: const Text("Cancelar"),
              ),
              ElevatedButton(
                onPressed: editarUsuario,
                child: const Text("Actualizar"),
              ),
            ],
          );
        },
      ),
    );
  }

  void modalDetalle(Map u) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Detalle del Usuario"),
        content: SizedBox(
          width: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircleAvatar(
                radius: 38,
                backgroundColor: Color(0xffdbeafe),
                child: Icon(Icons.person, size: 42, color: Colors.blue),
              ),
              const SizedBox(height: 16),
              detalleItem("Usuario", u["username"].toString()),
              detalleItem(
                "Persona",
                "${u["nombres"] ?? ""} ${u["apellidoPaterno"] ?? ""} ${u["apellidoMaterno"] ?? ""}",
              ),
              detalleItem(
                "CI",
                u["documentoIdentidad"]?.toString() ?? "No registrado",
              ),
              detalleItem(
                "Teléfono",
                u["telefono"]?.toString() ?? "No registrado",
              ),
              detalleItem(
                "Correo",
                u["correo"]?.toString() ?? "No registrado",
              ),
              detalleItem(
                "Rol",
                u["rol"]?.toString() ?? "Sin rol",
              ),
              detalleItem(
                "ID Usuario",
                u["idUsuario"].toString(),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cerrar"),
          ),
        ],
      ),
    );
  }

  Widget detalleItem(String titulo, String valor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 115,
            child: Text(
              "$titulo:",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(valor)),
        ],
      ),
    );
  }

  Widget chipRol(String rol) {
    Color color = Colors.blue;

    if (rol.toLowerCase().contains("admin")) color = Colors.purple;
    if (rol.toLowerCase().contains("mecan")) color = Colors.orange;
    if (rol.toLowerCase().contains("cliente")) color = Colors.green;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        rol.isEmpty ? "Sin rol" : rol,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget tarjetaResumen(
    String titulo,
    String valor,
    IconData icono,
    Color color,
  ) {
    return Expanded(
      child: Container(
        height: 105,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xffdbe3ef)),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(0.15),
              child: Icon(icono, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                "$titulo\n$valor",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget tablaUsuarios() {
    return DataTable(
      columnSpacing: 32,
      columns: const [
        DataColumn(label: Text("Usuario")),
        DataColumn(label: Text("Persona")),
        DataColumn(label: Text("Rol")),
        DataColumn(label: Text("Acciones")),
      ],
      rows: filtrados.map((u) {
        return DataRow(
          cells: [
            DataCell(
              Text(
                u["username"].toString(),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataCell(
              SizedBox(
                width: 210,
                child: Text(
                  "${u["nombres"] ?? ""} ${u["apellidoPaterno"] ?? ""}",
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            DataCell(chipRol(u["rol"]?.toString() ?? "Sin rol")),
            DataCell(
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: "Ver detalle",
                    icon: const Icon(Icons.visibility, color: Colors.blue),
                    onPressed: () => modalDetalle(u),
                  ),
                  IconButton(
                    tooltip: "Editar",
                    icon: const Icon(Icons.edit, color: Colors.orange),
                    onPressed: () => modalEditar(u),
                  ),
                  IconButton(
                    tooltip: "Eliminar",
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      eliminar(
                        int.parse(u["idUsuario"].toString()),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xfff1f5f9),
      child: loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(28, 8, 28, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Gestión de Usuarios",
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 18),

                  Row(
                    children: [
                      tarjetaResumen(
                        "Usuarios registrados",
                        usuarios.length.toString(),
                        Icons.people,
                        Colors.blue,
                      ),
                      const SizedBox(width: 14),
                      tarjetaResumen(
                        "Resultado búsqueda",
                        filtrados.length.toString(),
                        Icons.search,
                        Colors.green,
                      ),
                      const SizedBox(width: 14),
                      tarjetaResumen(
                        "Control de acceso",
                        "Activo",
                        Icons.lock,
                        Colors.orange,
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: buscarController,
                            decoration: const InputDecoration(
                              labelText: "Buscar usuario, persona o rol",
                              prefixIcon: Icon(Icons.search),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: buscar,
                          child: const Text("Buscar"),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton(
                          onPressed: limpiar,
                          child: const Text("Limpiar"),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: filtrados.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.all(40),
                            child: Center(
                              child: Text("No hay usuarios registrados"),
                            ),
                          )
                        : SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: tablaUsuarios(),
                          ),
                  ),
                ],
              ),
            ),
    );
  }
}