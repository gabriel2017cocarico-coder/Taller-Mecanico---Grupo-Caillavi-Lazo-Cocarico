import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';

class DashboardAdmin extends StatefulWidget {
  final Map usuario;

  const DashboardAdmin({
    super.key,
    required this.usuario,
  });

  @override
  State<DashboardAdmin> createState() => _DashboardAdminState();
}

class _DashboardAdminState extends State<DashboardAdmin> {
  bool loading = true;
  Map data = {};

  DateTime fechaSeleccionada = DateTime.now();

  @override
  void initState() {
    super.initState();
    cargarDashboard();
  }

  String fechaSql(DateTime fecha) {
    return "${fecha.year.toString().padLeft(4, '0')}-"
        "${fecha.month.toString().padLeft(2, '0')}-"
        "${fecha.day.toString().padLeft(2, '0')}";
  }

  String fechaVista(DateTime fecha) {
    return "${fecha.day.toString().padLeft(2, '0')}/"
        "${fecha.month.toString().padLeft(2, '0')}/"
        "${fecha.year}";
  }

  Future<void> cargarDashboard() async {
    setState(() => loading = true);

    try {
      final response = await http.get(
        Uri.parse(
          "${ApiConfig.baseUrl}/dashboard/admin_dashboard.php?fecha=${fechaSql(fechaSeleccionada)}",
        ),
      );

      final json = jsonDecode(response.body);

      if (json["success"] == true) {
        data = json;
      } else {
        debugPrint("Error dashboard: ${json["error"]}");
      }
    } catch (e) {
      debugPrint("Error dashboard: $e");
    }

    setState(() => loading = false);
  }

  Future<void> seleccionarFecha() async {
    final fecha = await showDatePicker(
      context: context,
      initialDate: fechaSeleccionada,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (fecha != null) {
      setState(() => fechaSeleccionada = fecha);
      await cargarDashboard();
    }
  }

  String dinero(dynamic valor) {
    final n = double.tryParse(valor.toString()) ?? 0;
    return "Bs. ${n.toStringAsFixed(2)}";
  }

  BoxDecoration caja() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.06),
          blurRadius: 14,
          offset: const Offset(0, 6),
        ),
      ],
    );
  }

  Widget tarjetaResumen({
    required String titulo,
    required String valor,
    required IconData icono,
    required Color color,
  }) {
    return Container(
      height: 115,
      padding: const EdgeInsets.all(18),
      decoration: caja(),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: color.withOpacity(0.15),
            child: Icon(icono, color: color, size: 30),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  valor,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  titulo,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget panel({
    required String titulo,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: caja(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Divider(height: 28),
          child,
        ],
      ),
    );
  }

  Widget graficoIngresos() {
    final datos = data["graficoIngresos"] ?? [];

    if (datos.isEmpty) {
      return const SizedBox(
        height: 220,
        child: Center(child: Text("Sin datos de ingresos")),
      );
    }

    double maximo = 1;

    for (final d in datos) {
      final valor = double.tryParse(d["total"].toString()) ?? 0;
      if (valor > maximo) maximo = valor;
    }

    return SizedBox(
      height: 230,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: datos.map<Widget>((d) {
          final valor = double.tryParse(d["total"].toString()) ?? 0;
          final alto = valor == 0 ? 8.0 : (valor / maximo) * 145;

          return Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  valor == 0 ? "0" : valor.toStringAsFixed(0),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  height: alto.clamp(8, 145),
                  width: 34,
                  decoration: BoxDecoration(
                    color: const Color(0xff1e293b),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  d["dia"].toString(),
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  List<Color> coloresTorta = const [
    Color(0xff10b981),
    Color(0xff2563eb),
    Color(0xfff59e0b),
    Color(0xffef4444),
    Color(0xff8b5cf6),
    Color(0xff64748b),
  ];

  Widget graficoEstados() {
    final estados = data["graficoEstados"] ?? [];

    final estadosConDatos = estados.where((e) {
      final total = double.tryParse(e["total"].toString()) ?? 0;
      return total > 0;
    }).toList();

    if (estadosConDatos.isEmpty) {
      return const SizedBox(
        height: 230,
        child: Center(child: Text("Sin estados registrados")),
      );
    }

    double total = 0;

    for (final e in estadosConDatos) {
      total += double.tryParse(e["total"].toString()) ?? 0;
    }

    return Column(
      children: [
        SizedBox(
          height: 165,
          child: CustomPaint(
            painter: TortaPainter(
              datos: estadosConDatos,
              total: total,
              colores: coloresTorta,
            ),
            child: const SizedBox.expand(),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: List.generate(estadosConDatos.length, (i) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 13,
                  height: 13,
                  decoration: BoxDecoration(
                    color: coloresTorta[i % coloresTorta.length],
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  "${estadosConDatos[i]["estado"]} (${estadosConDatos[i]["total"]})",
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            );
          }),
        ),
      ],
    );
  }

  Widget rendimientoMecanicos() {
    final mecanicos = data["mecanicos"] ?? [];

    if (mecanicos.isEmpty) {
      return const SizedBox(
        height: 230,
        child: Center(child: Text("No hay mecánicos registrados")),
      );
    }

    int maximo = 1;

    for (final m in mecanicos) {
      final trabajos = int.tryParse(m["trabajos"].toString()) ?? 0;
      if (trabajos > maximo) maximo = trabajos;
    }

    return Column(
      children: mecanicos.map<Widget>((m) {
        final trabajos = int.tryParse(m["trabajos"].toString()) ?? 0;
        final porcentaje = maximo == 0 ? 0.0 : trabajos / maximo;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 18,
                backgroundColor: Color(0xffffedd5),
                child: Icon(Icons.engineering, color: Colors.orange, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "${m["nombres"]} ${m["apellidoPaterno"]}",
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 5),
                    LinearProgressIndicator(
                      value: porcentaje,
                      minHeight: 8,
                      backgroundColor: const Color(0xffe2e8f0),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                "$trabajos trab.",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget pagosRecientes() {
    final pagos = data["pagos"] ?? [];

    if (pagos.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(25),
        child: Center(child: Text("No hay pagos recientes")),
      );
    }

    return Column(
      children: pagos.map<Widget>((p) {
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: const Color(0xfff8fafc),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              const CircleAvatar(
                backgroundColor: Color(0xffdcfce7),
                child: Icon(Icons.payments, color: Colors.green),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  "${p["nombres"]} ${p["apellidoPaterno"]} - ${p["placa"]}",
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    dinero(p["monto"]),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    p["tipoPago"].toString(),
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget agendaHoy() {
    final agenda = data["agenda"] ?? [];

    if (agenda.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(25),
        child: Center(child: Text("No hay reservas para esta fecha")),
      );
    }

    return Column(
      children: agenda.map<Widget>((a) {
        final fecha = a["fechaReserva"].toString();
        final hora = fecha.length >= 16 ? fecha.substring(11, 16) : fecha;

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: const Color(0xfff8fafc),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 55,
                child: Text(
                  hora,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const Icon(Icons.calendar_month, color: Colors.blue),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  "${a["nombres"]} ${a["apellidoPaterno"]} - ${a["placa"]}",
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              estadoReserva(a["estado"].toString()),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget estadoReserva(String estado) {
    Color color = Colors.blue;

    if (estado == "Pendiente") color = Colors.orange;
    if (estado == "Confirmada") color = Colors.green;
    if (estado == "Cancelada") color = Colors.red;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        estado,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget filtroFecha() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: caja(),
      child: Row(
        children: [
          OutlinedButton.icon(
            onPressed: seleccionarFecha,
            icon: const Icon(Icons.calendar_month),
            label: Text("Fecha: ${fechaVista(fechaSeleccionada)}"),
          ),
          const Spacer(),
          ElevatedButton.icon(
            onPressed: cargarDashboard,
            icon: const Icon(Icons.refresh),
            label: const Text("Actualizar"),
          ),
        ],
      ),
    );
  }

  Widget resumenPrincipal(int columnas) {
    return GridView.count(
      crossAxisCount: columnas,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 3.3,
      children: [
        tarjetaResumen(
          titulo: "Ingresos del día",
          valor: dinero(data["ingresosHoy"] ?? 0),
          icono: Icons.attach_money,
          color: Colors.green,
        ),
        tarjetaResumen(
          titulo: "Ingresos de la semana",
          valor: dinero(data["ingresosSemana"] ?? 0),
          icono: Icons.bar_chart,
          color: Colors.blue,
        ),
        tarjetaResumen(
          titulo: "Ingresos del mes",
          valor: dinero(data["ingresosMes"] ?? 0),
          icono: Icons.trending_up,
          color: Colors.indigo,
        ),
        tarjetaResumen(
          titulo: "Pendiente por cobrar",
          valor: dinero(data["porCobrar"] ?? 0),
          icono: Icons.account_balance_wallet,
          color: Colors.red,
        ),
        tarjetaResumen(
          titulo: "Vehículos en taller",
          valor: "${data["vehiculosTaller"] ?? 0}",
          icono: Icons.directions_car,
          color: Colors.blueGrey,
        ),
        tarjetaResumen(
          titulo: "Mantenimientos activos",
          valor: "${data["mantenimientosActivos"] ?? 0}",
          icono: Icons.build,
          color: Colors.orange,
        ),
        tarjetaResumen(
          titulo: "Reservas pendientes",
          valor: "${data["reservasPendientes"] ?? 0}",
          icono: Icons.calendar_month,
          color: Colors.teal,
        ),
        tarjetaResumen(
          titulo: "Mecánicos activos",
          valor: "${data["mecanicosActivos"] ?? 0}",
          icono: Icons.engineering,
          color: Colors.purple,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final usuario = widget.usuario["username"] ?? "Admin";

    return Container(
      color: const Color(0xffeef3f8),
      child: loading
          ? const Center(child: CircularProgressIndicator())
          : LayoutBuilder(
              builder: (context, constraints) {
                final ancho = constraints.maxWidth;
                final columnasResumen = ancho > 1250
                    ? 4
                    : ancho > 950
                        ? 3
                        : ancho > 650
                            ? 2
                            : 1;

                final usarTresPaneles = ancho > 1100;

                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(26, 18, 26, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            "Panel Administrativo",
                            style: TextStyle(
                              fontSize: 31,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 12,
                            ),
                            decoration: caja(),
                            child: Row(
                              children: [
                                const Icon(Icons.person),
                                const SizedBox(width: 10),
                                Text(usuario.toString()),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      filtroFecha(),

                      const SizedBox(height: 20),

                      resumenPrincipal(columnasResumen),

                      const SizedBox(height: 20),

                      if (usarTresPaneles)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: panel(
                                titulo: "Ingresos semanales",
                                child: graficoIngresos(),
                              ),
                            ),
                            const SizedBox(width: 18),
                            Expanded(
                              child: panel(
                                titulo: "Estados de mantenimiento",
                                child: graficoEstados(),
                              ),
                            ),
                            const SizedBox(width: 18),
                            Expanded(
                              child: panel(
                                titulo: "Rendimiento de mecánicos",
                                child: rendimientoMecanicos(),
                              ),
                            ),
                          ],
                        )
                      else
                        Column(
                          children: [
                            panel(
                              titulo: "Ingresos semanales",
                              child: graficoIngresos(),
                            ),
                            const SizedBox(height: 18),
                            panel(
                              titulo: "Estados de mantenimiento",
                              child: graficoEstados(),
                            ),
                            const SizedBox(height: 18),
                            panel(
                              titulo: "Rendimiento de mecánicos",
                              child: rendimientoMecanicos(),
                            ),
                          ],
                        ),

                      const SizedBox(height: 20),

                      if (ancho > 950)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: panel(
                                titulo: "Últimos pagos",
                                child: pagosRecientes(),
                              ),
                            ),
                            const SizedBox(width: 18),
                            Expanded(
                              child: panel(
                                titulo: "Agenda del día",
                                child: agendaHoy(),
                              ),
                            ),
                          ],
                        )
                      else
                        Column(
                          children: [
                            panel(
                              titulo: "Últimos pagos",
                              child: pagosRecientes(),
                            ),
                            const SizedBox(height: 18),
                            panel(
                              titulo: "Agenda del día",
                              child: agendaHoy(),
                            ),
                          ],
                        ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

class TortaPainter extends CustomPainter {
  final List datos;
  final double total;
  final List<Color> colores;

  TortaPainter({
    required this.datos,
    required this.total,
    required this.colores,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (datos.isEmpty || total <= 0) return;

    final paint = Paint()..style = PaintingStyle.fill;

    final radio = min(size.width, size.height) / 2;
    final centro = Offset(size.width / 2, size.height / 2);
    final rect = Rect.fromCircle(center: centro, radius: radio);

    double inicio = -pi / 2;

    for (int i = 0; i < datos.length; i++) {
      final valor = double.tryParse(datos[i]["total"].toString()) ?? 0;
      final barrido = (valor / total) * 2 * pi;

      paint.color = colores[i % colores.length];

      canvas.drawArc(
        rect,
        inicio,
        barrido,
        true,
        paint,
      );

      inicio += barrido;
    }

    final centroPaint = Paint()..color = Colors.white;
    canvas.drawCircle(centro, radio * 0.48, centroPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}