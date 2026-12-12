import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/utils/date_format.dart';
import '../core/utils/validators.dart';
import '../core/widgets/custom_text_field.dart';
import '../core/widgets/image_picker_sheet.dart';
import '../core/widgets/loan_image.dart';
import '../core/widgets/primary_button.dart';
import '../models/loan_item.dart';
import '../providers/loan_provider.dart';

class AddItemScreen extends StatefulWidget {
  const AddItemScreen({super.key});

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _person = TextEditingController();
  final _date = TextEditingController();

  LoanType _type = LoanType.lent; // Lend = "Give this to me"
  DateTime? _dueDate;
  String? _image;
  bool _isSaving = false;

  @override
  void dispose() {
    _name.dispose();
    _person.dispose();
    _date.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) {
      setState(() {
        _dueDate = picked;
        _date.text = formatDate(picked);
      });
    }
  }

  Future<void> _pickImage() async {
    final path = await pickLoanImage(context, selected: _image);
    if (path != null) setState(() => _image = path);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;
    setState(() => _isSaving = true);

    try {
      await context.read<LoanProvider>().add(
        title: _name.text,
        contact: _person.text,
        type: _type,
        dueDate: _dueDate!,
        imageAsset: _image ?? 'assets/images/1.png',
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Item added')));
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  Widget _typeOption(String label, LoanType value, BorderRadius radius) {
    final selected = _type == value;
    return Expanded(
      child: GestureDetector(
        onTap: _isSaving ? null : () => setState(() => _type = value),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFEFE7F8) : Colors.transparent,
            borderRadius: radius,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (selected) ...[
                const Icon(Icons.check, size: 18, color: Color(0xFF6B4FA0)),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: selected ? const Color(0xFF6B4FA0) : Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAF8FC),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: _isSaving ? null : () => Navigator.pop(context),
        ),
        title: const Text(
          'Add an item',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Stack(
                  children: [
                    GestureDetector(
                      onTap: _isSaving ? null : _pickImage,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: _image != null
                            ? LoanImage(
                          _image!,
                          height: 190,
                          width: double.infinity,
                        )
                            : Container(
                          height: 190,
                          width: double.infinity,
                          color: const Color(0xFFEFE7F8),
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.add_photo_alternate_outlined,
                                size: 44,
                                color: Color(0xFF6B4FA0),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Tap to add photo',
                                style: TextStyle(
                                  color: Color(0xFF6B4FA0),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 4,
                      right: 4,
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          color: Color(0xFF6B4FA0),
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          icon: const Icon(Icons.edit,
                              color: Colors.white, size: 20),
                          onPressed: _isSaving ? null : _pickImage,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                CustomTextField(
                  controller: _name,
                  labelText: 'Item name',
                  hintText: 'Item name',
                  prefixIcon: const Icon(Icons.search, color: Colors.black54),
                  enabled: !_isSaving,
                  validator: (v) => Validators.required(v, 'Item name'),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _person,
                  labelText: 'Contact person',
                  hintText: 'Contact person',
                  prefixIcon:
                  const Icon(Icons.person_outline, color: Colors.black54),
                  enabled: !_isSaving,
                  validator: (v) => Validators.required(v, 'Contact person'),
                ),
                const SizedBox(height: 16),
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade400),
                    borderRadius: BorderRadius.circular(4),
                    color: Colors.white,
                  ),
                  child: Row(
                    children: [
                      _typeOption(
                        'Lend',
                        LoanType.lent,
                        const BorderRadius.horizontal(left: Radius.circular(4)),
                      ),
                      Container(
                          width: 1, height: 48, color: Colors.grey.shade400),
                      _typeOption(
                        'Borrow',
                        LoanType.borrowed,
                        const BorderRadius.horizontal(
                            right: Radius.circular(4)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _date,
                  labelText: 'Return date',
                  hintText: 'DD.MM.YYYY',
                  prefixIcon: const Icon(Icons.calendar_today_outlined,
                      color: Colors.black54),
                  readOnly: true,
                  enabled: !_isSaving,
                  onTap: _pickDate,
                  validator: (v) => Validators.required(v, 'Return date'),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: PrimaryButton(
            text: 'Save',
            isLoading: _isSaving,
            onPressed: _isSaving ? null : _save,
          ),
        ),
      ),
    );
  }
}