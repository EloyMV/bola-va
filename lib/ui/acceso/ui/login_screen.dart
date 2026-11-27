import 'package:flutter/material.dart';

import '../../../domain/models/usuario.dart';
import '../../core/aplicacion_scope.dart';
import '../../core/theme/app_espaciado.dart';
import '../../core/ui/navegacion_principal.dart';
import '../../core/ui/proteccion_formulario.dart';
import '../view_models/login_view_model.dart';
import 'campo_acceso.dart';
import 'pagina_acceso.dart';
import 'registro_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.contenido, this.usuarioCreado});

  final Widget? contenido;
  final Usuario? usuarioCreado;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  LoginViewModel? _viewModel;
  GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _correoController = TextEditingController();
  bool _sincronizando = false;
  bool _intentoAcceso = false;

  LoginViewModel get vm => _viewModel!;

  @override
  void initState() {
    super.initState();
    _nombreController.addListener(_actualizarNombre);
    _correoController.addListener(_actualizarCorreo);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_viewModel == null) {
      _viewModel = AplicacionScope.of(context).crearLogin();
      if (widget.usuarioCreado != null) {
        vm.cargarUsuario(widget.usuarioCreado!);
      }
      _sincronizarControles();
    }
  }

  void _actualizarNombre() {
    if (!_sincronizando && _nombreController.text != vm.nombre) {
      vm.cambiarNombre(_nombreController.text);
    }
  }

  void _actualizarCorreo() {
    if (!_sincronizando && _correoController.text != vm.correo) {
      vm.cambiarCorreo(_correoController.text);
    }
  }

  void _sincronizarControles() {
    _sincronizando = true;
    _nombreController.text = vm.nombre;
    _correoController.text = vm.correo;
    _sincronizando = false;
  }

  void _entrar() {
    setState(() => _intentoAcceso = true);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (vm.entrar() != null) completarAcceso(context);
  }

  Future<void> _abrirRegistro() async {
    // El acceso conserva sus campos mientras Registro está encima.
    final usuario = await Navigator.of(context).push<Usuario>(
      MaterialPageRoute<Usuario>(
        settings: const RouteSettings(name: '/registro'),
        builder: (_) => const RegistroScreen(),
      ),
    );
    if (!mounted || usuario == null) return;
    vm.cargarUsuario(usuario);
    _sincronizarControles();
    setState(() {
      _intentoAcceso = false;
      _formKey = GlobalKey<FormState>();
    });
  }

  Future<void> _limpiar() async {
    if (vm.tieneCambios && !await confirmarLimpieza(context)) return;
    if (!mounted) return;
    vm.limpiar();
    _sincronizarControles();
    setState(() {
      _intentoAcceso = false;
      _formKey = GlobalKey<FormState>();
    });
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _correoController.dispose();
    _viewModel?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: vm,
    builder: (context, child) => ProteccionFormulario(
      tieneCambios: () => vm.tieneCambios,
      child: PaginaAcceso(
        titulo: 'Iniciar sesión',
        cabecera: 'Bola Va',
        mensaje: '¡Bienvenido! Tu próxima partida empieza aquí.',
        child: widget.contenido ?? Builder(builder: _formulario),
      ),
    ),
  );

  Widget _formulario(BuildContext context) => Form(
    key: _formKey,
    autovalidateMode: _intentoAcceso
        ? AutovalidateMode.onUserInteraction
        : AutovalidateMode.disabled,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CampoAcceso(
          etiqueta: 'Nombre',
          icono: Icons.person_outline,
          controller: _nombreController,
          validator: vm.validarNombre,
          tipoTeclado: TextInputType.name,
        ),
        const SizedBox(height: AppEspaciado.md),
        CampoAcceso(
          etiqueta: 'Correo electrónico',
          icono: Icons.mail_outline,
          controller: _correoController,
          validator: vm.validarCorreo,
          tipoTeclado: TextInputType.emailAddress,
          accionTeclado: TextInputAction.done,
          onFieldSubmitted: (_) => _entrar(),
        ),
        const SizedBox(height: AppEspaciado.md),
        if (vm.error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppEspaciado.sm),
            child: Text(
              vm.error!,
              semanticsLabel: 'Error: ${vm.error}',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        if (vm.mensaje != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppEspaciado.sm),
            child: Text(vm.mensaje!, semanticsLabel: vm.mensaje),
          ),
        FilledButton(onPressed: _entrar, child: const Text('Entrar')),
        const SizedBox(height: AppEspaciado.sm),
        OutlinedButton.icon(
          onPressed: _limpiar,
          icon: const Icon(Icons.restart_alt),
          label: const Text('Limpiar'),
        ),
        const SizedBox(height: AppEspaciado.md),
        const Text('¿Todavía no tienes cuenta?', textAlign: TextAlign.center),
        TextButton(onPressed: _abrirRegistro, child: const Text('Registrarse')),
        TextButton.icon(
          onPressed: () => explorarEspacios(context),
          icon: const Icon(Icons.sports_tennis_outlined),
          label: const Text('Explorar espacios'),
        ),
      ],
    ),
  );
}
