import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const NovaLoomApp());
}

class NovaLoomApp extends StatelessWidget {
  const NovaLoomApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NovaLoom AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF07091A),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF38BDF8),
          secondary: Color(0xFFA855F7),
          surface: Color(0xFF11162F),
        ),
        useMaterial3: true,
      ),
      home: const NovaLoomHomeScreen(),
    );
  }
}

class NovaLoomHomeScreen extends StatefulWidget {
  const NovaLoomHomeScreen({super.key});

  @override
  State<NovaLoomHomeScreen> createState() => _NovaLoomHomeScreenState();
}

class _NovaLoomHomeScreenState extends State<NovaLoomHomeScreen> {
  final String endpointUrl = "https://web-production-2c4d2805.up.railway.app/enterprise/dashboard";
  int _currentIndex = 0;
  bool _loading = true;
  String? _error;
  Map<String, dynamic> _data = {};
  String _rawText = "";

  @override
  void initState() {
    super.initState();
    _fetchTelemetry();
  }

  Future<void> _fetchTelemetry() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await http
          .get(Uri.parse(endpointUrl))
          .timeout(const Duration(seconds: 15));
      if (res.statusCode >= 200 && res.statusCode < 300) {
        _rawText = res.body;
        try {
          final decoded = jsonDecode(res.body);
          if (decoded is Map<String, dynamic>) {
            _data = decoded;
          } else {
            _data = {"response": decoded};
          }
        } catch (_) {
          _data = {"raw": res.body};
        }
      } else {
        _error = "HTTP ${res.statusCode}: تعذّر قراءة البيانات من الخادم";
      }
    } catch (e) {
      _error = "$e";
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  String _val(String key, String fallback) {
    final v = _data[key];
    return v == null ? fallback : v.toString();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildDashboardTab(),
      _buildFeaturesTab(),
      _buildSystemTab(),
    ];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF0B0F24),
          title: const Row(
            children: [
              Icon(Icons.auto_awesome, color: Color(0xFF38BDF8)),
              SizedBox(width: 8),
              Text(
                "NovaLoom AI",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 19),
              ),
            ],
          ),
          actions: [
            IconButton(
              onPressed: _fetchTelemetry,
              icon: const Icon(Icons.refresh),
              tooltip: "تحديث البيانات",
            ),
          ],
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : pages[_currentIndex],
        bottomNavigationBar: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard),
              label: "الرئيسية",
            ),
            NavigationDestination(
              icon: Icon(Icons.bolt_outlined),
              selectedIcon: Icon(Icons.bolt),
              label: "الميزات",
            ),
            NavigationDestination(
              icon: Icon(Icons.dns_outlined),
              selectedIcon: Icon(Icons.dns),
              label: "السيرفر",
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboardTab() {
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Card(
            color: const Color(0xFF1A1025),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.wifi_off, color: Colors.amber, size: 40),
                  const SizedBox(height: 10),
                  const Text(
                    "تعذّر الاتصال بالخادم",
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(_error!, textAlign: TextAlign.center),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    onPressed: _fetchTelemetry,
                    icon: const Icon(Icons.refresh),
                    label: const Text("إعادة المحاولة"),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _fetchTelemetry,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: const LinearGradient(
                colors: [Color(0xFF1D4ED8), Color(0xFF7E22CE)],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "مرحباً بك في NovaLoom AI",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                const Text(
                  "متابعة حية للطلبات، حجم المبيعات، الإيرادات، والمحفظة الرقمية.",
                  style: TextStyle(fontSize: 13),
                ),
                const SizedBox(height: 12),
                Text(
                  "حالة الإمداد الكمومي: ${_val('quantum_supply_alert', 'نشط')}",
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _metricCard(
            title: "إجمالي الطلبات",
            value: _val("total_orders", "0"),
            icon: Icons.shopping_bag_outlined,
            accent: const Color(0xFF38BDF8),
          ),
          _metricCard(
            title: "حجم المبيعات الإجمالي",
            value: _val("gross_sales_volume", "0.0"),
            icon: Icons.trending_up,
            accent: const Color(0xFF22C55E),
          ),
          _metricCard(
            title: "صافي إيرادات التطبيق",
            value: _val("net_app_revenue", "0.0"),
            icon: Icons.account_balance_wallet_outlined,
            accent: const Color(0xFFA855F7),
          ),
          _metricCard(
            title: "رصيد المحفظة (NLC)",
            value: _val("user_wallet_nlc", "0.0"),
            icon: Icons.token_outlined,
            accent: const Color(0xFFF59E0B),
          ),
        ],
      ),
    );
  }

  Widget _metricCard({
    required String title,
    required String value,
    required IconData icon,
    required Color accent,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: const Color(0xFF11162F),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: accent.withOpacity(0.18),
          child: Icon(icon, color: accent),
        ),
        title: Text(title, style: const TextStyle(fontSize: 14, color: Colors.white70)),
        subtitle: Text(
          value,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildFeaturesTab() {
    final features = [
      ("لوحة تحكم المؤسسات المباشرة", "قراءة فورية للطلبات والإيرادات من الخادم السحابي.", Icons.analytics),
      ("مراقبة ألياف النانو والإمداد", "متابعة استقرار الإمداد وكفاءة التشغيل لحظة بلحظة.", Icons.precision_manufacturing),
      ("محفظة رصيد NLC الذكية", "عرض رصيد المحفظة وتهيئة العمليات المالية المستقبلية.", Icons.account_balance),
      ("هوية بصرية مخصصة", "أيقونة NovaLoom AI جاهزة للتوليد والدمج داخل الحزمة.", Icons.palette),
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: features.length,
      itemBuilder: (context, i) {
        final f = features[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          color: const Color(0xFF11162F),
          child: ListTile(
            leading: Icon(f.$3, color: const Color(0xFF38BDF8)),
            title: Text(f.$1, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(f.$2),
          ),
        );
      },
    );
  }

  Widget _buildSystemTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: const Color(0xFF11162F),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("نقطة الاتصال الحالية", style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                SelectableText(endpointUrl, style: const TextStyle(fontSize: 12, color: Colors.white70)),
                const SizedBox(height: 14),
                const Text("الاستجابة الخام (للمطورين)", style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                SelectableText(
                  _rawText.isEmpty ? (_error ?? "لا توجد بيانات") : _rawText,
                  style: const TextStyle(fontSize: 12, color: Colors.white60),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
