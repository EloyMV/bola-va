import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/aplicacion_scope.dart';
import '../../core/destinos_app.dart';
import '../../core/theme/app_espaciado.dart';
import '../../core/ui/proteccion_formulario.dart';
import '../view_models/registro_view_model.dart';
import 'campo_acceso.dart';
import 'login_screen.dart';
import 'pagina_acceso.dart';

class RegistroScreen extends StatefulWidget {
  const RegistroScreen({super.key, this.contenido});

  final Widget? contenido;

  @override
  State<RegistroScreen> createState() => _RegistroScreenState();
}

class _RegistroScreenState extends State<RegistroScreen> {
  RegistroViewModel? _viewModel;
  GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _nombreUsuarioController = TextEditingController();
  final _correoController = TextEditingController();
  final _contrasenaController = TextEditingController();
  bool _sincronizando = false;
  bool _intentoRegistro = false;
  bool _salidaAutorizada = false;

  RegistroViewModel get vm => _viewModel!;

  @override
  void initState() {
    super.initState();
    _nombreController.addListener(_actualizarNombre);
    _nombreUsuarioController.addListener(_actualizarNombreUsuario);
    _correoController.addListener(_actualizarCorreo);
    _contrasenaController.addListener(_actualizarContrasena);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _viewModel ??= AplicacionScope.of(context).crearRegistro();
  }

  void _actualizarNombre() {
    if (!_sincronizando && _nombreController.text != vm.nombre) {
      vm.cambiarNombre(_nombreController.text);
    }
  }

  void _actualizarNombreUsuario() {
    if (!_sincronizando && _nombreUsuarioController.text != vm.nombreUsuario) {
      vm.cambiarNombreUsuario(_nombreUsuarioController.text);
    }
  }

  void _actualizarCorreo() {
    if (!_sincronizando && _correoController.text != vm.correo) {
      vm.cambiarCorreo(_correoController.text);
    }
  }

  void _actualizarContrasena() {
    if (!_sincronizando && _contrasenaController.text != vm.contrasena) {
      vm.cambiarContrasena(_contrasenaController.text);
    }
  }

  Future<void> _registrar() async {
    setState(() => _intentoRegistro = true);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final usuario = vm.registrar();
    if (usuario == null) return;
    setState(() => _salidaAutorizada = true);
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      if (router.canPop()) {
        router.pop(usuario);
      } else {
        router.go(_rutaAcceso(), extra: usuario);
      }
      return;
    }
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop(usuario);
    } else {
      navigator.pushReplacement<void, void>(
        MaterialPageRoute<void>(
          settings: const RouteSettings(name: '/acceso'),
          builder: (_) => LoginScreen(usuarioCreado: usuario),
        ),
      );
    }
  }

  String _rutaAcceso() {
    final destino = GoRouterState.of(context).uri.queryParameters['from'];
    return Uri(
      path: DestinosApp.acceso,
      queryParameters: destino == null ? null : {'from': destino},
    ).toString();
  }

  void _abrirAccesoSinRuta() {
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      router.go(_rutaAcceso());
      return;
    }
    Navigator.of(context).pushReplacement<void, void>(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: '/acceso'),
        builder: (_) => const LoginScreen(),
      ),
    );
  }

  Future<void> _volver() async {
    if (!await confirmarSalidaFormulario(
      context,
      tieneCambios: vm.tieneCambios,
    )) {
      return;
    }
    if (!mounted) return;
    setState(() => _salidaAutorizada = true);
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      if (router.canPop()) {
        router.pop();
      } else {
        _abrirAccesoSinRuta();
      }
      return;
    }
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      _abrirAccesoSinRuta();
    }
  }

  Future<void> _limpiar() async {
    if (vm.tieneCambios && !await confirmarLimpieza(context)) return;
    if (!mounted) return;
    _sincronizando = true;
    _nombreController.clear();
    _nombreUsuarioController.clear();
    _correoController.clear();
    _contrasenaController.clear();
    vm.limpiar();
    _sincronizando = false;
    setState(() {
      _intentoRegistro = false;
      _formKey = GlobalKey<FormState>();
    });
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _nombreUsuarioController.dispose();
    _correoController.dispose();
    _contrasenaController.dispose();
    _viewModel?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: vm,
    builder: (context, child) => ProteccionFormulario(
      tieneCambios: () => vm.tieneCambios,
      protegerAtras: !_salidaAutorizada,
      alVolverSinRuta: _abrirAccesoSinRuta,
      child: PaginaAcceso(
        titulo: 'Crear cuenta',
        cabecera: 'Bola Va',
        mensaje: 'Nos vemos en la pista.',
        child: widget.contenido ?? _formulario(context),
      ),
    ),
  );

  Widget _formulario(BuildContext context) => Form(
    key: _formKey,
    autovalidateMode: _intentoRegistro
        ? AutovalidateMode.onUserInteraction
        : AutovalidateMode.disabled,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CampoAcceso(
          etiqueta: 'Nombre y apellidos',
          icono: Icons.person_outline,
          controller: _nombreController,
          validator: vm.validarNombre,
          tipoTeclado: TextInputType.name,
        ),
        const SizedBox(height: AppEspaciado.md),
        CampoAcceso(
          etiqueta: 'Nombre de usuario',
          icono: Icons.alternate_email,
          controller: _nombreUsuarioController,
          validator: vm.validarNombreUsuario,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          ayuda: vm.nombreUsuarioDisponible
              ? 'Nombre de usuario disponible'
              : 'De 3 a 20 letras, números, puntos o guiones bajos',
          iconoFinal: vm.nombreUsuarioDisponible
              ? Icon(
                  Icons.check_circle_outline,
                  color: Theme.of(context).colorScheme.primary,
                )
              : null,
        ),
        const SizedBox(height: AppEspaciado.md),
        CampoAcceso(
          etiqueta: 'Correo electrónico',
          icono: Icons.mail_outline,
          controller: _correoController,
          validator: vm.validarCorreo,
          tipoTeclado: TextInputType.emailAddress,
        ),
        const SizedBox(height: AppEspaciado.md),
        CampoAcceso(
          etiqueta: 'Contraseña',
          icono: Icons.lock_outline,
          controller: _contrasenaController,
          validator: vm.validarContrasena,
          esContrasena: true,
          ayuda: 'Al menos 6 caracteres',
          accionTeclado: TextInputAction.done,
          onFieldSubmitted: (_) => _registrar(),
        ),
        const SizedBox(height: AppEspaciado.sm),
        FormField<bool>(
          initialValue: vm.condiciones,
          validator: vm.validarCondiciones,
          builder: (campo) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Material(
                type: MaterialType.transparency,
                child: CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: const Text('Acepto las condiciones de uso'),
                  value: vm.condiciones,
                  onChanged: vm.enviando
                      ? null
                      : (valor) {
                          campo.didChange(valor ?? false);
                          vm.cambiarCondiciones(valor ?? false);
                        },
                ),
              ),
              if (campo.errorText != null)
                Text(
                  campo.errorText!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
            ],
          ),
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
        FilledButton(
          onPressed: vm.enviando ? null : _registrar,
          child: const Text('Crear cuenta'),
        ),
        const SizedBox(height: AppEspaciado.sm),
        OutlinedButton.icon(
          onPressed: vm.enviando ? null : _limpiar,
          icon: const Icon(Icons.restart_alt),
          label: const Text('Limpiar'),
        ),
        const SizedBox(height: AppEspaciado.md),
        TextButton(
          onPressed: _volver,
          child: const Text('Volver al inicio de sesión'),
        ),
      ],
    ),
  );
}
