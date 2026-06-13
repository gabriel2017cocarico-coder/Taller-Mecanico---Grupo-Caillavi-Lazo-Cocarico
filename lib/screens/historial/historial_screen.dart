// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import '../../config/api_config.dart';

// class HistorialScreen extends StatefulWidget {

// const HistorialScreen({super.key});

// @override
// State<HistorialScreen> createState() =>
// _HistorialScreenState();

// }

// class _HistorialScreenState
// extends State<HistorialScreen>{

// List historial=[];

// bool loading=true;

// @override
// void initState(){

// super.initState();

// cargar();

// }

// Future cargar() async{

// final response=await http.get(

// Uri.parse(
// "${ApiConfig.baseUrl}/historial/listar_historial.php"
// )

// );

// historial=jsonDecode(
// response.body
// );

// setState(() {
// loading=false;
// });

// }

// @override
// Widget build(BuildContext context){

// return Container(

// padding:
// const EdgeInsets.all(20),

// child: loading

// ?const Center(
// child:
// CircularProgressIndicator()
// )

// :ListView.builder(

// itemCount:
// historial.length,

// itemBuilder:(context,index){

// var h=
// historial[index];

// return Card(

// child: ListTile(

// leading:
// const Icon(
// Icons.history
// ),

// title:
// Text(
// h["accion"]
// ),

// subtitle:
// Text(
// h["descripcion"]
// ),

// trailing:
// Text(
// h["fecha"]
// ),

// ),

// );

// },

// ),

// );

// }

// }
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';

class HistorialScreen extends StatefulWidget {
  const HistorialScreen({super.key});

  @override
  State<HistorialScreen> createState() => _HistorialScreenState();
}

class _HistorialScreenState extends State<HistorialScreen> {
  List historial = [];
  List filtrados = [];
  bool loading = true;

  final buscarController = TextEditingController();

  @override
  void initState() {
    super.initState();
    cargarHistorial();
  }

  Future<void> cargarHistorial() async {
    setState(() => loading = true);

    try {
      final response = await http.get(
        Uri.parse("${ApiConfig.baseUrl}/historial/listar_historial.php"),
      );

      final data = jsonDecode(response.body);

      if (data is List) {
        historial = data;
        filtrados = data;
      } else {
        historial = [];
        filtrados = [];
      }
    } catch (e) {
      historial = [];
      filtrados = [];
    }

    setState(() => loading = false);
  }

  void buscar() {
    final texto = buscarController.text.toLowerCase();

    setState(() {
      filtrados = historial.where((h) {
        return h["accion"].toString().toLowerCase().contains(texto) ||
            h["modulo"].toString().toLowerCase().contains(texto) ||
            h["usuario"].toString().toLowerCase().contains(texto) ||
            h["descripcion"].toString().toLowerCase().contains(texto) ||
            h["fecha"].toString().toLowerCase().contains(texto);
      }).toList();
    });
  }

  void limpiar() {
    buscarController.clear();
    setState(() => filtrados = historial);
  }

  Widget chipAccion(String accion) {
    Color color = Colors.blue;

    if (accion.toLowerCase().contains("crear") ||
        accion.toLowerCase().contains("nuevo")) {
      color = Colors.green;
    }

    if (accion.toLowerCase().contains("editar") ||
        accion.toLowerCase().contains("actualizar")) {
      color = Colors.orange;
    }

    if (accion.toLowerCase().contains("eliminar")) {
      color = Colors.red;
    }

    if (accion.toLowerCase().contains("enviar")) {
      color = Colors.purple;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withOpacity(0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        accion,
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
      ),
    );
  }

  void modalDetalle(Map h) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.history, color: Colors.orange),
            SizedBox(width: 10),
            Text("Detalle del Historial"),
          ],
        ),
        content: SizedBox(
          width: 520,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              detalle("Fecha", h["fecha"]?.toString() ?? ""),
              detalle("Usuario", h["usuario"]?.toString() ?? "Sistema"),
              detalle("Módulo", h["modulo"]?.toString() ?? "Sistema"),
              detalle("Acción", h["accion"]?.toString() ?? ""),
              detalle("Descripción", h["descripcion"]?.toString() ?? ""),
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

  Widget detalle(String titulo, String valor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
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

  Widget tarjeta(String titulo, String valor, IconData icono, Color color) {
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

  Widget tabla() {
    return DataTable(
      columnSpacing: 28,
      columns: const [
        DataColumn(label: Text("Fecha")),
        DataColumn(label: Text("Usuario")),
        DataColumn(label: Text("Módulo")),
        DataColumn(label: Text("Acción")),
        DataColumn(label: Text("Descripción")),
        DataColumn(label: Text("Detalle")),
      ],
      rows: filtrados.map((h) {
        return DataRow(
          cells: [
            DataCell(Text(h["fecha"]?.toString() ?? "")),
            DataCell(Text(h["usuario"]?.toString() ?? "Sistema")),
            DataCell(Text(h["modulo"]?.toString() ?? "Sistema")),
            DataCell(chipAccion(h["accion"]?.toString() ?? "")),
            DataCell(
              SizedBox(
                width: 360,
                child: Text(
                  h["descripcion"]?.toString() ?? "",
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            DataCell(
              IconButton(
                icon: const Icon(Icons.visibility, color: Colors.blue),
                onPressed: () => modalDetalle(h),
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
                  Row(
                    children: [
                      const Text(
                        "Historial del Sistema",
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      ElevatedButton.icon(
                        onPressed: cargarHistorial,
                        icon: const Icon(Icons.refresh),
                        label: const Text("Actualizar"),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      tarjeta(
                        "Movimientos registrados",
                        historial.length.toString(),
                        Icons.history,
                        Colors.orange,
                      ),
                      const SizedBox(width: 14),
                      tarjeta(
                        "Resultado búsqueda",
                        filtrados.length.toString(),
                        Icons.search,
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
                              labelText:
                                  "Buscar por usuario, módulo, acción o descripción",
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
                              child: Text("No hay movimientos registrados"),
                            ),
                          )
                        : SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: tabla(),
                          ),
                  ),
                ],
              ),
            ),
    );
  }
}