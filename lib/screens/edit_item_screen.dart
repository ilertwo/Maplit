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

class EditItemScreen extends StatefulWidget {
  final String itemId;

  const EditItemScreen({super.key, required this.itemId});

  @override
  State<EditItemScreen> createState() => _EditItemScreenState();
}

class _EditItemScreenState extends State<EditItemScreen> {
  final _formKey = GlobalKey<FormState>();
  late final LoanItem _item;
  late final TextEditingController _name;
  late final TextEditingController _person;
  late final TextEditingController _date;
  late DateTime _dueDate;
  late String _image;

  @override
  void initState() {
    super.initState();
    _item = context.read<LoanProvider>().byId(widget.itemId)!;
    _name = TextEditingController(text: _item.title);
    _person = TextEditingController(text: _item.contact);
    _dueDate = _item.dueDate;
    _date = TextEditingController(text: formatDate(_dueDate));
    _image = _item.imageUrl;
  }

  @override
  void dispose() {
    _name.dispose();
    _person.dispose();
    _date.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(DateTime.now().year + 5),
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
    if (!_formKey.currentState!.validate()) return;
    await context.read<LoanProvider>().update(
      _item.copyWith(
        title: _name.text.trim(),
        contact: _person.text.trim(),
        dueDate: _dueDate,
        imageUrl: _image,
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Item updated')));
    Navigator.pop(context);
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
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Edit item',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.black87),
            onPressed: () {},
          ),
        ],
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
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child:
                      LoanImage(_image, height: 190, width: double.infinity),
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
                          onPressed: _pickImage,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                CustomTextField(
                  controller: _name,
                  labelText: 'Item name',
                  hintText: 'Enter item name',
                  prefixIcon: const Icon(Icons.search, color: Colors.black54),
                  validator: (v) => Validators.required(v, 'Item name'),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _person,
                  labelText: 'Contact person',
                  hintText: 'Enter contact name',
                  prefixIcon:
                  const Icon(Icons.person_outline, color: Colors.black54),
                  validator: (v) => Validators.required(v, 'Contact person'),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _date,
                  labelText: 'Return date',
                  hintText: 'DD.MM.YYYY',
                  prefixIcon: const Icon(Icons.calendar_today_outlined,
                      color: Colors.black54),
                  readOnly: true,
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
          child: PrimaryButton(text: 'Save', onPressed: _save),
        ),
      ),
    );
  }
}