import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

  final TextEditingController _amountCtrl = TextEditingController(text: "250.25");
  final TextEditingController _rateCtrl = TextEditingController(text: "18.0");
  final TextEditingController _transferCtrl = TextEditingController(text: "250");
  final TextEditingController _growthCtrl = TextEditingController(text: "15.0");
  final TextEditingController _contractIdCtrl = TextEditingController(text: "CHRONOS-2076");

  String _calcResult = "";
  String _transferStatus = "";
  String _forecastResult = "";
  String _contractStatus = "";
  String _copyBanner = "";
  double _fiberLoad = 0.42;

  final List<Map<String, String>> _catalogModules = [
    "تم تهيئة محرك NovaLoom AI والكتلوج الكامل ومختبر 2076.",
  ];

  final List<Map<String, String>> _catalogModules = [
    {
      "id": "AetherOS Telemetry",
      "title": "AetherOS Telemetry",
      "desc": "قراءة حية للطلبات والمبيعات والإيرادات من الخادم.",
      "tag": "كتلوج أساسي"
    },
    {
      "id": "NLC Vault Engine",
      "title": "NLC Vault Engine",
      "desc": "إدارة رصيد NLC ومحاكاة التحويلات الفورية.",
      "tag": "كتلوج أساسي"
    },
    {
      "id": "Quantum Fiber Monitor",
      "title": "Quantum Fiber Monitor",
      "desc": "مراقبة حالة الإمداد الكمومي وكفاءة ألياف النانو.",
      "tag": "كتلوج أساسي"
    },
    {
      "id": "Enterprise Reports",
      "title": "Enterprise Reports",
      "desc": "مراجعة الاستجابة الخام ونقطة الاتصال للتشخيص.",
      "tag": "كتلوج أساسي"
    },
    {
      "id": "Predictive Revenue Forecaster",
      "title": "Predictive Revenue Forecaster",
      "desc": "تقدير المبيعات المستقبلية وفق معدل نمو مخصص.",
      "tag": "مستقبلي 2076"
    },
    {
      "id": "Chronos Smart Execution",
      "title": "Chronos Smart Execution",
      "desc": "محاكاة تنفيذ عقد ذكي وتسجيل حالته في السجل.",
      "tag": "مستقبلي 2076"
    },
    {
      "id": "Quantum Pulse Simulator",
      "title": "Quantum Pulse Simulator",
      "desc": "اختبار حمل الشبكة الكمومية وتنبيهات الاستقرار.",
      "tag": "مستقبلي 2076"
    },
    {
      "id": "Scenario Presets Engine",
      "title": "Scenario Presets Engine",
      "desc": "تطبيق سيناريوهات نمو سريعة (+10%، +25%، +50%).",
      "tag": "إضافة مقترحة"
    },
    {
      "id": "Session Summary Exporter",
      "title": "Session Summary Exporter",
      "desc": "نسخ ملخص الحالة والعمليات الأخيرة للحافظة.",
      "tag": "إضافة مقترحة"
    },
  ];

  late final Set<String> _enabledModules = {
    for (final item in _catalogModules) item["id"]!,
  };

  @override
  void initState() {
    super.initState();
    _recalculate();
    _runForecast();
    _fetchTelemetry();
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _rateCtrl.dispose();
    _transferCtrl.dispose();
    _growthCtrl.dispose();
    _contractIdCtrl.dispose();
    super.dispose();
  }

  void _addLog(String msg) {
    final now = TimeOfDay.now().format(context);
    _logs.insert(0, "[$now] $msg");
    if (_logs.length > 40) {
      _logs.removeLast();
    }
  }

  String _val(String key, String fallback) {
    final v = _data[key];
    return v == null ? fallback : v.toString();
  }

  void _recalculate() {
    final amount = double.tryParse(_amountCtrl.text.trim()) ?? 0.0;
    final rate = double.tryParse(_rateCtrl.text.trim()) ?? 0.0;
    final net = amount * (rate / 100.0);
    setState(() {
      _calcResult = "الإيراد التقديري (${rate.toStringAsFixed(1)}%): ${net.toStringAsFixed(2)}";
      _addLog("حساب إيراد بقيمة ${amount.toStringAsFixed(2)} بنسبة ${rate.toStringAsFixed(1)}%");
    });
  }

  void _simulateTransfer() {
    final wallet = double.tryParse(_val("user_wallet_nlc", "10000.0")) ?? 10000.0;
    final sendAmt = double.tryParse(_transferCtrl.text.trim()) ?? 0.0;
    if (sendAmt <= 0) {
      setState(() => _transferStatus = "أدخل مبلغاً أكبر من صفر.");
      return;
    }
    if (sendAmt > wallet) {
      setState(() => _transferStatus = "المبلغ أكبر من رصيد المحفظة الحالي ($wallet NLC).");
      return;
    }
    final rem = wallet - sendAmt;
    setState(() {
      _transferStatus = "محاكاة ناجحة: خصم ${sendAmt.toStringAsFixed(1)} NLC | المتبقي: ${rem.toStringAsFixed(1)} NLC";
      _addLog("محاكاة تحويل ${sendAmt.toStringAsFixed(1)} NLC");
    });
  }

  void _runForecast([double? presetGrowth]) {
    if (presetGrowth != null) {
      _growthCtrl.text = presetGrowth.toStringAsFixed(1);
    }
    final gross = double.tryParse(_val("gross_sales_volume", "250.25")) ?? 250.25;
    final growth = double.tryParse(_growthCtrl.text.trim()) ?? 15.0;
    final projected = gross * (1 + (growth / 100.0));
    setState(() {
      _forecastResult = "المبيعات المتوقعة بنمو ${growth.toStringAsFixed(1)}%: ${projected.toStringAsFixed(2)}";
      _addLog("تحديث التنبؤ المالي بمعدل نمو ${growth.toStringAsFixed(1)}%");
    });
  }

  void _executeContractSim() {
    final id = _contractIdCtrl.text.trim().isEmpty ? "CHRONOS-2076" : _contractIdCtrl.text.trim();
    setState(() {
      _contractStatus = "تمت محاكاة العقد [$id] بنجاح — حالة التنفيذ: Verified";
      _addLog("تنفيذ محاكاة العقد الذكي: $id");
    });
  }

  Future<void> _copySummary() async {
    final summary = [
      "NovaLoom AI • AetherOS 2076",
      "الطلبات: ${_val('total_orders', '0')}",
      "المبيعات الإجمالية: ${_val('gross_sales_volume', '0.0')}",
      "صافي الإيرادات: ${_val('net_app_revenue', '0.0')}",
      "رصيد NLC: ${_val('user_wallet_nlc', '0.0')}",
      "الإمداد الكمومي: ${_val('quantum_supply_alert', 'نشط')}",
      "الوحدات المفعّلة: ${_enabledModules.length}/${_catalogModules.length}",
      "آخر عملية: ${_logs.isNotEmpty ? _logs.first : 'لا يوجد'}",
    ].join("\n");
    await Clipboard.setData(ClipboardData(text: summary));
    if (mounted) {
      setState(() {
        _copyBanner = "تم نسخ ملخص الحالة والعمليات إلى الحافظة.";
        _addLog("نسخ ملخص الجلسة إلى الحافظة.");
      });
    }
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
        if (mounted) {
          setState(() => _addLog("تم تحديث البيانات الحية من الخادم بنجاح."));
        }
      } else {
        _error = "HTTP ${res.statusCode}: تعذّر قراءة البيانات من الخادم";
      }
    } catch (e) {
      _error = "$e";
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildDashboardTab(),
      _buildCatalogTab(),
      _buildFutureLabTab(),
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
              Text("NovaLoom AI", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 19)),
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
              icon: Icon(Icons.grid_view_outlined),
              selectedIcon: Icon(Icons.grid_view),
              label: "الكتلوج",
            ),
            NavigationDestination(
              icon: Icon(Icons.science_outlined),
              selectedIcon: Icon(Icons.science),
              label: "مختبر 2076",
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
                  const Text("تعذّر الاتصال بالخادم", style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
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
              gradient: const LinearGradient(colors: [Color(0xFF1D4ED8), Color(0xFF7E22CE)]),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("NovaLoom AI • AetherOS 2076", style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                const Text("منظومة المتابعة الحية، الكتلوج الكامل، والمحاكاة المستقبلية."),
                const SizedBox(height: 10),
                Text(
                  "حالة الإمداد الكمومي: ${_val('quantum_supply_alert', 'نشط')}",
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  "الوحدات المفعّلة: ${_enabledModules.length} / ${_catalogModules.length}",
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _metricCard("إجمالي الطلبات", _val("total_orders", "0"), Icons.shopping_bag_outlined, const Color(0xFF38BDF8)),
          _metricCard("حجم المبيعات الإجمالي", _val("gross_sales_volume", "0.0"), Icons.trending_up, const Color(0xFF22C55E)),
          _metricCard("صافي إيرادات التطبيق", _val("net_app_revenue", "0.0"), Icons.account_balance_wallet_outlined, const Color(0xFFA855F7)),
          _metricCard("رصيد المحفظة (NLC)", _val("user_wallet_nlc", "0.0"), Icons.token_outlined, const Color(0xFFF59E0B)),
          Card(
            color: const Color(0xFF11162F),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("ملخص الجلسة والعمليات", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  FilledButton.tonalIcon(
                    onPressed: _copySummary,
                    icon: const Icon(Icons.copy),
                    label: const Text("نسخ ملخص الحالة"),
                  ),
                  if (_copyBanner.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(_copyBanner, style: const TextStyle(color: Color(0xFF22C55E), fontSize: 12)),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _metricCard(String title, String value, IconData icon, Color accent) {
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
        subtitle: Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
      ),
    );
  }

  Widget _buildCatalogTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text("كتلوج الوحدات والميزات الكامل", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        ..._catalogModules.map((m) {
          final id = m["id"]!;
          final active = _enabledModules.contains(id);
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            color: const Color(0xFF11162F),
            child: SwitchListTile(
              title: Text(m["title"]!, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text("${m["desc"]!}\n[${m["tag"]!}]"),
              isThreeLine: true,
              value: active,
              onChanged: (val) {
                setState(() {
                  if (val) {
                    _enabledModules.add(id);
                    _addLog("تفعيل وحدة الكتلوج: $id");
                  } else {
                    _enabledModules.remove(id);
                    _addLog("إيقاف وحدة الكتلوج: $id");
                  }
                });
              },
            ),
          );
        }),
        const SizedBox(height: 8),
        Card(
          color: const Color(0xFF11162F),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("حاسبة الإيرادات والعمولات", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                TextField(
                  controller: _amountCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: "قيمة المبيعات", border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _rateCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: "نسبة العمولة (%)", border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                FilledButton.icon(
                  onPressed: _recalculate,
                  icon: const Icon(Icons.calculate),
                  label: const Text("احسب الإيراد"),
                ),
                if (_calcResult.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(_calcResult, style: const TextStyle(color: Color(0xFF38BDF8), fontWeight: FontWeight.bold)),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          color: const Color(0xFF11162F),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("محاكاة تحويل رصيد NLC", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                TextField(
                  controller: _transferCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: "قيمة التحويل (NLC)", border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                FilledButton.icon(
                  onPressed: _simulateTransfer,
                  icon: const Icon(Icons.swap_horiz),
                  label: const Text("اختبار التحويل"),
                ),
                if (_transferStatus.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(_transferStatus, style: const TextStyle(color: Color(0xFF22C55E), fontWeight: FontWeight.bold)),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFutureLabTab() {
    final loadPercent = (_fiberLoad * 100).round();
    final stability = loadPercent > 80 ? "تحذير: ضغط مرتفع" : "مستقر وكفاءة عالية";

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
                const Text("مُحلل التنبؤ المالي والمبيعات", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    ActionChip(label: const Text("+10%"), onPressed: () => _runForecast(10.0)),
                    ActionChip(label: const Text("+25%"), onPressed: () => _runForecast(25.0)),
                    ActionChip(label: const Text("+50%"), onPressed: () => _runForecast(50.0)),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _growthCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: "نسبة النمو المتوقعة (%)", border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                FilledButton.icon(
                  onPressed: () => _runForecast(),
                  icon: const Icon(Icons.auto_graph),
                  label: const Text("تحديث التنبؤ"),
                ),
                if (_forecastResult.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(_forecastResult, style: const TextStyle(color: Color(0xFF38BDF8), fontWeight: FontWeight.bold)),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          color: const Color(0xFF11162F),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("محاكي نبض الإمداد الكمومي", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text("حمل الألياف: $loadPercent% — $stability", style: const TextStyle(color: Colors.white70)),
                Slider(
                  value: _fiberLoad,
                  onChanged: (v) => setState(() => _fiberLoad = v),
                  onChangeEnd: (v) => setState(() => _addLog("ضبط حمل الألياف الكمومية إلى ${(v * 100).round()}%")),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          color: const Color(0xFF11162F),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("محاكي العقود الذكية (Chronos)", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                TextField(
                  controller: _contractIdCtrl,
                  decoration: const InputDecoration(labelText: "معرّف العقد", border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                FilledButton.icon(
                  onPressed: _executeContractSim,
                  icon: const Icon(Icons.verified_user),
                  label: const Text("محاكاة التنفيذ"),
                ),
                if (_contractStatus.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(_contractStatus, style: const TextStyle(color: Color(0xFFA855F7), fontWeight: FontWeight.bold)),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          color: const Color(0xFF11162F),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("سجل العمليات المباشر", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ..._logs.take(10).map((item) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text("• $item", style: const TextStyle(fontSize: 12, color: Colors.white70)),
                    )),
              ],
            ),
          ),
        ),
      ],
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
