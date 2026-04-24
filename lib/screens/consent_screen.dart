import 'package:flutter/material.dart';

class ConsentScreen extends StatefulWidget {
  const ConsentScreen({
    super.key,
    required this.onAccepted,
  });

  final Future<void> Function() onAccepted;

  @override
  State<ConsentScreen> createState() => _ConsentScreenState();
}

class _ConsentScreenState extends State<ConsentScreen> {
  bool _checked = false;
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'KVKK ve Acik Riza',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              const Text(
                'Sakin Kal; konum, sensor ve mood verilerini yalnizca panik destek ozellikleri icin cihazinda isler. '
                'Acil kisi bilgisi sifreli depolamada saklanir. Reklam veya pazarlama amacli veri toplanmaz.',
              ),
              const SizedBox(height: 12),
              const Text(
                'Kullanima devam ederek bu aydinlatma metnini okudugunu ve acik rizani verdigini onaylarsin.',
              ),
              const SizedBox(height: 16),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _checked,
                onChanged: (value) {
                  setState(() {
                    _checked = value ?? false;
                  });
                },
                title: const Text('KVKK aydinlatma metnini okudum ve kabul ediyorum.'),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton(
                  onPressed: !_checked || _busy
                      ? null
                      : () async {
                          setState(() {
                            _busy = true;
                          });
                          await widget.onAccepted();
                          if (!mounted) {
                            return;
                          }
                          setState(() {
                            _busy = false;
                          });
                        },
                  child: Text(_busy ? 'Kaydediliyor...' : 'Kabul Et ve Devam Et'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
