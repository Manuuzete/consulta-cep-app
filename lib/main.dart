import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const ConsultaCepApp());
}

class ConsultaCepApp extends StatelessWidget {
  const ConsultaCepApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Consulta de CEP',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _cepController = TextEditingController();
  final TextEditingController _logradouroController = TextEditingController();
  final TextEditingController _bairroController = TextEditingController();
  final TextEditingController _localidadeController = TextEditingController();
  final TextEditingController _ufController = TextEditingController();

  bool _carregando = false;

  Future<void> _consultarCep() async {
    final cepLimpo = _cepController.text.replaceAll(RegExp(r'[^0-9]'), '');

    if (cepLimpo.length != 8) {
      _mostrarMensagem('Digite um CEP válido com 8 números.');
      return;
    }

    setState(() {
      _carregando = true;
    });

    FocusScope.of(context).unfocus();

    try {
      final url = Uri.https('viacep.com.br', '/ws/$cepLimpo/json/');
      final resposta = await http.get(url);

      if (resposta.statusCode == 200) {
        final Map<String, dynamic> dados = jsonDecode(resposta.body);

        if (dados.containsKey('erro') && dados['erro'] == true) {
          _limparCampos();
          _mostrarMensagem('CEP não encontrado.');
        } else {
          setState(() {
            _logradouroController.text = dados['logradouro'] ?? '';
            _bairroController.text = dados['bairro'] ?? '';
            _localidadeController.text = dados['localidade'] ?? '';
            _ufController.text = dados['uf'] ?? '';
          });
        }
      } else {
        _mostrarMensagem('Erro ao consultar o servidor (${resposta.statusCode}).');
      }
    } catch (e) {
      _mostrarMensagem('Falha na conexão. Verifique sua internet.');
    } finally {
      setState(() {
        _carregando = false;
      });
    }
  }

  void _limparCampos() {
    setState(() {
      _logradouroController.clear();
      _bairroController.clear();
      _localidadeController.clear();
      _ufController.clear();
    });
  }

  void _mostrarMensagem(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(texto),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    _cepController.dispose();
    _logradouroController.dispose();
    _bairroController.dispose();
    _localidadeController.dispose();
    _ufController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Consulta de CEP'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Encontre um endereço',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _cepController,
              keyboardType: TextInputType.number,
              maxLength: 8,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'CEP',
                hintText: 'Ex: 01001000',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onSubmitted: (_) => _consultarCep(),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _carregando ? null : _consultarCep,
              icon: _carregando
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.location_on),
              label: Text(_carregando ? 'Buscando...' : 'Consultar'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Divider(),
            ),
            TextField(
              controller: _logradouroController,
              decoration: const InputDecoration(
                labelText: 'Logradouro',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _bairroController,
              decoration: const InputDecoration(
                labelText: 'Bairro',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: _localidadeController,
                    decoration: const InputDecoration(
                      labelText: 'Localidade',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 1,
                  child: TextField(
                    controller: _ufController,
                    maxLength: 2,
                    decoration: const InputDecoration(
                      labelText: 'UF',
                      counterText: '',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
