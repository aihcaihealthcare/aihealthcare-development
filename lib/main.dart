import 'package:flutter/material.dart';

void main() => runApp(const AIHealthCareApp());

class AIHealthCareApp extends StatelessWidget {
  const AIHealthCareApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'AI Health Care',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xffcf1745)),
      scaffoldBackgroundColor: const Color(0xfff9f8fa),
    ),
    home: const WelcomeScreen(),
  );
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selected = 0;
  final List<BloodRequest> requests = [];
  static const groups = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];

  @override
  Widget build(BuildContext context) {
    final pages = [
      _dashboard(),
      _donors(),
      _emergency(),
      const GuidancePage(),
      const ProfilePage(),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Health Care', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: SafeArea(child: pages[selected]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected,
        onDestinationSelected: (value) => setState(() => selected = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.bloodtype_outlined), label: 'Donors'),
          NavigationDestination(icon: Icon(Icons.emergency_outlined), label: 'Request'),
          NavigationDestination(icon: Icon(Icons.help_outline), label: 'Guide'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _dashboard() => ListView(
    padding: const EdgeInsets.all(18),
    children: [
      const Icon(Icons.volunteer_activism, size: 82, color: Color(0xffcf1745)),
      const SizedBox(height: 12),
      const Text('Every drop counts', textAlign: TextAlign.center,
          style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      const Text('Connect with verified donors and blood banks to help save lives.',
          textAlign: TextAlign.center),
      const SizedBox(height: 22),
      const Card(child: ListTile(
        leading: Icon(Icons.info_outline),
        title: Text('Prototype mode'),
        subtitle: Text('Live donor listings, matching, authentication, and notifications require a configured secure backend. No sample donors are presented as real.'),
      )),
      const SizedBox(height: 12),
      FilledButton.icon(
        onPressed: () => setState(() => selected = 2),
        icon: const Icon(Icons.add_alert),
        label: const Text('Create blood request'),
      ),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        onPressed: () => setState(() => selected = 1),
        icon: const Icon(Icons.search),
        label: const Text('Find donors'),
      ),
      const SizedBox(height: 12),
      Text('Requests in this session: ${requests.length}'),
    ],
  );

  Widget _donors() => const Center(child: Padding(
    padding: EdgeInsets.all(24),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(Icons.location_off_outlined, size: 56),
      SizedBox(height: 18),
      Text('Live donors not connected', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      SizedBox(height: 10),
      Text('Donor matching and maps will appear after Firebase, consent-based location sharing, and verified donor records are configured.',
          textAlign: TextAlign.center),
    ]),
  ));

  Widget _emergency() => ListView(
    padding: const EdgeInsets.all(18),
    children: [
      const Text('Blood request', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
      const Text('This prototype saves requests only while the app is running. It does not alert donors or hospitals.'),
      const SizedBox(height: 14),
      FilledButton.icon(
        onPressed: _showRequestDialog,
        icon: const Icon(Icons.add),
        label: const Text('New request'),
      ),
      ...requests.map((request) => Card(child: ListTile(
        title: Text('${request.group} · ${request.city}'),
        subtitle: Text('${request.hospital}\n${request.note}'),
        isThreeLine: true,
      ))),
    ],
  );

  Future<void> _showRequestDialog() async {
    final city = TextEditingController();
    final hospital = TextEditingController();
    final note = TextEditingController();
    String group = groups.first;
    final key = GlobalKey<FormState>();
    final result = await showDialog<BloodRequest>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('New blood request'),
          content: Form(
            key: key,
            child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
              DropdownButtonFormField<String>(
                initialValue: group,
                decoration: const InputDecoration(labelText: 'Blood group'),
                items: groups.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                onChanged: (value) => setDialogState(() => group = value ?? group),
              ),
              TextFormField(
                controller: city,
                decoration: const InputDecoration(labelText: 'City'),
                validator: (value) => (value == null || value.trim().isEmpty) ? 'Enter city' : null,
              ),
              TextFormField(
                controller: hospital,
                decoration: const InputDecoration(labelText: 'Hospital / blood bank'),
                validator: (value) => (value == null || value.trim().isEmpty) ? 'Enter hospital' : null,
              ),
              TextFormField(controller: note, maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Additional details (optional)')),
            ])),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            FilledButton(onPressed: () {
              if (key.currentState!.validate()) {
                Navigator.pop(context, BloodRequest(group, city.text.trim(), hospital.text.trim(), note.text.trim()));
              }
            }, child: const Text('Save locally')),
          ],
        ),
      ),
    );
    city.dispose();
    hospital.dispose();
    note.dispose();
    if (!mounted || result == null) return;
    setState(() => requests.add(result));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Saved in this session only. No notifications were sent.')),
    );
  }
}

class BloodRequest {
  final String group, city, hospital, note;
  BloodRequest(this.group, this.city, this.hospital, this.note);
}

class GuidancePage extends StatelessWidget {
  const GuidancePage({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: const [
    Text('Donation guidance', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
    SizedBox(height: 16),
    Card(child: ListTile(
      leading: Icon(Icons.local_hospital_outlined),
      title: Text('In an emergency'),
      subtitle: Text('Contact the treating hospital, a licensed blood bank, or local emergency services immediately. This app is not an emergency dispatch service.'),
    )),
    Card(child: ListTile(
      leading: Icon(Icons.verified_user_outlined),
      title: Text('Safe donor matching'),
      subtitle: Text('A qualified clinician or blood bank must determine compatibility using appropriate testing. Do not rely only on an app-listed blood group.'),
    )),
    Card(child: ListTile(
      leading: Icon(Icons.privacy_tip_outlined),
      title: Text('Privacy first'),
      subtitle: Text('Never publicly share patient records, phone numbers, or precise location without appropriate consent.'),
    )),
    Card(child: ListTile(
      leading: Icon(Icons.smart_toy_outlined),
      title: Text('AI assistant'),
      subtitle: Text('AI chat is not enabled in this prototype. Any future assistant must use a protected backend and clearly communicate medical limitations.'),
    )),
  ]);
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context) => const Center(child: Padding(
    padding: EdgeInsets.all(24),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(Icons.account_circle_outlined, size: 68),
      SizedBox(height: 15),
      Text('Account setup pending', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
      SizedBox(height: 10),
      Text('Firebase authentication, health history, donation records, smartwatch syncing, and language preferences need verified service integration.',
          textAlign: TextAlign.center),
    ]),
  ));
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: Padding(padding: const EdgeInsets.all(28),
      child: Column(mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Icon(Icons.bloodtype, size: 100, color: Color(0xffcf1745)),
          const SizedBox(height: 24),
          const Text('AI HEALTH CARE', textAlign: TextAlign.center,
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 28),
          const Text('Save Lives Faster', textAlign: TextAlign.center,
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          const Text('Every drop counts. Connect donors and hospitals.', textAlign: TextAlign.center),
          const SizedBox(height: 32),
          FilledButton(onPressed: () => Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(builder: (_) => const HomeScreen())),
            child: const Text('Explore prototype')),
          const SizedBox(height: 12),
          const Text('Offline preview • No live emergency service', textAlign: TextAlign.center),
        ]))),
  );
}
