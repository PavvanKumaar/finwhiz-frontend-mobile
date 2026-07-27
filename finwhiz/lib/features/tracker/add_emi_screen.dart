
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/models/tracker_models.dart';
import '../../core/providers/tracker_provider.dart';

class AddEmiScreen extends StatefulWidget {
const AddEmiScreen({super.key});

@override
State<AddEmiScreen> createState() => _AddEmiScreenState();
}

class _AddEmiScreenState extends State<AddEmiScreen> {
final _formKey = GlobalKey<FormState>();

final _loanNameController = TextEditingController();
final _totalAmountController = TextEditingController();
final _emiAmountController = TextEditingController();
final _interestController = TextEditingController();
final _termController = TextEditingController();

DateTime? _startDate;
bool _isSaving = false;

@override
void dispose() {
_loanNameController.dispose();
_totalAmountController.dispose();
_emiAmountController.dispose();
_interestController.dispose();
_termController.dispose();
super.dispose();
}

Future<void> _pickDate() async {
final picked = await showDatePicker(
context: context,
initialDate: DateTime.now(),
firstDate: DateTime(2010),
lastDate: DateTime(2050),
);

if (picked != null) {
setState(() {
_startDate = picked;
});
}
}

Future<void> _saveEmi() async {
if (!_formKey.currentState!.validate()) return;

final provider =
Provider.of<TrackerProvider>(context, listen: false);

setState(() => _isSaving = true);
try {
  await provider.addLoan(
    loanName: _loanNameController.text.trim(),
    principalAmount: double.tryParse(_totalAmountController.text) ?? 0,
    interestRate: double.tryParse(_interestController.text) ?? 0,
    tenureMonths: int.tryParse(_termController.text) ?? 12,
    emiAmount: double.tryParse(_emiAmountController.text) ?? 0,
    startDate: _startDate ?? DateTime.now(),
  );
  if (mounted) context.pop();
} catch (e) {
  if (mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(e.toString())),
    );
  }
} finally {
  if (mounted) setState(() => _isSaving = false);
}
}

@override
Widget build(BuildContext context) {
return Scaffold(
backgroundColor: TrackerColors.background,
appBar: AppBar(
elevation: 0,
backgroundColor: TrackerColors.surfaceLowest,
leading: IconButton(
icon: const Icon(Icons.arrow_back),
onPressed: () => context.pop(),
),
title: const Text(
'Add New EMI',
style: TextStyle(
fontWeight: FontWeight.w600,
),
),
),
bottomNavigationBar: Container(
padding: const EdgeInsets.all(16),
decoration: BoxDecoration(
color: TrackerColors.surfaceLowest,
border: Border(
top: BorderSide(
color: TrackerColors.outlineVariant,
),
),
),
child: SafeArea(
child: SizedBox(
height: 56,
child: ElevatedButton.icon(
onPressed: _isSaving ? null : _saveEmi,
icon: _isSaving
    ? const SizedBox(
        height: 18,
        width: 18,
        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
      )
    : const Icon(Icons.add_circle),
label: Text(
_isSaving ? 'Saving...' : 'Add to Active EMIs',
),
style: ElevatedButton.styleFrom(
backgroundColor:
TrackerColors.primary,
foregroundColor: Colors.white,
shape: RoundedRectangleBorder(
borderRadius:
BorderRadius.circular(12),
),
),
),
),
),
),
body: SingleChildScrollView(
padding: const EdgeInsets.fromLTRB(
20,
24,
20,
120,
),
child: Form(
key: _formKey,
child: Column(
crossAxisAlignment:
CrossAxisAlignment.start,
children: [
const Text(
'Loan Details',
style: TextStyle(
fontSize: 28,
fontWeight: FontWeight.bold,
color: TrackerColors.primary,
),
),
const SizedBox(height: 8),
const Text(
'Enter your installment details to track your repayment progress and monitor your financial health.',
style: TextStyle(
fontSize: 16,
color:
TrackerColors.onSurfaceVariant,
),
),
const SizedBox(height: 32),

_buildField(
label: 'Loan Name',
controller: _loanNameController,
hint:
'e.g., Home Mortgage, Car Loan',
icon: Icons.description,
),

const SizedBox(height: 20),

Row(
children: [
Expanded(
child: _buildField(
label: 'Total Loan Amount',
controller:
_totalAmountController,
hint: '0.00',
keyboard:
TextInputType.number,
prefix: '\$',
),
),
const SizedBox(width: 16),
Expanded(
child: _buildField(
label: 'Monthly EMI Amount',
controller:
_emiAmountController,
hint: '0.00',
keyboard:
TextInputType.number,
prefix: '\$',
),
),
],
),

const SizedBox(height: 20),

Row(
children: [
Expanded(
child: _buildField(
label: 'Interest Rate (%)',
controller:
_interestController,
hint: '0.0',
keyboard:
TextInputType.number,
suffix: '%',
),
),
const SizedBox(width: 16),
Expanded(
child: _buildField(
label: 'Loan Term (Months)',
controller:
_termController,
hint: '36',
keyboard:
TextInputType.number,
),
),
],
),

const SizedBox(height: 20),

const Text(
'START DATE',
style: TextStyle(
fontSize: 12,
fontWeight: FontWeight.w600,
color:
TrackerColors.onSurfaceVariant,
letterSpacing: 1,
),
),
const SizedBox(height: 8),

InkWell(
onTap: _pickDate,
child: Container(
height: 56,
padding:
const EdgeInsets.symmetric(
horizontal: 16,
),
decoration: BoxDecoration(
color:
TrackerColors.surfaceLowest,
borderRadius:
BorderRadius.circular(12),
border: Border.all(
color: TrackerColors
    .outlineVariant,
),
),
child: Row(
children: [
const Icon(
Icons.calendar_today,
color:
TrackerColors.primary,
),
const SizedBox(width: 12),
Text(
_startDate == null
? 'Select Date'
    : '${_startDate!.day}/${_startDate!.month}/${_startDate!.year}',
style: const TextStyle(
fontSize: 15,
),
),
],
),
),
),
],
),
),
),
);
}

Widget _buildField({
required String label,
required TextEditingController controller,
String? hint,
IconData? icon,
String? prefix,
String? suffix,
TextInputType? keyboard,
}) {
return Column(
crossAxisAlignment:
CrossAxisAlignment.start,
children: [
Text(
label.toUpperCase(),
style: const TextStyle(
fontSize: 12,
fontWeight: FontWeight.w600,
color:
TrackerColors.onSurfaceVariant,
letterSpacing: 1,
),
),
const SizedBox(height: 8),
TextFormField(
controller: controller,
keyboardType: keyboard,
validator: (value) {
if (value == null ||
value.trim().isEmpty) {
return 'Required';
}
return null;
},
decoration: InputDecoration(
hintText: hint,
prefixText: prefix,
suffixText: suffix,
prefixIcon:
icon != null ? Icon(icon) : null,
filled: true,
fillColor:
TrackerColors.surfaceLowest,
border: OutlineInputBorder(
borderRadius:
BorderRadius.circular(12),
),
enabledBorder:
OutlineInputBorder(
borderRadius:
BorderRadius.circular(12),
borderSide: BorderSide(
color: TrackerColors
    .outlineVariant,
),
),
),
),
],
);
}
}

