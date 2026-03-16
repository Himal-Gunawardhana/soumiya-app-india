import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RehabX Motor Control',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const RehabXHome(),
    );
  }
}

class RehabXHome extends StatefulWidget {
  const RehabXHome({super.key});

  @override
  State<RehabXHome> createState() => _RehabXHomeState();
}

class _RehabXHomeState extends State<RehabXHome> {
  late DatabaseReference _motorRef;
  String _currentState = 'stopped';
  int _speed = 20;
  bool _isLoading = true;
  bool _upPressed = false;
  bool _downPressed = false;

  @override
  void initState() {
    super.initState();
    _initializeFirebase();
  }

  void _initializeFirebase() {
    try {
      _motorRef = FirebaseDatabase.instance.ref('motor');
      
      // Listen to changes in Firebase
      _motorRef.onValue.listen((event) {
        if (event.snapshot.exists) {
          final data = event.snapshot.value as Map;
          setState(() {
            _currentState = data['state'] ?? 'stopped';
            _speed = data['speed'] ?? 20;
            _isLoading = false;
          });
          print('Firebase updated: state=$_currentState, speed=$_speed');
        }
      }, onError: (error) {
        print('Firebase error: $error');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Firebase Error: $error')),
        );
        setState(() => _isLoading = false);
      });
    } catch (e) {
      print('Error initializing Firebase: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error initializing Firebase: $e')),
      );
      setState(() => _isLoading = false);
    }
  }

  Future<void> _updateMotorState(String state) async {
    try {
      print('===== UPDATING STATE TO: $state =====');
      final result = await _motorRef.update({'state': state});
      print('State update successful');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('State changed to: $state'),
          duration: const Duration(milliseconds: 500),
        ),
      );
    } catch (e) {
      print('ERROR updating state: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating state: $e')),
      );
    }
  }

  Future<void> _updateMotorSpeed(int speed) async {
    try {
      print('Updating speed to: $speed');
      await _motorRef.update({'speed': speed});
      print('Speed update successful');
    } catch (e) {
      print('Error updating speed: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating speed: $e')),
      );
    }
  }

  void _handleUpButtonDown() {
    print('UP BUTTON DOWN - Setting state to clockwise');
    setState(() => _upPressed = true);
    _updateMotorState('clockwise');
  }

  void _handleUpButtonUp() {
    print('UP BUTTON UP - Setting state to stopped');
    setState(() => _upPressed = false);
    _updateMotorState('stopped');
  }

  void _handleDownButtonDown() {
    print('DOWN BUTTON DOWN - Setting state to anticlockwise');
    setState(() => _downPressed = true);
    _updateMotorState('anticlockwise');
  }

  void _handleDownButtonUp() {
    print('DOWN BUTTON UP - Setting state to stopped');
    setState(() => _downPressed = false);
    _updateMotorState('stopped');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('RehabX Motor Control'),
        centerTitle: true,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Status Card
                    Card(
                      elevation: 4,
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          children: [
                            const Text(
                              'Motor Status',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: _getStateColor(),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                _currentState.toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Speed: $_speed',
                              style: const TextStyle(fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 48),
                    // Speed Control Section
                    Card(
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            const Text(
                              'Speed Control',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                const Text('0'),
                                Expanded(
                                  child: Slider(
                                    value: _speed.toDouble(),
                                    min: 0,
                                    max: 255,
                                    divisions: 255,
                                    label: '$_speed',
                                    onChanged: (value) {
                                      setState(() {
                                        _speed = value.toInt();
                                      });
                                      _updateMotorSpeed(_speed);
                                    },
                                  ),
                                ),
                                const Text('255'),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Current: $_speed',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 48),
                    // Control Instructions
                    const Text(
                      'Press and Hold to Control',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 32),
                    // Up and Down Buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // Up Button (Clockwise)
                        Listener(
                          onPointerDown: (_) {
                            print('UP POINTER DOWN');
                            _handleUpButtonDown();
                          },
                          onPointerUp: (_) {
                            print('UP POINTER UP');
                            _handleUpButtonUp();
                          },
                          onPointerCancel: (_) {
                            print('UP POINTER CANCEL');
                            _handleUpButtonUp();
                          },
                          child: Container(
                            width: 130,
                            height: 130,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _upPressed ? Colors.blue.shade700 : Colors.blue,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.blue.withOpacity(
                                    _upPressed ? 0.6 : 0.3,
                                  ),
                                  blurRadius: _upPressed ? 15 : 8,
                                  spreadRadius: _upPressed ? 4 : 2,
                                ),
                              ],
                            ),
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.arrow_upward,
                                    color: Colors.white,
                                    size: _upPressed ? 60 : 50,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'UP',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: _upPressed ? 20 : 18,
                                    ),
                                  ),
                                  if (_upPressed)
                                    const Padding(
                                      padding: EdgeInsets.only(top: 4),
                                      child: Text(
                                        'CLOCKWISE',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        // Down Button (Anticlockwise)
                        Listener(
                          onPointerDown: (_) {
                            print('DOWN POINTER DOWN');
                            _handleDownButtonDown();
                          },
                          onPointerUp: (_) {
                            print('DOWN POINTER UP');
                            _handleDownButtonUp();
                          },
                          onPointerCancel: (_) {
                            print('DOWN POINTER CANCEL');
                            _handleDownButtonUp();
                          },
                          child: Container(
                            width: 130,
                            height: 130,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _downPressed ? Colors.red.shade700 : Colors.red,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.red.withOpacity(
                                    _downPressed ? 0.6 : 0.3,
                                  ),
                                  blurRadius: _downPressed ? 15 : 8,
                                  spreadRadius: _downPressed ? 4 : 2,
                                ),
                              ],
                            ),
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.arrow_downward,
                                    color: Colors.white,
                                    size: _downPressed ? 60 : 50,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'DOWN',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: _downPressed ? 20 : 18,
                                    ),
                                  ),
                                  if (_downPressed)
                                    const Padding(
                                      padding: EdgeInsets.only(top: 4),
                                      child: Text(
                                        'ANTI-CLOCKWISE',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 48),
                    // Info Box
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Column(
                        children: [
                          Text(
                            '📌 How to Use',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            '• Press & Hold UP = Clockwise\n'
                            '• Press & Hold DOWN = Anticlockwise\n'
                            '• Release = Stopped\n'
                            '• Drag Speed Slider = Control Speed\n\n'
                            '✓ Button press shows dark color when active',
                            style: TextStyle(fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Color _getStateColor() {
    switch (_currentState) {
      case 'clockwise':
        return Colors.blue;
      case 'anticlockwise':
        return Colors.red;
      case 'stopped':
      default:
        return Colors.grey;
    }
  }
}
