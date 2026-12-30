import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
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

String formatArabicDateTime(BuildContext context, dynamic value) {
  final parsed = value is DateTime ? value : DateTime.tryParse(value?.toString() ?? '');
  if (parsed == null) return 'لم يُحدَّد بعد';
  final local = parsed.toLocal();
  final date = MaterialLocalizations.of(context).formatMediumDate(local);
  final time = MaterialLocalizations.of(context).formatTimeOfDay(
    TimeOfDay.fromDateTime(local),
    alwaysUse24HourFormat: true,
  );
  return '$date، الساعة $time';
}

String normalizeArabicDigits(String value) {
  const arabic = '٠١٢٣٤٥٦٧٨٩';
  const persian = '۰۱۲۳۴۵۶۷۸۹';
  var result = value.trim();
  for (var i = 0; i < 10; i++) {
    result = result.replaceAll(arabic[i], '$i').replaceAll(persian[i], '$i');
  }
  return result.replaceAll('٫', '.').replaceAll(',', '.');
}

String friendlyError(Object error) {
  final message = error.toString().toLowerCase();
  if (message.contains('socketexception') || message.contains('failed host lookup') || message.contains('network')) {
    return 'تحقّق من اتصال الإنترنت ثم حاول مرة أخرى.';
  }
  if (message.contains('jwt') || message.contains('unauthorized') || message.contains('not authenticated')) {
    return 'انتهت جلسة تسجيل الدخول. سجّل الدخول من جديد.';
  }
  if (message.contains('duplicate') || message.contains('already registered')) {
    return 'هذه البيانات مسجّلة من قبل.';
  }
  if (message.contains('password')) {
    return 'تعذّر التحقق من كلمة المرور. راجع البيانات وحاول مجددًا.';
  }
  return 'حدث خطأ غير متوقع. حاول مرة أخرى، وإذا استمرت المشكلة فتواصل مع الدعم.';
}

class FrutemApp extends StatelessWidget {
  const FrutemApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FRUTEM',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar', 'SA'),
      supportedLocales: const [Locale('ar', 'SA')],
      localeResolutionCallback: (deviceLocale, supportedLocales) => const Locale('ar', 'SA'),
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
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


class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});
  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  final repository = CollectionRequestRepository();
  bool loading = true;
  bool allowed = false;
  String? error;
  List<Map<String, dynamic>> requests = [];
  List<Map<String, dynamic>> trucks = [];

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() { loading = true; error = null; });
    try {
      final admin = await repository.isAdmin();
      if (!admin) {
        if (mounted) setState(() { allowed = false; loading = false; });
        return;
      }
      final results = await Future.wait([repository.getAllRequests(), repository.getTrucks()]);
      if (!mounted) return;
      setState(() {
        allowed = true;
        requests = results[0];
        trucks = results[1];
        loading = false;
      });
    } catch (e) {
      if (mounted) setState(() { error = friendlyError(e); loading = false; });
    }
  }

  String statusLabel(String value) => {
    'new': 'جديد', 'approved': 'تمت الموافقة', 'scheduled': 'تم تحديد الموعد',
    'truck_dispatched': 'الشاحنة في الطريق', 'collected': 'تم الاستلام',
    'cancelled': 'ملغي',
  }[value] ?? value;

  Future<void> addTruckDialog() async {
    final label = TextEditingController();
    final driver = TextEditingController();
    final phone = TextEditingController();
    final form = GlobalKey<FormState>();
    final saved = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('إضافة شاحنة'),
      content: Form(key: form, child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextFormField(controller: label, decoration: const InputDecoration(labelText: 'اسم أو رقم الشاحنة'), validator: (v) => v == null || v.trim().isEmpty ? 'هذا الحقل مطلوب' : null),
        const SizedBox(height: 10),
        TextField(controller: driver, decoration: const InputDecoration(labelText: 'اسم السائق')),
        const SizedBox(height: 10),
        TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'جوال السائق')),
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
        FilledButton(onPressed: () { if (form.currentState!.validate()) Navigator.pop(ctx, true); }, child: const Text('حفظ')),
      ],
    ));
    if (saved == true) {
      try {
        await repository.addTruck(label: label.text, driverName: driver.text, driverPhone: phone.text);
        await load();
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تعذرت إضافة الشاحنة. ${friendlyError(e)}')));
      }
    }
    label.dispose(); driver.dispose(); phone.dispose();
  }

  Future<void> changeStatus(String id, String value) async {
    try {
      await repository.updateRequest(id, status: value);
      await load();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تعذر تحديث الحالة. ${friendlyError(e)}')));
    }
  }

  Future<void> assignTruck(String id, String truckId) async {
    try {
      await repository.updateRequest(id, truckId: truckId);
      await load();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تعذر تعيين الشاحنة. ${friendlyError(e)}')));
    }
  }

  Future<void> scheduleRequest(String id) async {
    final now = DateTime.now();
    final day = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 1),
      helpText: 'اختر يوم الاستلام',
      confirmText: 'التالي',
      cancelText: 'إلغاء',
    );
    if (day == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now.add(const Duration(hours: 1))),
      helpText: 'اختر وقت الاستلام',
      cancelText: 'إلغاء',
      confirmText: 'حفظ الموعد',
    );
    if (time == null || !mounted) return;
    final scheduledAt = DateTime(day.year, day.month, day.day, time.hour, time.minute);
    try {
      await repository.updateRequest(id, status: 'scheduled', scheduledAt: scheduledAt);
      await load();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تعذر حفظ موعد الاستلام. ${friendlyError(e)}')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('لوحة إدارة FRUTEM'), actions: [
        IconButton(onPressed: load, icon: const Icon(Icons.refresh_rounded)),
        IconButton(onPressed: addTruckDialog, icon: const Icon(Icons.add_business_outlined)),
      ]),
      body: loading ? const Center(child: CircularProgressIndicator())
        : !allowed ? const Center(child: Padding(
            padding: EdgeInsets.all(24),
            child: Text('ليس لديك صلاحية الوصول إلى لوحة الإدارة.', textAlign: TextAlign.center, style: TextStyle(fontSize: 17)),
          ))
        : error != null ? Center(child: Text('تعذر تحميل البيانات. $error'))
        : RefreshIndicator(onRefresh: load, child: ListView(padding: const EdgeInsets.all(16), children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(color: forest, borderRadius: BorderRadius.circular(20)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('إدارة عمليات جمع نواة التمر', style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Text('إجمالي الطلبات: ${requests.length}', style: const TextStyle(color: Colors.white)),
                Text('الشاحنات المسجلة: ${trucks.length}', style: const TextStyle(color: Colors.white70)),
                Text('إجمالي الكمية: ${requests.fold<double>(0, (sum, r) => sum + ((r['quantity_kg'] as num?)?.toDouble() ?? 0)).toStringAsFixed(1)} كجم', style: const TextStyle(color: Colors.white70)),
              ]),
            ),
            const SizedBox(height: 18),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('طلبات الاستلام', style: TextStyle(color: ink, fontSize: 19, fontWeight: FontWeight.bold)),
              TextButton.icon(onPressed: addTruckDialog, icon: const Icon(Icons.local_shipping_outlined), label: const Text('إضافة شاحنة')),
            ]),
            if (requests.isEmpty) const Card(child: Padding(padding: EdgeInsets.all(18), child: Text('لا توجد طلبات حتى الآن.'))),
            ...requests.map((r) {
              final id = r['id'].toString();
              final currentStatus = (r['status'] ?? 'new').toString();
              final truckId = r['truck_id']?.toString();
              return Card(
                color: Colors.white,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text((r['requester_name'] ?? 'بدون اسم').toString(), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: forest)),
                  const SizedBox(height: 5),
                  Text('${r['city'] ?? ''} — ${r['address'] ?? ''}'),
                  Text('الجوال: ${r['phone'] ?? '—'}'),
                  Text('الكمية: ${r['quantity_kg'] ?? 0} كجم'),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: ['new','approved','scheduled','truck_dispatched','collected','cancelled'].contains(currentStatus) ? currentStatus : 'new',
                    decoration: const InputDecoration(labelText: 'حالة الطلب'),
                    items: const [
                      DropdownMenuItem(value: 'new', child: Text('جديد')),
                      DropdownMenuItem(value: 'approved', child: Text('تمت الموافقة')),
                      DropdownMenuItem(value: 'scheduled', child: Text('تم تحديد الموعد')),
                      DropdownMenuItem(value: 'truck_dispatched', child: Text('الشاحنة في الطريق')),
                      DropdownMenuItem(value: 'collected', child: Text('تم الاستلام')),
                      DropdownMenuItem(value: 'cancelled', child: Text('ملغي')),
                    ],
                    onChanged: (v) { if (v != null && v != currentStatus) changeStatus(id, v); },
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () => scheduleRequest(id),
                    icon: const Icon(Icons.calendar_month_outlined),
                    label: Text(r['scheduled_at'] == null ? 'تحديد موعد الاستلام' : 'تعديل موعد الاستلام'),
                  ),
                  if (r['scheduled_at'] != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text('الموعد الحالي: ${formatArabicDateTime(context, r['scheduled_at'])}'),
                    ),
                  const SizedBox(height: 8),
                  if (trucks.isEmpty) const Text('أضف شاحنة لتتمكن من تعيينها لهذا الطلب.')
                  else DropdownButtonFormField<String>(
                    value: trucks.any((t) => t['id'].toString() == truckId) ? truckId : null,
                    decoration: const InputDecoration(labelText: 'الشاحنة المكلّفة'),
                    items: trucks.map((t) => DropdownMenuItem<String>(value: t['id'].toString(), child: Text(t['label'].toString()))).toList(),
                    onChanged: (v) { if (v != null && v != truckId) assignTruck(id, v); },
                  ),
                ])),
              );
            }),
            const SizedBox(height: 12),
            const Text('الشاحنات المسجلة', style: TextStyle(color: ink, fontSize: 19, fontWeight: FontWeight.bold)),
            ...trucks.map((t) => Card(child: ListTile(
              leading: const Icon(Icons.local_shipping_outlined, color: forest),
              title: Text(t['label'].toString()),
              subtitle: Text('${t['driver_name'] ?? 'لم يحدد السائق'} — ${t['driver_phone'] ?? 'لا يوجد رقم'}'),
            ))),
          ])),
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
          if (FrutemBackend.client.auth.currentUser == null) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('سجّل الدخول أولًا لإرسال طلب الاستلام.')));
            await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AccountPage()));
            return;
          }
          setState(() => submitting = true);
          try {
            final id = await CollectionRequestRepository().createRequest(
              requesterType: type == 'مصنع تمور' ? 'factory' : 'individual',
              requesterName: name.text,
              phone: normalizeArabicDigits(phone.text),
              city: city.text,
              address: address.text,
              quantityKg: double.parse(normalizeArabicDigits(quantity.text)),
            );
            if (!mounted) return;
            showDialog(context: context, builder: (_) => AlertDialog(
              title: const Text('تم إرسال طلبك'),
              content: Text('رقم الطلب: $id'),
              actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('حسنًا'))],
            ));
          } catch (e) {
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تعذر إرسال الطلب. ${friendlyError(e)}')));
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
    child: TextFormField(
      controller: c,
      keyboardType: c == quantity ? const TextInputType.numberWithOptions(decimal: true) : keyboard,
      textDirection: c == phone ? TextDirection.ltr : TextDirection.rtl,
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon, color: forest)),
      validator: (v) {
        if (v == null || v.trim().isEmpty) return 'هذا الحقل مطلوب';
        if (c == quantity) {
          final amount = double.tryParse(normalizeArabicDigits(v));
          if (amount == null || !amount.isFinite || amount <= 0) return 'أدخل كمية صحيحة أكبر من صفر';
        }
        if (c == phone) {
          final digits = normalizeArabicDigits(v).replaceAll(RegExp(r'[^0-9]'), '');
          if (digits.length < 9 || digits.length > 15) return 'تحقّق من رقم الجوال وأدخله بشكل صحيح';
        }
        return null;
      },
    ),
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

  Future<void> resetPassword() async {
    if (!FrutemBackend.isConfigured) return;
    if (email.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اكتب بريدك الإلكتروني أولًا.')));
      return;
    }
    try {
      await FrutemBackend.client.auth.resetPasswordForEmail(email.text.trim());
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم إرسال رابط استعادة كلمة المرور إلى بريدك إذا كان مسجلًا.')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تعذر إرسال رابط الاستعادة. ${friendlyError(e)}')));
    }
  }

  Future<void> signOut() async {
    try {
      await FrutemBackend.client.auth.signOut();
      if (!mounted) return;
      setState(() { createMode = false; });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم تسجيل الخروج.')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تعذر تسجيل الخروج. ${friendlyError(e)}')));
    }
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
          final existing = await client.from('profiles').select('id').eq('id', user.id).maybeSingle();
          if (existing == null) {
            await client.from('profiles').insert({
              'id': user.id, 'full_name': fullName.text.trim(),
              'phone': phone.text.trim(), 'role': 'customer'
            });
          }
        }
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result.session == null ? 'تم إنشاء الحساب. تحقق من بريدك الإلكتروني، ثم سجّل الدخول.' : 'تم إنشاء الحساب بنجاح.')));
      } else {
        final authResult = await client.auth.signInWithPassword(email: email.text.trim(), password: password.text);
        final user = authResult.user;
        if (user != null) {
          final existing = await client.from('profiles').select('id').eq('id', user.id).maybeSingle();
          if (existing == null) {
            await client.from('profiles').insert({
              'id': user.id,
              'full_name': email.text.trim().split('@').first,
              'role': 'customer',
            });
          }
        }
        if (!mounted) return;
        final admin = await CollectionRequestRepository().isAdmin();
        if (!mounted) return;
        if (admin) {
          Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const AdminDashboardPage()));
        } else {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم تسجيل الدخول بنجاح.')));
          Navigator.pop(context);
        }
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تعذر إكمال العملية. ${friendlyError(e)}')));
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
      if (FrutemBackend.isConfigured && FrutemBackend.client.auth.currentUser != null) ...[
        Card(
          color: Colors.white,
          child: ListTile(
            leading: const Icon(Icons.verified_user_outlined, color: forest),
            title: const Text('أنت مسجّل الدخول'),
            subtitle: Text(FrutemBackend.client.auth.currentUser?.email ?? ''),
            trailing: IconButton(
              tooltip: 'تسجيل الخروج',
              onPressed: busy ? null : signOut,
              icon: const Icon(Icons.logout_rounded, color: forest),
            ),
          ),
        ),
        const SizedBox(height: 12),
      ],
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
      if (!createMode)
        TextButton(onPressed: resetPassword, child: const Text('نسيت كلمة المرور؟')),
      TextButton(onPressed: () => setState(() => createMode = !createMode), child: Text(createMode ? 'لديك حساب؟ تسجيل الدخول' : 'ليس لديك حساب؟ أنشئ حسابًا')),
    ]),
  );
}

class TrackPage extends StatefulWidget {
  const TrackPage({super.key});
  @override
  State<TrackPage> createState() => _TrackPageState();
}

class _TrackPageState extends State<TrackPage> {
  bool loading = false;
  String? error;
  List<Map<String, dynamic>> requests = [];

  @override
  void initState() {
    super.initState();
    if (FrutemBackend.isConfigured && FrutemBackend.client.auth.currentUser != null) {
      loadRequests();
    }
  }

  Future<void> loadRequests() async {
    if (!FrutemBackend.isConfigured || FrutemBackend.client.auth.currentUser == null) return;
    setState(() { loading = true; error = null; });
    try {
      final rows = await CollectionRequestRepository().getMyRequests();
      if (!mounted) return;
      setState(() { requests = rows; loading = false; });
    } catch (e) {
      if (!mounted) return;
      setState(() { error = friendlyError(e); loading = false; });
    }
  }

  String label(String status) => {
    'new': 'تم استلام الطلب',
    'approved': 'تمت الموافقة على الطلب',
    'scheduled': 'تم تحديد موعد الاستلام',
    'truck_dispatched': 'الشاحنة في الطريق',
    'collected': 'تم استلام نواة التمر',
    'cancelled': 'تم إلغاء الطلب',
  }[status] ?? 'قيد التحديث';

  IconData icon(String status) => {
    'new': Icons.receipt_long_outlined,
    'approved': Icons.check_circle_outline,
    'scheduled': Icons.event_available_outlined,
    'truck_dispatched': Icons.local_shipping_outlined,
    'collected': Icons.task_alt_rounded,
    'cancelled': Icons.cancel_outlined,
  }[status] ?? Icons.info_outline;

  @override
  Widget build(BuildContext context) {
    final configured = FrutemBackend.isConfigured;
    final signedIn = configured && FrutemBackend.client.auth.currentUser != null;
    return Scaffold(
      body: !configured
        ? const Center(child: Padding(
            padding: EdgeInsets.all(24),
            child: Text('متابعة الطلبات ستصبح متاحة بعد تفعيل قاعدة بيانات FRUTEM.', textAlign: TextAlign.center),
          ))
        : !signedIn
          ? Center(child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.person_outline_rounded, size: 54, color: forest),
                const SizedBox(height: 12),
                const Text('سجّل الدخول لعرض طلبات الاستلام الخاصة بك.', textAlign: TextAlign.center, style: TextStyle(fontSize: 17)),
                const SizedBox(height: 14),
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: forest),
                  onPressed: () async {
                    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AccountPage()));
                    if (mounted) loadRequests();
                  },
                  child: const Text('تسجيل الدخول'),
                ),
              ]),
            ))
          : loading
            ? const Center(child: CircularProgressIndicator())
            : error != null
              ? Center(child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Text('تعذر تحميل طلباتك.'),
                    const SizedBox(height: 8),
                    Text(error!, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: Colors.black54)),
                    TextButton(onPressed: loadRequests, child: const Text('إعادة المحاولة')),
                  ]),
                ))
              : RefreshIndicator(
                  onRefresh: loadRequests,
                  child: requests.isEmpty
                    ? ListView(children: const [
                        SizedBox(height: 100),
                        Icon(Icons.inbox_outlined, size: 56, color: forest),
                        SizedBox(height: 12),
                        Center(child: Text('لا توجد طلبات مسجلة في حسابك حتى الآن.')),
                      ])
                    : ListView(padding: const EdgeInsets.all(18), children: [
                        const Text('طلبات الاستلام الخاصة بك', style: TextStyle(fontSize: 22, color: ink, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        ...requests.map((r) {
                          final status = (r['status'] ?? 'new').toString();
                          return Card(
                            color: Colors.white,
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Row(children: [
                                  Icon(icon(status), color: forest, size: 25),
                                  const SizedBox(width: 9),
                                  Expanded(child: Text(label(status), style: const TextStyle(color: forest, fontWeight: FontWeight.bold, fontSize: 16))),
                                ]),
                                const SizedBox(height: 12),
                                Text('رقم الطلب: ${r['id']}'),
                                Text('الكمية: ${r['quantity_kg'] ?? 0} كجم'),
                                Text('المدينة: ${r['city'] ?? '—'}'),
                                Text('العنوان: ${r['address'] ?? '—'}'),
                                if (r['scheduled_at'] != null)
                                  Text('موعد الاستلام: ${formatArabicDateTime(context, r['scheduled_at'])}'),
                                const SizedBox(height: 10),
                                LinearProgressIndicator(
                                  value: status == 'cancelled' ? 0 : ({
                                    'new': .15, 'approved': .35, 'scheduled': .55,
                                    'truck_dispatched': .8, 'collected': 1.0,
                                  }[status] ?? .15),
                                  backgroundColor: const Color(0xFFE7E7E7),
                                  color: forest,
                                  minHeight: 6,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ]),
                            ),
                          );
                        }),
                      ]),
                ),
    );
  }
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
