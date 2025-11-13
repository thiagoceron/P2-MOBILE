import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; 
import 'package:jogos/database/helper/jogo_helper.dart';
import 'package:jogos/model/jogo_model.dart';
import 'package:jogos/view/components/my_dropdown.dart'; 
import 'package:jogos/view/components/my_text.dart'; 

List<String> opcoesStatus = [
  "Jogando",
  "Concluído",
  "Na Fila (Backlog)",
  "Platinado",
  "Desinstalado",
];
List<String> opcoesPlataforma = [
  "PC (Steam)",
  "PC (Epic)",
  "PlayStation 5",
  "Xbox Series X",
  "Nintendo Switch",
  "Mobile",
];

class JogoPage extends StatefulWidget {
  final Jogo? jogo; //editavel ou novo
  JogoPage({Key? key, this.jogo}) : super(key: key);

  @override
  State<JogoPage> createState() => _JogoPageState();
}

class _JogoPageState extends State<JogoPage> {
  Jogo? _jogoEditado; 
  final JogoHelper _helper = JogoHelper();
  final _controladorTitulo = TextEditingController();
  final _controladorDesenvolvedora = TextEditingController();
  final _controladorUrlImagem = TextEditingController();
  final _controladorAnoLancamento = TextEditingController();
  final _controladorDescricao = TextEditingController();
  String? _statusSelecionado;
  String? _plataformaSelecionada;
  bool _carregando = false; 
  String? _erroTitulo;
  String? _erroDesenvolvedora;
  String? _erroUrlImagem;
  String? _erroAnoLancamento;
  String? _erroDescricao;
  String? _erroStatus;
  String? _erroPlataforma;

  @override
  void initState() {
    super.initState();
    if (widget.jogo == null) { //verifica se é edição ou criação
      _jogoEditado = Jogo(
        titulo: "",
        desenvolvedora: "",
        urlImagem: "",
        anoLancamento: DateTime.now().year,
        descricao: "",
        status: opcoesStatus.first,
        plataforma: opcoesPlataforma.first,
      );
      _statusSelecionado = opcoesStatus.first;
      _plataformaSelecionada = opcoesPlataforma.first;
    } else {
      _jogoEditado = widget.jogo;   //copia o jogo recebido para _jogoEditado
      _controladorTitulo.text = _jogoEditado?.titulo ?? "";
      _controladorDesenvolvedora.text = _jogoEditado?.desenvolvedora ?? "";
      _controladorUrlImagem.text = _jogoEditado?.urlImagem ?? "";
      _controladorAnoLancamento.text =
          _jogoEditado?.anoLancamento.toString() ?? "";
      _controladorDescricao.text = _jogoEditado?.descricao ?? "";
      _statusSelecionado = _jogoEditado?.status;
      _plataformaSelecionada = _jogoEditado?.plataforma;
    }
  }

  void _limparErros() {
    setState(() {
      _erroTitulo = null;
      _erroDesenvolvedora = null;
      _erroUrlImagem = null;
      _erroAnoLancamento = null;
      _erroDescricao = null;
      _erroStatus = null;
      _erroPlataforma = null;
    });
  }

  bool _validarCampos() {
    _limparErros();
    bool temErro = false;
    if (_controladorTitulo.text.isEmpty) {
      setState(() => _erroTitulo = "O Título é obrigatório.");
      temErro = true;
    }
    if (_controladorDesenvolvedora.text.isEmpty) {
      setState(() => _erroDesenvolvedora = "A Desenvolvedora é obrigatória.");
      temErro = true;
    }
    if (_controladorUrlImagem.text.isEmpty) {
      setState(() => _erroUrlImagem = "A URL da Imagem é obrigatória.");
      temErro = true;
    }
    if (_controladorDescricao.text.isEmpty) {
      setState(() => _erroDescricao = "A Descrição é obrigatória.");
      temErro = true;
    }
    if (_statusSelecionado == null) {
      setState(() => _erroStatus = "Selecione um status.");
      temErro = true;
    }
    if (_plataformaSelecionada == null) {
      setState(() => _erroPlataforma = "Selecione uma plataforma.");
      temErro = true;
    }

    final anoTexto = _controladorAnoLancamento.text;
    if (anoTexto.isEmpty) {
      setState(() => _erroAnoLancamento = "O Ano é obrigatório.");
      temErro = true;
    } else {
      final ano = int.tryParse(anoTexto);
      if (ano == null || anoTexto.length != 4 || ano < 1950 || ano > 2025) {
        setState(() => _erroAnoLancamento = "Insira um ano válido (Até o ano Atual");
        temErro = true;
      }
    }
    return !temErro; 
  }

  Future<void> _salvarJogo() async {
    setState(() => _carregando = true); 
    if (!_validarCampos()) {
      setState(() => _carregando = false); 
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Por favor, corrija os campos em vermelho."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    //att os objetos
    _jogoEditado?.titulo = _controladorTitulo.text;
    _jogoEditado?.desenvolvedora = _controladorDesenvolvedora.text;
    _jogoEditado?.urlImagem = _controladorUrlImagem.text;
    _jogoEditado?.anoLancamento = int.parse(_controladorAnoLancamento.text);
    _jogoEditado?.descricao = _controladorDescricao.text;
    _jogoEditado?.status = _statusSelecionado!;
    _jogoEditado?.plataforma = _plataformaSelecionada!;

    if (_jogoEditado?.id != null) {
      await _helper.atualizarJogo(_jogoEditado!);
    } else {
      await _helper.salvarJogo(_jogoEditado!);
    }

    setState(() => _carregando = false); 
    if (mounted) Navigator.pop(context, _jogoEditado);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blueGrey[900],
      appBar: AppBar(
        backgroundColor: Colors.grey[900],
        title: Text(
          _jogoEditado?.titulo.isEmpty ?? true
              ? "Novo Jogo"
              : _jogoEditado!.titulo,
        ),
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        iconTheme: IconThemeData(color: Colors.white),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _carregando ? null : _salvarJogo,
        backgroundColor: _carregando ? Colors.grey : Colors.blueAccent,
        //ícone de salvar ou um indicador de progresso
        child: _carregando
            ? CircularProgressIndicator(color: Colors.white)
            : Icon(Icons.save, color: Colors.white),
      ),
      body: SingleChildScrollView( //scroll se o teclado cobrir a tela
        padding: EdgeInsets.all(15.0),
        child: Column(
          children: <Widget>[
            MyText(
              controlador: _controladorTitulo,
              textoLabel: "Título",
              textoErro: _erroTitulo, 
              icone: Icons.title,
            ),
            SizedBox(height: 10),
            MyText(
              controlador: _controladorDesenvolvedora,
              textoLabel: "Desenvolvedora",
              textoErro: _erroDesenvolvedora,
              icone: Icons.business_center,
            ),
            SizedBox(height: 10),
            MyText(
              controlador: _controladorUrlImagem,
              textoLabel: "URL da Imagem (Capa)",
              textoErro: _erroUrlImagem,
              icone: Icons.image,
            ),
            SizedBox(height: 10),
            MyText(
              controlador: _controladorAnoLancamento,
              textoLabel: "Ano de Lançamento",
              textoErro: _erroAnoLancamento,
              icone: Icons.calendar_today,
              tipoTeclado: TextInputType.number, 
              formatadoresEntrada: [
                FilteringTextInputFormatter.digitsOnly, 
                LengthLimitingTextInputFormatter(4), 
              ],
            ),
            SizedBox(height: 10),
            MyText(
              controlador: _controladorDescricao,
              textoLabel: "Descrição",
              textoErro: _erroDescricao,
              icone: Icons.description,
              maxLinhas: 3, 
            ),
            SizedBox(height: 20),
            MyDropdown(
              textoLabel: "Status",
              valor: _statusSelecionado, 
              itens: opcoesStatus, 
              textoErro: _erroStatus,
              icone: Icons.flag,
              aoMudar: (novoValor) { 
                if (novoValor != null) {
                  setState(() {
                    _statusSelecionado = novoValor;
                  });
                }
              },
            ),
            SizedBox(height: 10),
            MyDropdown(
              textoLabel: "Plataforma",
              valor: _plataformaSelecionada,
              itens: opcoesPlataforma,
              textoErro: _erroPlataforma,
              icone: Icons.gamepad,
              aoMudar: (novoValor) {
                if (novoValor != null) {
                  setState(() {
                    _plataformaSelecionada = novoValor;
                  });
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}