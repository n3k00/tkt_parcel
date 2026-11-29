import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_input_decoration.dart';
import '../../../../core/theme/app_spacing.dart';
import '../providers/parcel_form_provider.dart';
import '../providers/parcel_list_provider.dart';
import 'receiver_suggestions.dart';

class ReceiverFields extends ConsumerStatefulWidget {
  const ReceiverFields({super.key, required this.form});

  final ParcelFormState form;

  @override
  ConsumerState<ReceiverFields> createState() => _ReceiverFieldsState();
}

class _ReceiverFieldsState extends ConsumerState<ReceiverFields> {
  late final TextEditingController _name;
  late final TextEditingController _phone;
  final _nameFocus = FocusNode();
  final _phoneFocus = FocusNode();
  Timer? _debounce;
  String _query = '';
  bool _byPhone = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.form.receiverName);
    _phone = TextEditingController(text: widget.form.receiverPhone);
    _nameFocus.addListener(_onFocusChanged);
    _phoneFocus.addListener(_onFocusChanged);
  }

  @override
  void didUpdateWidget(covariant ReceiverFields oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.form.formVersion != oldWidget.form.formVersion) {
      _name.text = widget.form.receiverName;
      _phone.text = widget.form.receiverPhone;
      _debounce?.cancel();
      _query = '';
    }
  }

  void _onFocusChanged() {
    if (!_nameFocus.hasFocus && !_phoneFocus.hasFocus) {
      _hideSuggestions();
    }
  }

  void _hideSuggestions() {
    _debounce?.cancel();
    if (mounted && _query.isNotEmpty) setState(() => _query = '');
  }

  void _onChanged(String value, {required bool byPhone}) {
    final form = ref.read(parcelFormProvider.notifier);
    if (byPhone) {
      form.updateReceiverPhone(value);
    } else {
      form.updateReceiverName(value);
    }
    _debounce?.cancel();
    setState(() => _query = '');
    _debounce = Timer(const Duration(milliseconds: 250), () {
      if (mounted) {
        setState(() {
          _query = value;
          _byPhone = byPhone;
        });
      }
    });
  }

  void _select(ReceiverSuggestion suggestion) {
    _debounce?.cancel();
    _name.text = suggestion.name;
    _phone.text = suggestion.phone;
    final form = ref.read(parcelFormProvider.notifier);
    form.updateReceiverName(suggestion.name);
    form.updateReceiverPhone(suggestion.phone);
    _nameFocus.unfocus();
    _phoneFocus.unfocus();
    _hideSuggestions();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _nameFocus.removeListener(_onFocusChanged);
    _phoneFocus.removeListener(_onFocusChanged);
    _nameFocus.dispose();
    _phoneFocus.dispose();
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final history = ref.watch(branchParcelHistoryProvider).value ?? const [];
    final suggestions = receiverSuggestions(history, _query, byPhone: _byPhone);
    return Column(
      children: [
        TextFormField(
          controller: _name,
          focusNode: _nameFocus,
          onChanged: (value) => _onChanged(value, byPhone: false),
          decoration: AppInputDecoration.basic(
            label: 'Receiver Name',
            hint: 'Enter receiver name',
            prefixIcon: const Icon(Icons.person_2_outlined),
          ).copyWith(errorText: widget.form.fieldErrors['receiverName']),
        ),
        const SizedBox(height: AppSpacing.md),
        TextFormField(
          controller: _phone,
          focusNode: _phoneFocus,
          keyboardType: TextInputType.phone,
          onChanged: (value) => _onChanged(value, byPhone: true),
          decoration: AppInputDecoration.basic(
            label: 'Receiver Phone',
            hint: 'Enter receiver phone',
            prefixIcon: const Icon(Icons.phone_in_talk_outlined),
          ).copyWith(errorText: widget.form.fieldErrors['receiverPhone']),
        ),
        if (suggestions.isNotEmpty &&
            (_byPhone ? _phoneFocus.hasFocus : _nameFocus.hasFocus))
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Material(
              color: Theme.of(context).colorScheme.surface,
              elevation: 2,
              child: Column(
                children: [
                  for (final suggestion in suggestions)
                    ListTile(
                      dense: true,
                      title: Text(suggestion.name),
                      subtitle: Text(suggestion.phone),
                      onTap: () => _select(suggestion),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
