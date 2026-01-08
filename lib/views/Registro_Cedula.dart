import 'package:flutter/material.dart';

class RegistroPage extends StatefulWidget {
  const RegistroPage({super.key});

  @override
  State<RegistroPage> createState() => _RegistroPageState();
}

class _RegistroPageState extends State<RegistroPage> {
  final _formKey = GlobalKey<FormState>(); 
  final _cedulaController = TextEditingController();
  final _emailController = TextEditingController();
  final _passController = TextEditingController();

  AutovalidateMode _autoValidate = AutovalidateMode.disabled;

  String? _validarCedulaEcuador(String? cedula) {
    if (cedula == null || cedula.isEmpty) return 'La cédula es obligatoria';
    if (cedula.length != 10) return 'Debe tener 10 dígitos';
    if (int.tryParse(cedula) == null) return 'Solo se permiten números';

    int provincia = int.parse(cedula.substring(0, 2));
    if (provincia < 1 || (provincia > 24 && provincia != 30)) {
      return 'Código de provincia inválido';
    }

    int tercerDigito = int.parse(cedula[2]);
    if (tercerDigito >= 6) return 'Cédula no válida para persona natural';

    List<int> coeficientes = [2, 1, 2, 1, 2, 1, 2, 1, 2];
    int suma = 0;
    for (int i = 0; i < coeficientes.length; i++) {
      int d = int.parse(cedula[i]);
      int p = d * coeficientes[i];
      if (p >= 10) p -= 9;
      suma += p;
    }

    int digitoVerificador = int.parse(cedula[9]);
    int decenaSuperior = ((suma + 9) ~/ 10) * 10;
    int resultado = decenaSuperior - suma;
    if (resultado == 10) resultado = 0;

    if (resultado != digitoVerificador) return 'Cédula inválida';
    
    return null; 
  }

  void _finalizarRegistro() {
    setState(() {
      _autoValidate = AutovalidateMode.always;
    });

    if (_formKey.currentState!.validate()) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Registro Exitoso'),
          content: const Text('Todos los campos son correctos.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Aceptar'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registro Oficial PUCE'),
        backgroundColor: const Color.fromARGB(255, 58, 152, 183),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(25.0),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            autovalidateMode: _autoValidate == AutovalidateMode.disabled 
                ? AutovalidateMode.onUserInteraction 
                : _autoValidate,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Formulario de Inscripción',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 30),

                TextFormField(
                  controller: _cedulaController,
                  keyboardType: TextInputType.number,
                  maxLength: 10,
                  decoration: const InputDecoration(
                    labelText: 'Cédula de Identidad',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.badge),
                  ),
                  validator: _validarCedulaEcuador,
                ),
                const SizedBox(height: 15),

                
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Correo Electrónico',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.email),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Ingrese su correo';
                    }
                    if (!value.contains('@')) {
                      return 'El correo debe contener @';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 15),

                TextFormField(
                  controller: _passController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Contraseña',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.lock),
                    helperText: 'Requisitos: "pucetec", Mayúscula, Número y Símbolo',
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Ingrese contraseña';
                    if (value.contains(' ')) return 'No se permiten espacios';
                    if (!value.contains('pucetec')) return 'Debe contener "pucetec"';
                    if (!RegExp(r'(?=.*[A-Z])').hasMatch(value)) return 'Falta una Mayúscula';
                    if (!RegExp(r'(?=.*[0-9])').hasMatch(value)) return 'Falta un número';
                    if (!RegExp(r'(?=.*[!@#\$&*~])').hasMatch(value)) return 'Falta un símbolo';
                    return null;
                  },
                ),
                const SizedBox(height: 35),

                ElevatedButton(
                  onPressed: _finalizarRegistro,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    backgroundColor: const Color.fromARGB(255, 58, 152, 183),
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('VALIDAR'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
