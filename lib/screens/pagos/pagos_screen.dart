import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';

class PagosScreen extends StatefulWidget {
  const PagosScreen({super.key});

  @override
  State<PagosScreen> createState() => _PagosScreenState();
}

class _PagosScreenState extends State<PagosScreen> {
  List pagos = [];
  List pagosFiltrados = [];
  List mantenimientos = [];
  List tiposPago = [];

  bool loading = true;
  bool guardando = false;

  int? idMantenimiento;
  int? idTipoPago;

  double totalMantenimiento = 0;
  double totalRepuestos = 0;
  double totalGeneral = 0;
  double totalPagado = 0;
  double saldoPendiente = 0;

  String conceptoPago = "Pago Unico";

  final buscarController = TextEditingController();
  final fechaController = TextEditingController();
  final montoController = TextEditingController();
  final transaccionController = TextEditingController();
  final observacionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fechaController.text = DateTime.now().toString().substring(0, 10);
    cargarTodo();
  }

  Future<void> cargarTodo() async {
    setState(() => loading = true);
    await cargarPagos();
    await cargarDatosFormulario();
    setState(() => loading = false);
  }

  Future<void> cargarPagos() async {
    try {
      final response = await http.get(
        Uri.parse("${ApiConfig.baseUrl}/pagos/listar_pagos.php"),
      );

      final data = jsonDecode(response.body);

      if (data is List) {
        pagos = data;
        pagosFiltrados = data;
      } else {
        pagos = [];
        pagosFiltrados = [];
      }
    } catch (_) {
      pagos = [];
      pagosFiltrados = [];
    }
  }

  Future<void> cargarDatosFormulario() async {
    try {
      final response = await http.get(
        Uri.parse("${ApiConfig.baseUrl}/pagos/datos_formulario.php"),
      );

      final data = jsonDecode(response.body);

      if (data["success"] == true) {
        mantenimientos = data["mantenimientos"];
        tiposPago = data["tiposPago"];
      }
    } catch (_) {
      mantenimientos = [];
      tiposPago = [];
    }
  }

  double convertir(dynamic valor) {
    return double.tryParse(valor?.toString() ?? "0") ?? 0;
  }

  void buscar() {
    final texto = buscarController.text.toLowerCase();

    setState(() {
      pagosFiltrados = pagos.where((p) {
        return p["placa"].toString().toLowerCase().contains(texto) ||
            p["numeroTicket"].toString().toLowerCase().contains(texto) ||
            "${p["nombres"]} ${p["apellidoPaterno"]}".toLowerCase().contains(texto) ||
            p["tipoPago"].toString().toLowerCase().contains(texto);
      }).toList();
    });
  }

  void limpiarBusqueda() {
    buscarController.clear();
    setState(() => pagosFiltrados = pagos);
  }

  void limpiarFormulario() {
    idMantenimiento = null;
    idTipoPago = null;
    conceptoPago = "Pago Unico";
    fechaController.text = DateTime.now().toString().substring(0, 10);
    montoController.clear();
    transaccionController.clear();
    observacionController.clear();

    totalMantenimiento = 0;
    totalRepuestos = 0;
    totalGeneral = 0;
    totalPagado = 0;
    saldoPendiente = 0;
  }

  String obtenerTipoPago() {
    final tipo = tiposPago.firstWhere(
      (t) => int.parse(t["idTipoPago"].toString()) == idTipoPago,
      orElse: () => {},
    );

    return tipo["nombre"]?.toString() ?? "";
  }

  Future<void> guardarPago() async {
    if (guardando) return;

    if (idMantenimiento == null ||
        idTipoPago == null ||
        montoController.text.trim().isEmpty) {
      mensaje("Complete los datos del pago", Colors.orange);
      return;
    }

    final monto = double.tryParse(montoController.text.trim()) ?? 0;

    if (monto <= 0) {
      mensaje("El monto debe ser mayor a 0", Colors.orange);
      return;
    }

    if (monto > saldoPendiente) {
      mensaje("El monto no puede superar el saldo pendiente", Colors.red);
      return;
    }

    final tipoPago = obtenerTipoPago().toLowerCase();

    if (tipoPago == "qr") {
      mostrarModalQR();
    } else {
      await confirmarGuardarPago();
    }
  }

  void mostrarModalQR() {
    bool depositoConfirmado = false;

    showDialog(
      context: context,
      builder: (_) {
        return StatefulBuilder(
          builder: (contextDialog, setStateDialog) {
            return AlertDialog(
              title: const Row(
                children: [
                  Icon(Icons.qr_code_2, color: Colors.purple),
                  SizedBox(width: 10),
                  Text("Pago por QR"),
                ],
              ),
              content: SizedBox(
                width: 430,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "El cliente debe escanear el QR para realizar el pago.",
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 15),
                    Container(
                      height: 250,
                      width: 250,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: const Color(0xffe2e8f0)),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Image.asset(
                        "img/qr.jpeg",
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) {
                          return const Center(
                            child: Text("No se encontró img/qr.jpeg"),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 15),
                    CheckboxListTile(
                      value: depositoConfirmado,
                      title: const Text("Depósito exitoso confirmado"),
                      onChanged: (value) {
                        setStateDialog(() {
                          depositoConfirmado = value ?? false;
                        });
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(contextDialog),
                  child: const Text("Cancelar"),
                ),
                ElevatedButton.icon(
                  onPressed: depositoConfirmado
                      ? () async {
                          Navigator.pop(contextDialog);
                          await confirmarGuardarPago();
                        }
                      : null,
                  icon: const Icon(Icons.check_circle),
                  label: const Text("Confirmar pago"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> confirmarGuardarPago() async {
    setState(() => guardando = true);

    try {
      final response = await http.post(
        Uri.parse("${ApiConfig.baseUrl}/pagos/crear_pago.php"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "fechaPago": fechaController.text.trim(),
          "monto": double.parse(montoController.text.trim()),
          "conceptoPago": conceptoPago,
          "numeroTransaccion": transaccionController.text.trim(),
          "observacion": observacionController.text.trim(),
          "idMantenimiento": idMantenimiento,
          "idTipoPago": idTipoPago,
        }),
      );

      final data = jsonDecode(response.body);

      setState(() => guardando = false);

      if (data["success"] == true) {
        Navigator.pop(context);
        limpiarFormulario();
        await cargarTodo();

        mensaje(
          "Pago registrado. Recibo generado: ${data["numeroRecibo"]}",
          Colors.green,
        );
      } else {
        mensaje(data["error"] ?? "No se pudo guardar el pago", Colors.red);
      }
    } catch (e) {
      setState(() => guardando = false);
      mensaje("Error de conexión: $e", Colors.red);
    }
  }

  void mensaje(String texto, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(texto), backgroundColor: color),
    );
  }

  void modalPago() {
    limpiarFormulario();

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (contextDialog, setStateDialog) {
          return AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.payments, color: Colors.green),
                SizedBox(width: 10),
                Text("Nuevo Pago"),
              ],
            ),
            content: SizedBox(
              width: 620,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    DropdownButtonFormField<int>(
                      value: idMantenimiento,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: "Mantenimiento / Cliente / Vehículo",
                        prefixIcon: Icon(Icons.car_repair),
                      ),
                      items: mantenimientos.map<DropdownMenuItem<int>>((m) {
                        final saldo = convertir(m["saldoPendiente"]);

                        return DropdownMenuItem(
                          value: int.parse(m["idMantenimiento"].toString()),
                          child: Text(
                            "${m["numeroTicket"]} - ${m["placa"]} - ${m["nombres"]} ${m["apellidoPaterno"]} - Saldo Bs. ${saldo.toStringAsFixed(2)}",
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        final seleccionado = mantenimientos.firstWhere(
                          (m) => int.parse(m["idMantenimiento"].toString()) == value,
                        );

                        setStateDialog(() {
                          idMantenimiento = value;
                          totalMantenimiento =
                              convertir(seleccionado["totalMantenimiento"]);
                          totalRepuestos = convertir(seleccionado["totalRepuestos"]);
                          totalGeneral = convertir(seleccionado["totalGeneral"]);
                          totalPagado = convertir(seleccionado["totalPagado"]);
                          saldoPendiente = convertir(seleccionado["saldoPendiente"]);
                          montoController.text = saldoPendiente.toStringAsFixed(2);
                        });
                      },
                    ),
                    const SizedBox(height: 14),
                    if (idMantenimiento != null) resumenCobro(),
                    const SizedBox(height: 12),
                    TextField(
                      controller: fechaController,
                      decoration: const InputDecoration(
                        labelText: "Fecha de pago",
                        prefixIcon: Icon(Icons.calendar_today),
                      ),
                    ),
                    TextField(
                      controller: montoController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: "Monto a pagar",
                        prefixIcon: Icon(Icons.attach_money),
                      ),
                    ),
                    DropdownButtonFormField<int>(
                      value: idTipoPago,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: "Método de pago",
                        prefixIcon: Icon(Icons.payment),
                      ),
                      items: tiposPago.map<DropdownMenuItem<int>>((t) {
                        return DropdownMenuItem(
                          value: int.parse(t["idTipoPago"].toString()),
                          child: Text(t["nombre"].toString()),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setStateDialog(() => idTipoPago = value);
                      },
                    ),
                    DropdownButtonFormField<String>(
                      value: conceptoPago,
                      decoration: const InputDecoration(
                        labelText: "Concepto",
                        prefixIcon: Icon(Icons.receipt_long),
                      ),
                      items: const [
                        DropdownMenuItem(value: "Pago Unico", child: Text("Pago único")),
                        DropdownMenuItem(value: "Adelanto", child: Text("Adelanto")),
                        DropdownMenuItem(value: "Cuota", child: Text("Cuota")),
                        DropdownMenuItem(value: "Saldo", child: Text("Saldo final")),
                      ],
                      onChanged: (value) {
                        setStateDialog(() => conceptoPago = value!);
                      },
                    ),
                    TextField(
                      controller: transaccionController,
                      decoration: const InputDecoration(
                        labelText: "Nro. transacción / referencia",
                        prefixIcon: Icon(Icons.confirmation_number),
                      ),
                    ),
                    TextField(
                      controller: observacionController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: "Observación",
                        prefixIcon: Icon(Icons.note_alt),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: guardando ? null : () => Navigator.pop(contextDialog),
                child: const Text("Cancelar"),
              ),
              ElevatedButton.icon(
                onPressed: guardando ? null : guardarPago,
                icon: guardando
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save),
                label: Text(guardando ? "Guardando..." : "Guardar Pago"),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget resumenCobro() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xfff8fafc),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xffe2e8f0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          filaResumen("Servicio / mano de obra", totalMantenimiento),
          filaResumen("Repuestos incluidos", totalRepuestos),
          const Divider(),
          filaResumen("Total general", totalGeneral, negrita: true),
          filaResumen("Pagado anteriormente", totalPagado),
          filaResumen("Saldo pendiente", saldoPendiente, negrita: true),
        ],
      ),
    );
  }

  Widget filaResumen(String titulo, double valor, {bool negrita = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              titulo,
              style: TextStyle(fontWeight: negrita ? FontWeight.bold : FontWeight.normal),
            ),
          ),
          Text(
            "Bs. ${valor.toStringAsFixed(2)}",
            style: TextStyle(fontWeight: negrita ? FontWeight.bold : FontWeight.normal),
          ),
        ],
      ),
    );
  }

  Widget chipEstado(String estado) {
    Color color = Colors.green;

    if (estado == "Pendiente") color = Colors.orange;
    if (estado == "Rechazado") color = Colors.red;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        estado,
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget tablaPagos() {
    return DataTable(
      columnSpacing: 30,
      columns: const [
        DataColumn(label: Text("Fecha")),
        DataColumn(label: Text("Cliente")),
        DataColumn(label: Text("Placa")),
        DataColumn(label: Text("Monto pagado")),
        DataColumn(label: Text("Método")),
        DataColumn(label: Text("Concepto")),
        DataColumn(label: Text("Estado")),
      ],
      rows: pagosFiltrados.map((p) {
        return DataRow(
          cells: [
            DataCell(Text(p["fechaPago"].toString())),
            DataCell(Text("${p["nombres"]} ${p["apellidoPaterno"]}")),
            DataCell(Text(p["placa"].toString())),
            DataCell(Text("Bs. ${p["monto"]}")),
            DataCell(Text(p["tipoPago"].toString())),
            DataCell(Text(p["conceptoPago"].toString())),
            DataCell(chipEstado(p["estadoPago"].toString())),
          ],
        );
      }).toList(),
    );
  }

  double totalCobrado() {
    double total = 0;

    for (final p in pagos) {
      if (p["estadoPago"].toString() == "Completado") {
        total += convertir(p["monto"]);
      }
    }

    return total;
  }

  double totalPorCobrar() {
    double total = 0;

    for (final m in mantenimientos) {
      total += convertir(m["saldoPendiente"]);
    }

    return total;
  }

  Widget tarjetaResumen(String titulo, String valor, IconData icono, Color color) {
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
                style: const TextStyle(fontWeight: FontWeight.bold, height: 1.4),
              ),
            ),
          ],
        ),
      ),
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
                  Row(
                    children: [
                      const Text(
                        "Gestión de Pagos",
                        style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                      ),
                      const Spacer(),
                      ElevatedButton.icon(
                        onPressed: modalPago,
                        icon: const Icon(Icons.add),
                        label: const Text("Nuevo Pago"),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      tarjetaResumen(
                        "Total cobrado",
                        "Bs. ${totalCobrado().toStringAsFixed(2)}",
                        Icons.payments,
                        Colors.green,
                      ),
                      const SizedBox(width: 14),
                      tarjetaResumen(
                        "Por cobrar",
                        "Bs. ${totalPorCobrar().toStringAsFixed(2)}",
                        Icons.pending_actions,
                        Colors.orange,
                      ),
                      const SizedBox(width: 14),
                      tarjetaResumen(
                        "Pagos registrados",
                        pagos.length.toString(),
                        Icons.receipt_long,
                        Colors.blue,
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
                              labelText: "Buscar por cliente, placa, ticket o método",
                              prefixIcon: Icon(Icons.search),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(onPressed: buscar, child: const Text("Buscar")),
                        const SizedBox(width: 8),
                        OutlinedButton(
                          onPressed: limpiarBusqueda,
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
                    child: pagosFiltrados.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.all(40),
                            child: Center(child: Text("No hay pagos registrados")),
                          )
                        : SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: tablaPagos(),
                          ),
                  ),
                ],
              ),
            ),
    );
  }
}