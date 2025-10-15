import 'package:flutter/material.dart';

// El widget público permanece sin cambios
class CustomInputField extends StatefulWidget {
  final String labelText;
  final IconData icon;
  final bool isPassword; // Usamos esto para saber si debemos mostrar el 'ojo'
  final TextInputType keyboardType;
  final Color primaryGreen;
  final Color subtleColor;
  final String? Function(String?)? validator;
  final void Function(String?)? onSaved;
  final TextEditingController? controller;
  final TextCapitalization textCapitalization;

  const CustomInputField({
    super.key,
    required this.labelText,
    required this.icon,
    required this.primaryGreen,
    required this.subtleColor,
    this.isPassword = false,
    this.keyboardType = TextInputType.text,
    this.controller,
    this.validator,
    this.onSaved,
    this.textCapitalization = TextCapitalization.none,
  });

  @override
  State<CustomInputField> createState() => _CustomInputFieldState();
}

// El estado interno maneja el interruptor del ojo
class _CustomInputFieldState extends State<CustomInputField> {
  // Estado interno para la visibilidad de la contraseña
  late bool _isObscure;

  @override
  void initState() {
    super.initState();
    // Inicializa _isObscure basándose en si es un campo de contraseña
    _isObscure = widget.isPassword;
  }

  // Función para alternar la visibilidad
  void _toggleVisibility() {
    setState(() {
      _isObscure = !_isObscure;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextFormField(
        controller: widget.controller,

        // 1. Usa la variable de estado interna para ocultar/mostrar
        obscureText: _isObscure,

        // Mantener obscureText para que solo se muestre el ojo cuando el campo está marcado como contraseña
        keyboardType: widget.keyboardType,
        validator: widget.validator,
        onSaved: widget.onSaved,
        style: const TextStyle(color: Colors.black87),

        decoration: InputDecoration(
          labelText: widget.labelText,
          hintText: widget.labelText,
          hintStyle: TextStyle(color: widget.subtleColor),
          labelStyle: TextStyle(color: widget.subtleColor),

          // Ícono de prefijo (izquierdo)
          prefixIcon: Icon(widget.icon, color: widget.primaryGreen),

          // 2. Ícono de sufijo (derecho) y su lógica
          suffixIcon: widget.isPassword
              ? IconButton(
                  icon: Icon(
                    // Cambia el ícono basado en _isObscure
                    _isObscure ? Icons.visibility_off : Icons.visibility,
                    color: widget.subtleColor,
                  ),
                  onPressed:
                      _toggleVisibility, // Llama a la función de alternar
                )
              : null, // No muestra nada si no es una contraseña
          border: OutlineInputBorder(/* ... */),
          enabledBorder: OutlineInputBorder(/* ... */),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.0),
            borderSide: BorderSide(color: widget.primaryGreen, width: 2.0),
          ),
        ),
      ),
    );
  }
}
