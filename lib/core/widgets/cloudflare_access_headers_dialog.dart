import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../design/modal.dart';
import '../design/tokens.dart';

class CloudflareAccessHeadersDialog extends StatefulWidget {
  const CloudflareAccessHeadersDialog({
    required this.initialHeaders,
    super.key,
  });

  final Map<String, String> initialHeaders;

  @override
  State<CloudflareAccessHeadersDialog> createState() =>
      _CloudflareAccessHeadersDialogState();
}

class _CloudflareAccessHeadersDialogState
    extends State<CloudflareAccessHeadersDialog> {
  late List<TextEditingController> _keyControllers;
  late List<TextEditingController> _valueControllers;
  late List<bool> _isNew;

  @override
  void initState() {
    super.initState();
    _keyControllers = [];
    _valueControllers = [];
    _isNew = [];
    widget.initialHeaders.forEach((key, value) {
      _keyControllers.add(TextEditingController(text: key));
      _valueControllers.add(TextEditingController(text: value));
      _isNew.add(false);
    });
  }

  @override
  void dispose() {
    for (var controller in _keyControllers) {
      controller.dispose();
    }
    for (var controller in _valueControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _addHeaderField() {
    setState(() {
      _keyControllers.add(TextEditingController());
      _valueControllers.add(TextEditingController());
      _isNew.add(true);
    });
  }

  void _removeHeaderField(int index) {
    setState(() {
      _keyControllers[index].dispose();
      _valueControllers[index].dispose();
      _keyControllers.removeAt(index);
      _valueControllers.removeAt(index);
      _isNew.removeAt(index);
    });
  }

  Map<String, String> _getHeaders() {
    final headers = <String, String>{};
    for (int i = 0; i < _keyControllers.length; i++) {
      final key = _keyControllers[i].text.trim();
      final value = _valueControllers[i].text.trim();
      if (key.isNotEmpty) {
        headers[key] = value;
      }
    }
    return headers;
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    return HermesDialog(
      title: Text(strings.brwCloudflareAccessHeaders),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: _keyControllers.length,
          itemBuilder: (context, index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: HermesSpace.x2),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _keyControllers[index],
                      decoration: InputDecoration(
                        labelText: strings.commonKey,
                        hintText: 'X-Custom-Header',
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: HermesSpace.x2),
                  Expanded(
                    child: TextField(
                      controller: _valueControllers[index],
                      decoration: InputDecoration(
                        labelText: strings.commonValue,
                        hintText: 'value',
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => _removeHeaderField(index),
                  ),
                ],
              ),
            );
          },
        ),
      ),
      actions: [
        HermesDialogAction(
          label: strings.commonAdd,
          onPressed: _addHeaderField,
          style: HermesDialogActionStyle.primary,
        ),
        HermesDialogAction(
          label: strings.commonCancel,
          onPressed: () => Navigator.of(context).pop(),
          style: HermesDialogActionStyle.cancel,
        ),
        HermesDialogAction(
          label: strings.commonSave,
          onPressed: () => Navigator.of(context).pop(_getHeaders()),
          style: HermesDialogActionStyle.primary,
        ),
      ],
    );
  }
}
