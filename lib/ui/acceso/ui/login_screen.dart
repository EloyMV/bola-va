import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/models/usuario.dart';
import '../../core/aplicacion_scope.dart';
import '../../core/destinos_app.dart';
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
  final _identificadorController = TextEditingController();
  final _contrasenaController = TextEditingController();
  bool _sincronizando = false;
  bool _intentoAcceso = false;

  LoginViewModel get vm => _viewModel!;

  @override
  void initState() {
    super.initState();
    _identificadorController.addListener(_actualizarIdentificador);
    _contrasenaController.addListener(_actualizarContrasena);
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

  void _actualizarIdentificador() {
    if (!_sincronizando && _identificadorController.text != vm.identificador) {
      vm.cambiarIdentificador(_identificadorController.text);
    }
  }

  void _actualizarContrasena() {
    if (!_sincronizando && _contrasenaController.text != vm.contrasena) {
      vm.cambiarContrasena(_contrasenaController.text);
    }
  }

  void _sincronizarControles() {
    _sincronizando = true;
    _identificadorController.text = vm.identificador;
    _contrasenaController.text = vm.contrasena;
    _sincronizando = false;
  }

  void _entrar() {
    setState(() => _intentoAcceso = true);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (vm.entrar() != null) completarAcceso(context);
  }

  Future<void> _abrirRegistro() async {
    // El acceso conserva sus campos mientras Registro está encima.
    final router = GoRouter.maybeOf(context);
    final Usuario? usuario;
    if (router != null) {
      final destino = GoRouterState.of(context).uri.queryParameters['from'];
      usuario = await router.push<Usuario>(
        Uri(
          path: DestinosApp.registro,
          queryParameters: destino == null ? null : {'from': destino},
        ).toString(),
      );
    } else {
      usuario = await Navigator.of(context).push<Usuario>(
        MaterialPageRoute<Usuario>(
          settings: const RouteSettings(name: '/registro'),
          builder: (_) => const RegistroScreen(),
        ),
      );
    }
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
    _identificadorController.dispose();
    _contrasenaController.dispose();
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
          etiqueta: 'Usuario o correo',
          icono: Icons.person_outline,
          controller: _identificadorController,
          validator: vm.validarIdentificador,
          tipoTeclado: TextInputType.emailAddress,
        ),
        const SizedBox(height: AppEspaciado.md),
        CampoAcceso(
          etiqueta: 'Contraseña',
          icono: Icons.lock_outline,
          controller: _contrasenaController,
          validator: vm.validarContrasena,
          esContrasena: true,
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
