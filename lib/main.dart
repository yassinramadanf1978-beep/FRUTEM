import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'core/supabase_config.dart';
import 'data/collection_request_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FrutemBackend.initialize();
  runApp(const FrutemApp());
}

const forest = Color(0xFF073D29);
const deepForest = Color(0xFF062D20);
const gold = Color(0xFFD8BE69);
const cream = Color(0xFFF7F3E9);
const ink = Color(0xFF18352A);

class FrutemApp extends StatelessWidget {
  const FrutemApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FRUTEM',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Arial',
        scaffoldBackgroundColor: cream,
        colorScheme: ColorScheme.fromSeed(seedColor: forest),
        appBarTheme: const AppBarTheme(
          backgroundColor: forest,
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        ),
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: HomePage(),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selected = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const HomeContent(),
      const RequestFormPage(),
      const TrackPage(),
      const AboutPage(),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('FRUTEM', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.2)),
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded),
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AccountPage())),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded),
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('لا توجد إشعارات جديدة')),
            ),
          ),
        ],
      ),
      body: SafeArea(child: pages[selected]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected,
        onDestinationSelected: (value) => setState(() => selected = value),
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFE6EEDC),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.add_box_outlined), label: 'طلب استلام'),
          NavigationDestination(icon: Icon(Icons.track_changes_outlined), label: 'متابعة'),
          NavigationDestination(icon: Icon(Icons.info_outline), label: 'عن المبادرة'),
        ],
      ),
    );
  }
}

class HomeContent extends StatelessWidget {
  const HomeContent({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            gradient: const LinearGradient(colors: [forest, deepForest], begin: Alignment.topRight, end: Alignment.bottomLeft),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [SvgPicture.asset('assets/images/frutem_logo.svg', width: 54, height: 54), const SizedBox(width: 12), const Text('FRUTEM', style: TextStyle(color: gold, fontSize: 25, fontWeight: FontWeight.w900, letterSpacing: 2))]),
              SizedBox(height: 16),
              Text('نحوّل نواة التمر إلى فرصة جديدة', style: TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.bold, height: 1.5)),
              SizedBox(height: 8),
              Text('ساهم معنا في جمع نوى التمر وإعادة الاستفادة منها.', style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.7)),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _ActionCard(
          title: 'اطلب شاحنة لجمع نواة التمر',
          subtitle: 'سجّل الكمية وموقع الاستلام وسنتواصل معك',
          icon: Icons.local_shipping_outlined,
          primary: true,
          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RequestFormPage())),
        ),
        const SizedBox(height: 12),
        _ActionCard(
          title: 'سجّل كمية نواة التمر',
          subtitle: 'للأفراد ومصانع التمور',
          icon: Icons.scale_outlined,
          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RequestFormPage())),
        ),
        const SizedBox(height: 12),
        _ActionCard(
          title: 'تابع طلب الاستلام',
          subtitle: 'اعرف آخر تحديث لحالة طلبك',
          icon: Icons.manage_search_rounded,
          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const TrackPage())),
        ),
        const SizedBox(height: 22),
        const Text('كيف تعمل المبادرة؟', style: TextStyle(color: ink, fontSize: 19, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        const Row(
          children: [
            Expanded(child: _StepCard(number: '١', title: 'سجّل الكمية', icon: Icons.edit_note_rounded)),
            SizedBox(width: 8),
            Expanded(child: _StepCard(number: '٢', title: 'ننسّق الاستلام', icon: Icons.event_available_outlined)),
            SizedBox(width: 8),
            Expanded(child: _StepCard(number: '٣', title: 'تصل الشاحنة', icon: Icons.local_shipping_outlined)),
          ],
        ),
      ],
    );
  }
}

class _ActionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool primary;
  final VoidCallback onTap;
  const _ActionCard({required this.title, required this.subtitle, required this.icon, required this.onTap, this.primary = false});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: primary ? forest : const Color(0xFFECE0C2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(17),
          child: Row(
            children: [
              Icon(icon, size: 30, color: primary ? gold : forest),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: primary ? Colors.white : ink)),
                const SizedBox(height: 5),
                Text(subtitle, style: TextStyle(fontSize: 12, color: primary ? Colors.white70 : ink.withOpacity(.75))),
              ])),
              Icon(Icons.arrow_back_ios_new_rounded, size: 17, color: primary ? Colors.white : forest),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  final String number, title;
  final IconData icon;
  const _StepCard({required this.number, required this.title, required this.icon});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
    child: Column(children: [
      Icon(icon, color: forest, size: 25),
      const SizedBox(height: 7),
      Text(number, style: const TextStyle(color: gold, fontSize: 17, fontWeight: FontWeight.bold)),
      Text(title, textAlign: TextAlign.center, style: const TextStyle(color: ink, fontSize: 11, fontWeight: FontWeight.w600)),
    ]),
  );
}


class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('لوحة إدارة FRUTEM')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: forest,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('مرحبًا بك في إدارة المبادرة', style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold)),
                SizedBox(height: 7),
                Text('نظرة عامة على طلبات جمع نواة التمر', style: TextStyle(color: Colors.white70)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Row(children: [
            Expanded(child: _AdminStat(title: 'الطلبات الجديدة', value: '—', icon: Icons.inbox_outlined)),
            SizedBox(width: 10),
            Expanded(child: _AdminStat(title: 'قيد الاستلام', value: '—', icon: Icons.local_shipping_outlined)),
          ]),
          const SizedBox(height: 10),
          const Row(children: [
            Expanded(child: _AdminStat(title: 'إجمالي الكمية', value: '— كجم', icon: Icons.scale_outlined)),
            SizedBox(width: 10),
            Expanded(child: _AdminStat(title: 'الشاحنات', value: '—', icon: Icons.fire_truck_outlined)),
          ]),
          const SizedBox(height: 20),
          const Text('إدارة الطلبات', style: TextStyle(color: ink, fontSize: 19, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          const _AdminAction(icon: Icons.assignment_outlined, title: 'قائمة طلبات الاستلام', subtitle: 'عرض الطلبات وفرزها حسب الحالة'),
          const _AdminAction(icon: Icons.local_shipping_outlined, title: 'إدارة الشاحنات', subtitle: 'تعيين الشاحنات ومواعيد الاستلام'),
          const _AdminAction(icon: Icons.analytics_outlined, title: 'التقارير والإحصائيات', subtitle: 'متابعة الكميات والمشاركين'),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: const Color(0xFFFFF2D8), borderRadius: BorderRadius.circular(14)),
            child: const Text(
              'هذه واجهة تصميم أولية. الأرقام والعمليات غير متصلة بقاعدة بيانات بعد. قبل إطلاق الإدارة يجب إضافة تسجيل دخول آمن وصلاحيات خاصة.',
              style: TextStyle(color: Color(0xFF76551A), height: 1.5, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminStat extends StatelessWidget {
  final String title, value;
  final IconData icon;
  const _AdminStat({required this.title, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: forest, size: 24),
      const SizedBox(height: 10),
      Text(value, style: const TextStyle(color: forest, fontSize: 20, fontWeight: FontWeight.bold)),
      const SizedBox(height: 4),
      Text(title, style: const TextStyle(color: Colors.black54, fontSize: 12)),
    ]),
  );
}

class _AdminAction extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  const _AdminAction({required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) => Card(
    elevation: 0,
    color: Colors.white,
    margin: const EdgeInsets.only(bottom: 9),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
    child: ListTile(
      leading: Icon(icon, color: forest),
      title: Text(title, style: const TextStyle(color: ink, fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_left_rounded),
    ),
  );
}

class RequestFormPage extends StatefulWidget {
  const RequestFormPage({super.key});
  @override
  State<RequestFormPage> createState() => _RequestFormPageState();
}

class _RequestFormPageState extends State<RequestFormPage> {
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final phone = TextEditingController();
  final city = TextEditingController();
  final address = TextEditingController();
  final quantity = TextEditingController();
  String type = 'فرد';
  bool submitting = false;
  @override
  void dispose() {
    name.dispose(); phone.dispose(); city.dispose(); address.dispose(); quantity.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
    const Text('طلب استلام نواة التمر', style: TextStyle(fontSize: 22, color: ink, fontWeight: FontWeight.bold)),
    const SizedBox(height: 8),
    const Text('أدخل بياناتك والكمية المتوفرة وسنتواصل معك لتنسيق الاستلام.', style: TextStyle(color: Colors.black54, height: 1.6)),
    const SizedBox(height: 18),
    Form(key: formKey, child: Column(children: [
      DropdownButtonFormField<String>(
        value: type,
        decoration: const InputDecoration(labelText: 'نوع مقدم الطلب'),
        items: const [DropdownMenuItem(value: 'فرد', child: Text('فرد')), DropdownMenuItem(value: 'مصنع تمور', child: Text('مصنع تمور'))],
        onChanged: (v) => setState(() => type = v ?? 'فرد'),
      ),
      const SizedBox(height: 12),
      _field(name, 'الاسم / اسم المصنع', Icons.person_outline),
      _field(phone, 'رقم الجوال', Icons.phone_outlined, keyboard: TextInputType.phone),
      _field(city, 'المدينة', Icons.location_city_outlined),
      _field(address, 'الحي والعنوان', Icons.location_on_outlined),
      _field(quantity, 'الكمية المتوفرة بالكيلو', Icons.scale_outlined, keyboard: TextInputType.number),
      const SizedBox(height: 8),
      SizedBox(width: double.infinity, child: FilledButton.icon(
        style: FilledButton.styleFrom(backgroundColor: forest, padding: const EdgeInsets.symmetric(vertical: 17)),
        onPressed: submitting ? null : () async {
          if (!formKey.currentState!.validate()) return;
          if (!FrutemBackend.isConfigured) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('الخدمة لم تُفعّل بعد. يلزم إعداد قاعدة بيانات FRUTEM أولًا.')));
            return;
          }
          setState(() => submitting = true);
          try {
            final id = await CollectionRequestRepository().createRequest(
              requesterType: type == 'مصنع تمور' ? 'factory' : 'individual',
              requesterName: name.text,
              phone: phone.text,
              city: city.text,
              address: address.text,
              quantityKg: double.parse(quantity.text.trim()),
            );
            if (!mounted) return;
            showDialog(context: context, builder: (_) => AlertDialog(
              title: const Text('تم إرسال طلبك'),
              content: Text('رقم الطلب: $id'),
              actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('حسنًا'))],
            ));
          } catch (e) {
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تعذر إرسال الطلب: $e')));
          } finally {
            if (mounted) setState(() => submitting = false);
          }
        },
        icon: const Icon(Icons.send_rounded),
        label: const Text('إرسال طلب الاستلام', style: TextStyle(fontWeight: FontWeight.bold)),
      )),
    ])),
  ]);
  Widget _field(TextEditingController c, String label, IconData icon, {TextInputType keyboard = TextInputType.text}) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(controller: c, keyboardType: keyboard, decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon, color: forest)), validator: (v) { if (v == null || v.trim().isEmpty) return 'هذا الحقل مطلوب'; if (c == quantity && (double.tryParse(v.trim()) == null || double.parse(v.trim()) <= 0)) return 'أدخل كمية صحيحة أكبر من صفر'; return null; }),
  );
}

class AccountPage extends StatefulWidget {
  const AccountPage({super.key});
  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final email = TextEditingController();
  final password = TextEditingController();
  final fullName = TextEditingController();
  final phone = TextEditingController();
  bool createMode = false;
  bool busy = false;

  @override
  void dispose() {
    email.dispose(); password.dispose(); fullName.dispose(); phone.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!FrutemBackend.isConfigured) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('قاعدة البيانات غير مُعدّة بعد.')));
      return;
    }
    if (email.text.trim().isEmpty || password.text.length < 6 ||
        (createMode && (fullName.text.trim().isEmpty || phone.text.trim().isEmpty))) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('أكمل البيانات، وكلمة المرور ٦ أحرف على الأقل.')));
      return;
    }
    setState(() => busy = true);
    try {
      final client = FrutemBackend.client;
      if (createMode) {
        final result = await client.auth.signUp(email: email.text.trim(), password: password.text);
        final user = result.user;
        if (user != null && result.session != null) {
          await client.from('profiles').insert({
            'id': user.id, 'full_name': fullName.text.trim(),
            'phone': phone.text.trim(), 'role': 'customer'
          });
        }
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result.session == null ? 'تحقق من بريدك الإلكتروني لإكمال التسجيل.' : 'تم إنشاء الحساب.')));
      } else {
        await client.auth.signInWithPassword(email: email.text.trim(), password: password.text);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم تسجيل الدخول بنجاح.')));
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تعذر إكمال العملية: $e')));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('حساب FRUTEM')),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      const Text('مرحبًا بك في FRUTEM', style: TextStyle(color: ink, fontSize: 22, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      Text(createMode ? 'أنشئ حسابًا لتسجيل طلبات الاستلام ومتابعتها.' : 'سجّل الدخول لمتابعة طلباتك.', style: const TextStyle(color: Colors.black54)),
      const SizedBox(height: 20),
      if (createMode) ...[
        TextField(controller: fullName, decoration: const InputDecoration(labelText: 'الاسم الكامل')),
        const SizedBox(height: 12),
        TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'رقم الجوال')),
        const SizedBox(height: 12),
      ],
      TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'البريد الإلكتروني')),
      const SizedBox(height: 12),
      TextField(controller: password, obscureText: true, decoration: const InputDecoration(labelText: 'كلمة المرور')),
      const SizedBox(height: 18),
      FilledButton(onPressed: busy ? null : submit, style: FilledButton.styleFrom(backgroundColor: forest, padding: const EdgeInsets.all(16)), child: Text(busy ? 'جارٍ التنفيذ...' : (createMode ? 'إنشاء حساب' : 'تسجيل الدخول'))),
      TextButton(onPressed: () => setState(() => createMode = !createMode), child: Text(createMode ? 'لديك حساب؟ تسجيل الدخول' : 'ليس لديك حساب؟ أنشئ حسابًا')),
    ]),
  );
}

class TrackPage extends StatelessWidget {
  const TrackPage({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
    const Text('متابعة طلبك', style: TextStyle(fontSize: 22, color: ink, fontWeight: FontWeight.bold)),
    const SizedBox(height: 12),
    Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('لم تسجل الدخول بعد', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: forest)),
        SizedBox(height: 8),
        Text('بعد تفعيل الحسابات وقاعدة البيانات ستتمكن من متابعة حالة طلب الاستلام من هنا.', style: TextStyle(height: 1.6, color: Colors.black54)),
      ]),
    ),
  ]);
}

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
    Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(color: forest, borderRadius: BorderRadius.circular(22)),
      child: Column(children: [SvgPicture.asset('assets/images/frutem_logo.svg', width: 116, height: 116), const SizedBox(height: 10), const Text('FRUTEM', textAlign: TextAlign.center, style: TextStyle(color: gold, fontSize: 30, fontWeight: FontWeight.w900, letterSpacing: 2))]),
    ),
    const SizedBox(height: 20),
    const Text('عن المبادرة', style: TextStyle(color: ink, fontSize: 22, fontWeight: FontWeight.bold)),
    const SizedBox(height: 8),
    const Text('مبادرة تهدف إلى جمع نواة التمر من الأفراد ومصانع التمور، وتنظيم استلامها لإعادة الاستفادة منها ضمن مشروعك.', style: TextStyle(height: 1.8, fontSize: 15)),
    const SizedBox(height: 16),
    const Text('كل نواة لها قيمة.', style: TextStyle(color: forest, fontWeight: FontWeight.bold, fontSize: 18)),
  ]);
}
