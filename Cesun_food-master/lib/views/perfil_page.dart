import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '/pages/load_pages.dart';

class PerfilPage extends StatefulWidget {
  const PerfilPage({Key? key}) : super(key: key);

  @override
  State<PerfilPage> createState() => _PerfilPageState();
}

class _PerfilPageState extends State<PerfilPage> {
  bool enEdicion = false;

  final TextEditingController nombreController =
      TextEditingController(text: 'Usuario Prueba');
  final TextEditingController correoController =
      TextEditingController(text: 'usuario@email.com');
  final TextEditingController telefonoController =
      TextEditingController(text: '644-000-0000');
  final TextEditingController direccionController =
      TextEditingController(text: 'Calle Falsa 123');
  final TextEditingController contrasenaController =
      TextEditingController(text: '12345678');

  bool mostrarContrasena = false;

  File? _imagenPerfil;
  final ImagePicker _picker = ImagePicker();

  Future<void> _seleccionarImagen() async {
    try {
      final XFile? imagen = await _picker.pickImage(source: ImageSource.gallery);
      if (imagen != null) {
        print('Imagen seleccionada: ${imagen.path}');
        setState(() {
          _imagenPerfil = File(imagen.path);
        });
      } else {
        print('No se seleccionó ninguna imagen.');
      }
    } catch (e) {
      print('Error al seleccionar imagen: $e');
    }
  }

  void _guardarOCambiarModo() {
    if (enEdicion) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Perfil actualizado')),
      );
    }
    setState(() {
      enEdicion = !enEdicion;
      if (!enEdicion) {
        mostrarContrasena = false;
      }
    });
  }

  void _confirmarCerrarSesion() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text('¿Estás seguro que deseas cerrar sesión?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoadPages()),
                (route) => false,
              );
            },
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );
  }

  Widget _buildCampo(String label, TextEditingController controller,
      {bool obscureText = false,
      TextInputType keyboardType = TextInputType.text,
      Widget? suffixIcon}) {
    if (!enEdicion) {
      String valor = label == 'Contraseña' ? '********' : controller.text;
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              valor,
              style: const TextStyle(fontSize: 16, color: Colors.black),
            ),
            const Divider(),
          ],
        ),
      );
    } else {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: TextField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
            suffixIcon: suffixIcon,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Perfil'),
        backgroundColor: Colors.deepOrange,
        actions: [
          IconButton(
            icon: Icon(enEdicion ? Icons.save : Icons.edit),
            onPressed: _guardarOCambiarModo,
            tooltip: enEdicion ? 'Guardar' : 'Editar',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            GestureDetector(
              onTap: enEdicion ? _seleccionarImagen : null,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundImage: _imagenPerfil != null
                        ? FileImage(_imagenPerfil!)
                        : const AssetImage('assets/profile.png')
                            as ImageProvider,
                  ),
                  if (enEdicion)
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: Colors.black38,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.camera_alt, color: Colors.white),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _buildCampo('Nombre', nombreController),
            _buildCampo(
              'Correo',
              correoController,
              keyboardType: TextInputType.emailAddress,
            ),
            _buildCampo(
              'Teléfono',
              telefonoController,
              keyboardType: TextInputType.phone,
            ),
            _buildCampo('Dirección', direccionController),
            _buildCampo(
              'Contraseña',
              contrasenaController,
              obscureText: enEdicion ? !mostrarContrasena : false,
              suffixIcon: enEdicion
                  ? IconButton(
                      icon: Icon(
                        mostrarContrasena
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                      onPressed: () {
                        setState(() {
                          mostrarContrasena = !mostrarContrasena;
                        });
                      },
                    )
                  : null,
            ),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: _confirmarCerrarSesion,
              icon: const Icon(Icons.logout),
              label: const Text('Cerrar sesión'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey.shade800,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
