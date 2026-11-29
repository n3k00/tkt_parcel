import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_input_decoration.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../providers/parcel_repository_provider.dart';
import '../../../auth/providers/auth_provider.dart';
import '../providers/parcel_form_provider.dart';

class ReceiverFields extends ConsumerStatefulWidget {
  const ReceiverFields({
    super.key,
    required this.form,
    required this.accountId,
  });

  final ParcelFormState form;
  final String? accountId;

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
  int _searchVersion = 0;
  List<({String name, String phone})> _suggestions = const [];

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
    if (widget.accountId != oldWidget.accountId ||
        widget.form.formVersion != oldWidget.form.formVersion) {
      _name.text = widget.accountId != oldWidget.accountId
          ? ''
          : widget.form.receiverName;
      _phone.text = widget.accountId != oldWidget.accountId
          ? ''
          : widget.form.receiverPhone;
      _debounce?.cancel();
      _searchVersion++;
      _query = '';
      _suggestions = const [];
    }
  }

  void _onFocusChanged() {
    if (!_nameFocus.hasFocus && !_phoneFocus.hasFocus) {
      _hideSuggestions();
    }
  }

  void _hideSuggestions() {
    _debounce?.cancel();
    _searchVersion++;
    if (mounted && (_query.isNotEmpty || _suggestions.isNotEmpty)) {
      setState(() {
        _query = '';
        _suggestions = const [];
      });
    }
  }

  void _onChanged(String value, {required bool byPhone}) {
    final form = ref.read(parcelFormProvider.notifier);
    if (byPhone) {
      form.updateReceiverPhone(value);
    } else {
      form.updateReceiverName(value);
    }
    _debounce?.cancel();
    final version = ++_searchVersion;
    setState(() => _suggestions = const []);
    _debounce = Timer(
      const Duration(milliseconds: 250),
      () => _search(value, byPhone: byPhone, version: version),
    );
  }

  Future<void> _search(
    String value, {
    required bool byPhone,
    required int version,
  }) async {
    final term = byPhone ? value.replaceAll(RegExp(r'\D'), '') : value.trim();
    if (term.length < 3) return;
    final accountId = widget.accountId;
    try {
      final profile = await ref.read(staffProfileProvider.future);
      if (!mounted ||
          accountId != widget.accountId ||
          profile == null ||
          !profile.isActive ||
          profile.userId != accountId ||
          version != _searchVersion) {
        return;
      }
      final results = await ref
          .read(parcelRepositoryProvider)
          .findReceivers(
            query: value,
            byPhone: byPhone,
            isAdmin: profile.isAdmin,
            branchId: profile.branchId,
            cityCode: profile.branchCityCode,
          );
      if (mounted &&
          accountId == widget.accountId &&
          version == _searchVersion) {
        setState(() {
          _query = value;
          _byPhone = byPhone;
          _suggestions = results;
        });
      }
    } catch (_) {
      // Suggestions are optional; form entry must continue if local lookup fails.
    }
  }

  void _select(({String name, String phone}) suggestion) {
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
        if (_suggestions.isNotEmpty &&
            (_byPhone ? _phoneFocus.hasFocus : _nameFocus.hasFocus))
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Material(
              color: Theme.of(context).colorScheme.surface,
              elevation: 2,
              child: Column(
                children: [
                  for (final suggestion in _suggestions)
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
