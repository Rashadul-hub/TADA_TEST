import 'package:flutter/material.dart';
import '../config/typography.dart';
import '../models/public_segment_cost.dart';
import '../services/core/notification_service.dart';
import '../config/theme.dart';

/// Reusable widget for entering multiple public transport costs
/// Used in Public Mode end visit dialog and Mixed Mode dialogs
class PublicCostEntryWidget extends StatefulWidget {
  final List<PublicSegmentCost> initialCosts;
  final ValueChanged<List<PublicSegmentCost>> onCostsChanged;

  const PublicCostEntryWidget({
    Key? key,
    required this.initialCosts,
    required this.onCostsChanged,
  }) : super(key: key);

  @override
  State<PublicCostEntryWidget> createState() => _PublicCostEntryWidgetState();
}

class _PublicCostEntryWidgetState extends State<PublicCostEntryWidget> {
  late List<PublicSegmentCost> _costs;
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  bool _isAddingCost = false;

  @override
  void initState() {
    super.initState();
    _costs = List.from(widget.initialCosts);
  }

  void _addCost() {
    // Validate amount
    final amount = double.tryParse(_amountController.text);
    if (!PublicSegmentCost.isValidAmount(amount)) {
      NotificationService().showError('Please enter a valid amount greater than 0');
      return;
    }

    // Validate description
    final description = _descriptionController.text.trim();
    if (!PublicSegmentCost.isValidDescription(description)) {
      NotificationService().showError('Please enter a description');
      return;
    }

    // Add cost
    final cost = PublicSegmentCost(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      amount: amount!,
      description: description,
      timestamp: DateTime.now(),
    );

    setState(() {
      _costs.add(cost);
      _amountController.clear();
      _descriptionController.clear();
      _isAddingCost = false;
    });

    widget.onCostsChanged(_costs);
  }

  void _removeCost(String id) {
    setState(() {
      _costs.removeWhere((cost) => cost.id == id);
    });
    widget.onCostsChanged(_costs);
  }

  double get _totalCost => _costs.fold(0.0, (sum, cost) => sum + cost.amount);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Row(
          children: [
            Icon(Icons.payments_outlined, size: 20, color: AppTheme.primary),
            const SizedBox(width: 8),
            Text(
              'Public Transport Costs',
              style: AppTypography.titleSmall(context, weight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Cost entries list
        if (_costs.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Column(
              children: [
                ..._costs.map((cost) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              cost.description,
                              style: AppTypography.bodyMedium(context, weight: FontWeight.w600),
                            ),
                            Text(
                              '৳${cost.amount.toStringAsFixed(2)}',
                              style: AppTypography.bodySmall(context, color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close, size: 18, color: Colors.red[400]),
                        onPressed: () => _removeCost(cost.id),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                )),
                const Divider(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total',
                      style: AppTypography.bodyMedium(context, weight: FontWeight.bold),
                    ),
                    Text(
                      '৳${_totalCost.toStringAsFixed(2)}',
                      style: AppTypography.bodyMedium(context, weight: FontWeight.bold, color: AppTheme.primary),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],

        // Add cost button or form
        if (!_isAddingCost)
          OutlinedButton.icon(
            onPressed: () => setState(() => _isAddingCost = true),
            icon: const Icon(Icons.add, size: 18),
            label: Text(_costs.isEmpty ? 'Add Travel Cost' : 'Add Another Cost'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.primary,
              side: BorderSide(color: AppTheme.primary),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          )
        else
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue[200]!),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Amount (BDT)',
                  style: AppTypography.bodySmall(context, weight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    hintText: 'e.g., 120',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Description',
                  style: AppTypography.bodySmall(context, weight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _descriptionController,
                  decoration: InputDecoration(
                    hintText: 'e.g., Bus fare',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () {
                          setState(() {
                            _amountController.clear();
                            _descriptionController.clear();
                            _isAddingCost = false;
                          });
                        },
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _addCost,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text('Add',style: TextStyle(color: Colors.white),),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}
