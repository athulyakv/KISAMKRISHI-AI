import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_scaffold.dart';
import '../../core/widgets/neu_button.dart';
import 'models/farm_models.dart';
import 'services/farm_service.dart';
import 'services/pdf_service.dart';
import 'widgets/farm_analytics_charts.dart';
import '../../core/localization/app_strings.dart';

class FarmManagerScreen extends ConsumerStatefulWidget {
  const FarmManagerScreen({super.key});
  static const routePath = '/farm';

  @override
  ConsumerState<FarmManagerScreen> createState() => _FarmManagerScreenState();
}

class _FarmManagerScreenState extends ConsumerState<FarmManagerScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _service = FarmService();
  
  List<FarmField> _fields = [];
  CropCycle? _activeCrop;
  FarmAnalytics? _analytics;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final fields = await _service.getFields();
      setState(() => _fields = fields);
      
      if (fields.isNotEmpty) {
        final crops = await _service.getCrops(fields.first.id);
        if (crops.isNotEmpty) {
          setState(() => _activeCrop = crops.first);
          _analytics = await _service.getAnalytics(_activeCrop!.id);
        }
      }
    } catch (e) {
      debugPrint('Error loading farm data: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = ref.watch(stringsProvider);
    return GradientScaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(l.t('farm_manager')),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primaryGreen,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold),
          tabs: [
            Tab(text: l.t('dashboard')),
            Tab(text: l.t('fields')),
            Tab(text: l.t('lifecycle')),
          ],
        ),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : TabBarView(
            controller: _tabController,
            children: [
              _buildDashboardTab(),
              _buildFieldsTab(),
              _buildLifecycleTab(),
            ],
          ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primaryGreen,
        onPressed: () => _tabController.index == 1 ? _addFieldDialog() : _addExpenseDialog(),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildDashboardTab() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        _buildMetricRow(),
        const SizedBox(height: 14),
        _buildAnalyticsCard(),
        const SizedBox(height: 14),
        _buildExpenseCard(),
        const SizedBox(height: 14),
        _buildTaskCard(),
      ],
    );
  }

  Widget _buildTaskCard() {
    final l = ref.watch(stringsProvider);
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(l.t('tasks'), style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
              const Icon(Icons.calendar_today_rounded, size: 16, color: AppColors.primaryGreen),
            ],
          ),
          const SizedBox(height: 12),
          const _TaskItem(title: 'Watering', subtitle: '4:00 PM - 2 Hours', isDone: true),
          const _TaskItem(title: 'Check Soil pH', subtitle: 'Pending', isDone: false),
          const _TaskItem(title: 'Labor Payment', subtitle: '₹1200 Due', isDone: false),
        ],
      ),
    );
  }

  Widget _buildMetricRow() {
    final l = ref.watch(stringsProvider);
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _buildSmallMetric(l.t('profit'), '₹${_analytics?.netProfit.toStringAsFixed(0) ?? "0"}', AppColors.success)),
            const SizedBox(width: 12),
            Expanded(child: _buildSmallMetric(l.t('roi'), '${_analytics?.roi.toStringAsFixed(1) ?? "0"}%', AppColors.skyBlue)),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: NeuButton(
                label: l.t('log_labor'),
                icon: Icons.people_alt_rounded,
                onPressed: _addLaborDialog,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: NeuButton(
                label: l.t('log_harvest'),
                icon: Icons.shopping_basket_rounded,
                onPressed: _addHarvestDialog,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        NeuButton(
          label: 'Generate Loan Report (PDF)',
          icon: Icons.picture_as_pdf_rounded,
          onPressed: () {
            if (_fields.isNotEmpty && _activeCrop != null && _analytics != null) {
              PdfService().generateLoanReport(
                field: _fields.first,
                crop: _activeCrop!,
                analytics: _analytics!,
              );
            }
          },
        ),
      ],
    );
  }

  Widget _buildSmallMetric(String label, String value, Color color) {
    return GlassCard(
      child: Column(
        children: [
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: color)),
        ],
      ),
    );
  }

  Widget _buildAnalyticsCard() {
    final l = ref.watch(stringsProvider);
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.t('chatbot'), style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 16),
          const ProfitTrendChart(),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _StatItem(label: l.t('revenue'), value: '₹${_analytics?.totalRevenue.toStringAsFixed(0) ?? "0"}'),
              _StatItem(label: l.t('expenses'), value: '₹${_analytics?.totalExpenses.toStringAsFixed(0) ?? "0"}'),
              _StatItem(label: l.t('expected_yield'), value: '${_analytics?.expectedYield.toStringAsFixed(0) ?? "0"}kg'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildExpenseCard() {
    final l = ref.watch(stringsProvider);
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.t('expenses'), style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          ExpensePieChart(breakdown: _analytics?.expenseBreakdown ?? {}),
        ],
      ),
    );
  }

  Widget _buildFieldsTab() {
    if (_fields.isEmpty) return const Center(child: Text('No fields added yet.'));
    return ListView.builder(
      padding: const EdgeInsets.all(18),
      itemCount: _fields.length,
      itemBuilder: (context, index) {
        final f = _fields[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: GlassCard(
            child: Row(
              children: [
                const Icon(Icons.landscape_rounded, color: AppColors.soilBrown, size: 40),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(f.name, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                      Text('${f.sizeAcres} Acres • ${f.soilType}', style: const TextStyle(color: Colors.white70)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
        ).animate().fadeIn(delay: (index * 100).ms).slideX(begin: 0.1, end: 0);
      },
    );
  }

  Widget _buildLifecycleTab() {
    final l = ref.watch(stringsProvider);
    if (_activeCrop == null) return Center(child: Text(l.t('lifecycle')));
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        GlassCard(
          child: Column(
            children: [
              Text(_activeCrop!.cropType, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
              const SizedBox(height: 6),
              Text(l.t('lifecycle'), style: const TextStyle(color: AppColors.primaryGreen, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              _buildTimeline(),
              const SizedBox(height: 20),
              DropdownButton<GrowthStage>(
                value: _activeCrop!.currentStage,
                isExpanded: true,
                onChanged: (v) async {
                  if (v != null) {
                    setState(() {
                      _activeCrop = CropCycle(
                        id: _activeCrop!.id,
                        fieldId: _activeCrop!.fieldId,
                        cropType: _activeCrop!.cropType,
                        sowingDate: _activeCrop!.sowingDate,
                        currentStage: v,
                        ageDays: _activeCrop!.ageDays,
                      );
                    });
                  }
                },
                items: GrowthStage.values.map((s) => DropdownMenuItem(value: s, child: Text(s.toString().split('.').last))).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _buildActivityLog(),
      ],
    );
  }

  Widget _buildTimeline() {
    final stages = GrowthStage.values;
    final currentIdx = stages.indexOf(_activeCrop!.currentStage);
    
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: stages.map((s) {
        final idx = stages.indexOf(s);
        final isActive = idx <= currentIdx;
        return Column(
          children: [
            Container(
              width: 12, height: 12,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isActive ? AppColors.primaryGreen : Colors.white24,
                boxShadow: isActive ? [BoxShadow(color: AppColors.primaryGreen.withValues(alpha: 0.5), blurRadius: 10)] : [],
              ),
            ),
            const SizedBox(height: 8),
            Text(s.toString().split('.').last, style: TextStyle(fontSize: 8, color: isActive ? Colors.white : Colors.white38)),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildActivityLog() {
    final l = ref.watch(stringsProvider);
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.t('recent_activities'), style: const TextStyle(fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          const _ActivityRow(date: 'Oct 12', title: 'Fertilizer Applied', subtitle: 'Urea - 50kg'),
          const _ActivityRow(date: 'Oct 05', title: 'Manual Weeding', subtitle: '3 Workers - 6 hrs'),
          const _ActivityRow(date: 'Sep 28', title: 'Irrigation', subtitle: '4 Hours - Drip'),
        ],
      ),
    );
  }

  Future<void> _addFieldDialog() async {
    final name = TextEditingController();
    final size = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Field'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: name, decoration: const InputDecoration(labelText: 'Field Name (e.g. North Acre)')),
            const SizedBox(height: 10),
            TextField(
              controller: size,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Size (Acres)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryGreen),
            child: const Text('Add'),
          ),
        ],
      ),
    );

    if (ok == true && name.text.isNotEmpty) {
      await _service.createField({
        'name': name.text,
        'size_acres': double.tryParse(size.text) ?? 1.0,
        'soil_type': 'Black Soil',
        'irrigation_type': 'Drip',
      });
      _loadData();
    }
  }

  Future<void> _addExpenseDialog() async {
    final amount = TextEditingController();
    final desc = TextEditingController();
    ExpenseCategory category = ExpenseCategory.Seeds;

    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add Expense'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButton<ExpenseCategory>(
                value: category,
                isExpanded: true,
                onChanged: (v) => setDialogState(() => category = v!),
                items: ExpenseCategory.values.map((e) => DropdownMenuItem(value: e, child: Text(e.toString().split('.').last))).toList(),
              ),
              TextField(
                controller: amount,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Amount (₹)'),
              ),
              TextField(controller: desc, decoration: const InputDecoration(labelText: 'Description')),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryGreen),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (ok == true && _activeCrop != null) {
      await _service.addExpense({
        'crop_cycle_id': _activeCrop!.id,
        'category': category.toString().split('.').last,
        'amount': double.tryParse(amount.text) ?? 0.0,
        'description': desc.text,
        'date': DateTime.now().toIso8601String(),
      });
      _loadData();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Expense saved! Dashboard updated.')),
      );
    }
  }

  Future<void> _addLaborDialog() async {
    final workers = TextEditingController();
    final wage = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Track Labor'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: workers, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Number of Workers')),
            TextField(controller: wage, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Wage per Worker (₹)')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryGreen),
            child: const Text('Log'),
          ),
        ],
      ),
    );

    if (ok == true && _activeCrop != null) {
      await _service.addLabor({
        'crop_cycle_id': _activeCrop!.id,
        'activity_type': 'Manual Work',
        'worker_count': int.tryParse(workers.text) ?? 1,
        'total_wage': (int.tryParse(workers.text) ?? 1) * (double.tryParse(wage.text) ?? 0.0),
        'date': DateTime.now().toIso8601String(),
      });
      _loadData();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Labor logged and expenses updated!')));
    }
  }

  Future<void> _addHarvestDialog() async {
    final yieldKg = TextEditingController();
    final price = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Record Harvest'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: yieldKg, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Total Yield (kg)')),
            TextField(controller: price, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Selling Price (₹/kg)')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryGreen),
            child: const Text('Record'),
          ),
        ],
      ),
    );

    if (ok == true && _activeCrop != null) {
      await _service.addHarvest({
        'crop_cycle_id': _activeCrop!.id,
        'yield_kg': double.tryParse(yieldKg.text) ?? 0.0,
        'selling_price_per_kg': double.tryParse(price.text) ?? 0.0,
        'harvest_date': DateTime.now().toIso8601String(),
      });
      _loadData();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Harvest recorded! Revenue updated.')));
    }
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  const _StatItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.white60)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
      ],
    );
  }
}

class _ActivityRow extends StatelessWidget {
  final String date;
  final String title;
  final String subtitle;
  const _ActivityRow({required this.date, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(6)),
            child: Text(date, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.white70)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskItem extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool isDone;
  const _TaskItem({required this.title, required this.subtitle, required this.isDone});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(isDone ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, 
               color: isDone ? AppColors.success : Colors.white24, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontWeight: FontWeight.bold, decoration: isDone ? TextDecoration.lineThrough : null)),
                Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.white60)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
