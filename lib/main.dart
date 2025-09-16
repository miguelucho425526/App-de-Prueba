// lib/main.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'tasks_page.dart';
import 'fondo_widget.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}): super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Login App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const LoginPage(),
    );
  }
}

// ---------- LOGIN PAGE ----------
class LoginPage extends StatefulWidget {
  const LoginPage({Key? key}): super(key: key);
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  final Map<String, String> _users = {
    "admin": "1234", // usuario por defecto
  };

  void _login() {
    String username = _usernameController.text.trim();
    String password = _passwordController.text.trim();

    if (_users.containsKey(username) && _users[username] == password) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => DashboardPage(username: username)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Usuario o contraseña incorrectos")),
      );
    }
  }

  void _goToRegister() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => RegisterPage(users: _users)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Opcional: hacer AppBar transparente para que el degradado se muestre detrás
      appBar: AppBar(
        title: const Text("Login"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: FondoWidget(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 8),
                const Text("Login", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                const SizedBox(height: 24),
                TextField(controller: _usernameController, decoration: const InputDecoration(labelText: "Usuario")),
                const SizedBox(height: 12),
                TextField(controller: _passwordController, decoration: const InputDecoration(labelText: "Contraseña"), obscureText: true),
                const SizedBox(height: 24),
                ElevatedButton(onPressed: _login, child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  child: Text("Iniciar Sesión"),
                )),
                TextButton(onPressed: _goToRegister, child: const Text("Crear cuenta")),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------- REGISTER PAGE ----------
class RegisterPage extends StatefulWidget {
  final Map<String, String> users;
  const RegisterPage({Key? key, required this.users}): super(key: key);

  @override
  _RegisterPageState createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  void _register() {
    String username = _usernameController.text.trim();
    String password = _passwordController.text.trim();

    if (username.isNotEmpty && password.isNotEmpty) {
      widget.users[username] = password;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Usuario registrado correctamente")),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Completa los campos")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Registro"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: FondoWidget(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Text("Crear cuenta", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                TextField(controller: _usernameController, decoration: const InputDecoration(labelText: "Nuevo usuario")),
                const SizedBox(height: 12),
                TextField(controller: _passwordController, decoration: const InputDecoration(labelText: "Contraseña"), obscureText: true),
                const SizedBox(height: 20),
                ElevatedButton(onPressed: _register, child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  child: Text("Registrar"),
                )),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------- DASHBOARD ----------
class DashboardPage extends StatefulWidget {
  final String username;
  const DashboardPage({Key? key, required this.username}): super(key: key);

  @override
  _DashboardPageState createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _selectedIndex = 0;
  late List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      HomePage(username: widget.username),
      const TasksPage(), // TasksPage proviene de tasks_page.dart
    ];
  }

  void _onItemTapped(int index) => setState(() => _selectedIndex = index);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Bienvenido ${widget.username}"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: FondoWidget(child: _pages[_selectedIndex]),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Perfil"),
          BottomNavigationBarItem(icon: Icon(Icons.task), label: "Tareas"),
        ],
      ),
    );
  }
}

// ---------- HOME (PERFIL) ----------
class HomePage extends StatefulWidget {
  final String username;
  const HomePage({Key? key, required this.username}): super(key: key);

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String name = "Nombre Apellido";
  String email = "correo@ejemplo.com";
  String bio = "Escribe una breve biografía aquí";

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      name = prefs.getString("name") ?? name;
      email = prefs.getString("email") ?? email;
      bio = prefs.getString("bio") ?? bio;
    });
  }

  Future<void> _saveProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("name", name);
    await prefs.setString("email", email);
    await prefs.setString("bio", bio);
  }

  void _editField(String field, String currentValue, Function(String) onSave) {
    TextEditingController controller = TextEditingController(text: currentValue);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Editar $field"),
        content: TextField(controller: controller),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancelar")),
          TextButton(
            onPressed: () {
              onSave(controller.text);
              _saveProfile();
              Navigator.pop(context);
            },
            child: const Text("Guardar"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // NOTA: HomePage se muestra dentro del FondoWidget (desde DashboardPage)
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const CircleAvatar(radius: 50, child: Icon(Icons.person, size: 50)),
          const SizedBox(height: 20),
          Card(
            child: ListTile(
              title: const Text("Nombre"),
              subtitle: Text(name),
              trailing: IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => _editField("nombre", name, (value) => setState(() => name = value)),
              ),
            ),
          ),
          Card(
            child: ListTile(
              title: const Text("Correo"),
              subtitle: Text(email),
              trailing: IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => _editField("correo", email, (value) => setState(() => email = value)),
              ),
            ),
          ),
          Card(
            child: ListTile(
              title: const Text("Biografía"),
              subtitle: Text(bio),
              trailing: IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => _editField("biografía", bio, (value) => setState(() => bio = value)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
