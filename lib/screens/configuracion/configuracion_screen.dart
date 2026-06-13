import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';

class ConfiguracionScreen extends StatefulWidget {
  const ConfiguracionScreen({super.key});

  @override
  State<ConfiguracionScreen> createState() => _ConfiguracionScreenState();
}

class _ConfiguracionScreenState extends State<ConfiguracionScreen> {
  bool loading = true;
  bool guardando = false;

  int? idConfiguracion;

  final nombreTallerController = TextEditingController();
  final nitController = TextEditingController();
  final telefonoController = TextEditingController();
  final correoController = TextEditingController();
  final direccionController = TextEditingController();
  final ciudadController = TextEditingController();
  final horarioController = TextEditingController();
  final monedaController = TextEditingController();
  final impuestoController = TextEditingController();
  final mensajeReciboController = TextEditingController();

  @override
  void initState() {
    super.initState();
    cargarConfiguracion();
  }

  Future<void> cargarConfiguracion() async {
    setState(() => loading = true);

    final response = await http.get(
      Uri.parse("${ApiConfig.baseUrl}/configuracion/obtener_configuracion.php"),
    );

    final data = jsonDecode(response.body);

    if (data["success"] == true && data["configuracion"] != null) {
      final c = data["configuracion"];

      idConfiguracion = int.parse(c["idConfiguracion"].toString());
      nombreTallerController.text = c["nombreTaller"]?.toString() ?? "";
      nitController.text = c["nit"]?.toString() ?? "";
      telefonoController.text = c["telefono"]?.toString() ?? "";
      correoController.text = c["correo"]?.toString() ?? "";
      direccionController.text = c["direccion"]?.toString() ?? "";
      ciudadController.text = c["ciudad"]?.toString() ?? "";
      horarioController.text = c["horarioAtencion"]?.toString() ?? "";
      monedaController.text = c["moneda"]?.toString() ?? "Bs.";
      impuestoController.text = c["impuestoPorcentaje"]?.toString() ?? "0";
      mensajeReciboController.text = c["mensajeRecibo"]?.toString() ?? "";
    }

    setState(() => loading = false);
  }

  Future<void> guardarConfiguracion() async {
    if (idConfiguracion == null) return;

    if (nombreTallerController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("El nombre del taller es obligatorio")),
      );
      return;
    }

    setState(() => guardando = true);

    final response = await http.post(
      Uri.parse("${ApiConfig.baseUrl}/configuracion/guardar_configuracion.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "idConfiguracion": idConfiguracion,
        "nombreTaller": nombreTallerController.text.trim(),
        "nit": nitController.text.trim(),
        "telefono": telefonoController.text.trim(),
        "correo": correoController.text.trim(),
        "direccion": direccionController.text.trim(),
        "ciudad": ciudadController.text.trim(),
        "horarioAtencion": horarioController.text.trim(),
        "moneda": monedaController.text.trim(),
        "impuestoPorcentaje":
            double.tryParse(impuestoController.text.trim()) ?? 0,
        "mensajeRecibo": mensajeReciboController.text.trim(),
      }),
    );

    final data = jsonDecode(response.body);

    setState(() => guardando = false);

    if (data["success"] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Configuración guardada correctamente")),
      );
      await cargarConfiguracion();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(data["error"] ?? "No se pudo guardar")),
      );
    }
  }

  Widget campo({
    required String label,
    required TextEditingController controller,
    IconData? icon,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: icon == null ? null : Icon(icon),
        border: const OutlineInputBorder(),
      ),
    );
  }

  Widget tarjeta({
    required String titulo,
    required IconData icono,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xffdbe3ef)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: Colors.orange.withOpacity(0.15),
                child: Icon(icono, color: Colors.orange),
              ),
              const SizedBox(width: 12),
              Text(
                titulo,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const Divider(height: 30),
          ...children,
        ],
      ),
    );
  }

  Widget vistaPrevia() {
    return tarjeta(
      titulo: "Vista previa del recibo",
      icono: Icons.receipt_long,
      children: [
        Text(
          nombreTallerController.text.isEmpty
              ? "Nombre del taller"
              : nombreTallerController.text,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text("NIT: ${nitController.text}"),
        Text("Teléfono: ${telefonoController.text}"),
        Text("Dirección: ${direccionController.text}"),
        Text("Ciudad: ${ciudadController.text}"),
        const Divider(height: 30),
        Text("Moneda: ${monedaController.text}"),
        Text("Impuesto: ${impuestoController.text}%"),
        const SizedBox(height: 12),
        Text(
          mensajeReciboController.text.isEmpty
              ? "Mensaje para recibos..."
              : mensajeReciboController.text,
          style: const TextStyle(fontStyle: FontStyle.italic),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xfff1f5f9),
      child: loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(28, 0, 28, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),

                  Row(
                    children: [
                      const Text(
                        "Configuración del Sistema",
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      ElevatedButton.icon(
                        onPressed: guardando ? null : guardarConfiguracion,
                        icon: guardando
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.save),
                        label: Text(guardando ? "Guardando..." : "Guardar"),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  LayoutBuilder(
                    builder: (context, constraints) {
                      final ancho = constraints.maxWidth;
                      final dobleColumna = ancho > 950;

                      final formulario = Column(
                        children: [
                          tarjeta(
                            titulo: "Datos del taller",
                            icono: Icons.store,
                            children: [
                              campo(
                                label: "Nombre del taller",
                                controller: nombreTallerController,
                                icon: Icons.business,
                              ),
                              const SizedBox(height: 14),
                              campo(
                                label: "NIT",
                                controller: nitController,
                                icon: Icons.badge,
                              ),
                              const SizedBox(height: 14),
                              campo(
                                label: "Teléfono",
                                controller: telefonoController,
                                icon: Icons.phone,
                              ),
                              const SizedBox(height: 14),
                              campo(
                                label: "Correo",
                                controller: correoController,
                                icon: Icons.email,
                              ),
                            ],
                          ),

                          const SizedBox(height: 18),

                          tarjeta(
                            titulo: "Ubicación y atención",
                            icono: Icons.location_on,
                            children: [
                              campo(
                                label: "Dirección",
                                controller: direccionController,
                                icon: Icons.map,
                              ),
                              const SizedBox(height: 14),
                              campo(
                                label: "Ciudad",
                                controller: ciudadController,
                                icon: Icons.location_city,
                              ),
                              const SizedBox(height: 14),
                              campo(
                                label: "Horario de atención",
                                controller: horarioController,
                                icon: Icons.schedule,
                              ),
                            ],
                          ),

                          const SizedBox(height: 18),

                          tarjeta(
                            titulo: "Parámetros de cobro",
                            icono: Icons.payments,
                            children: [
                              campo(
                                label: "Moneda",
                                controller: monedaController,
                                icon: Icons.attach_money,
                              ),
                              const SizedBox(height: 14),
                              campo(
                                label: "Impuesto (%)",
                                controller: impuestoController,
                                icon: Icons.percent,
                                keyboardType: TextInputType.number,
                              ),
                              const SizedBox(height: 14),
                              campo(
                                label: "Mensaje en recibos",
                                controller: mensajeReciboController,
                                icon: Icons.message,
                                maxLines: 3,
                              ),
                            ],
                          ),
                        ],
                      );

                      if (dobleColumna) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 2, child: formulario),
                            const SizedBox(width: 20),
                            Expanded(child: vistaPrevia()),
                          ],
                        );
                      }

                      return Column(
                        children: [
                          formulario,
                          const SizedBox(height: 18),
                          vistaPrevia(),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
    );
  }
}