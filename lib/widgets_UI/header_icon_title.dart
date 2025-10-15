import 'package:flutter/material.dart';

class HeaderIconTitle extends StatelessWidget {
  // 1. El título ahora es anulable (String?) y no requerido
  final String? title;
  final IconData icon;
  final Color iconColor;
  final Color circleColor;

  // 2. Parámetros opcionales con valores por defecto
  final double iconSize;
  final double circleRadius;
  final double bottomPadding; // Padding debajo del círculo
  final double titleSpacing; // Nuevo: Espacio debajo del título

  const HeaderIconTitle({
    super.key,
    this.title, // NO es requerido
    required this.icon,
    required this.iconColor,
    required this.circleColor,
    this.iconSize = 50,
    this.circleRadius = 40,
    this.bottomPadding = 24.0,
    this.titleSpacing = 16.0, // Valor por defecto
  });

  @override
  Widget build(BuildContext context) {
    // Usamos una lista de Widgets para incluir el Título condicionalmente
    final List<Widget> childrenList = [
      // 1. Elemento: Círculo con Icono (siempre visible)
      Padding(
        // Aplicamos el padding aquí. Si el título no existe, el padding del
        // círculo actuará como el espaciado principal antes del siguiente widget.
        padding: EdgeInsets.only(bottom: title != null ? 0 : bottomPadding),
        child: CircleAvatar(
          radius: circleRadius,
          backgroundColor: circleColor,
          child: Icon(icon, size: iconSize, color: iconColor),
        ),
      ),
    ];

    // 2. Condición: Si existe el título, lo agregamos a la lista
    if (title != null) {
      childrenList.addAll([
        // Aplicamos el padding inferior del círculo aquí, si el título existe.
        SizedBox(height: bottomPadding),

        Text(
          title!, // Usamos title! porque ya verificamos que no es nulo
          style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold),
        ),

        // Espacio para separar el título del siguiente elemento (opcional)
        SizedBox(height: titleSpacing),
      ]);
    }

    // El padding general debe manejarse fuera de este widget o aquí si se desea.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: childrenList, // Usamos la lista de widgets condicional
    );
  }
}
