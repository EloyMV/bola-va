import 'package:flutter/material.dart';

/// Campo compartido por login y registro, configurado mediante parámetros.
class CampoAcceso extends StatelessWidget {
  const CampoAcceso({
    super.key,
    required this.etiqueta,
    required this.icono,
    this.valorInicial = '',
    this.tipoTeclado = TextInputType.text,
    this.esContrasena = false,
    this.controller,
    this.validator,
    this.onFieldSubmitted,
    this.accionTeclado = TextInputAction.next,
  });

  final String etiqueta;
  final IconData icono;
  final String valorInicial;
  final TextInputType tipoTeclado;
  final bool esContrasena;
  final TextEditingController? controller;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onFieldSubmitted;
  final TextInputAction accionTeclado;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      initialValue: controller == null ? valorInicial : null,
      controller: controller,
      validator: validator,
      onFieldSubmitted: onFieldSubmitted,
      decoration: InputDecoration(
        labelText: etiqueta,
        prefixIcon: Icon(icono, size: 20),
        errorMaxLines: 3,
      ),
      style: Theme.of(context).textTheme.bodyMedium
          ?.copyWith(fontSize: 15, fontWeight: FontWeight.w500),
      keyboardType: tipoTeclado,
      obscureText: esContrasena,
      autocorrect: false,
      enableSuggestions: !esContrasena,
      textInputAction: accionTeclado,
    );
  }
}
