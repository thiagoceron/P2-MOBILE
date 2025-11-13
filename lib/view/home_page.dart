import 'package:flutter/material.dart';
import 'package:jogos/database/helper/jogo_helper.dart';
import 'package:jogos/view/jogo_page.dart'; 
import 'package:jogos/model/jogo_model.dart';
import 'package:jogos/view/detalhes_jogo_page.dart'; 


enum OpcoesOrdenacao { orderAZ, orderZA }


class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  JogoHelper helper = JogoHelper();
  List<Jogo> _listaCompletaJogos = [];
  List<Jogo> _jogosFiltrados = [];
  final _controladorBusca = TextEditingController();

  @override
  void initState() {
    super.initState();
    _atualizarListaJogos();
    _controladorBusca.addListener(() {
      _filtrarJogos(_controladorBusca.text);  //chama o filtro toda vez que o texto mudar
    });
  }

  @override
  void dispose() {
    _controladorBusca.dispose();
    super.dispose();
  }

  void _atualizarListaJogos() {
    helper.buscarTodosJogos().then((list) {
      setState(() {
        _listaCompletaJogos = list; 
        _jogosFiltrados = list; 
        _ordenarLista(OpcoesOrdenacao.orderAZ, lista: _listaCompletaJogos);
        _ordenarLista(OpcoesOrdenacao.orderAZ, lista: _jogosFiltrados);
        _controladorBusca.clear(); 
      });
    });
  }

  void _filtrarJogos(String query) {
    List<Jogo> listaFiltrada;
    if (query.isEmpty) {
      listaFiltrada = List.from(_listaCompletaJogos);   //se a busca estiver vazia, mostra a lista completa
    } else {         // Filtra a lista completa
      listaFiltrada = _listaCompletaJogos.where((jogo) {
        return jogo.titulo.toLowerCase().contains(query.toLowerCase());
      }).toList();
    }


    setState(() {
      _jogosFiltrados = listaFiltrada;
    });
  }


  Future<bool?> _confirmarExcluir({
    required BuildContext context,
    required String tituloJogo,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.blueGrey[800],
          titleTextStyle: TextStyle(color: Colors.white, fontSize: 20),
          contentTextStyle: TextStyle(color: Colors.white),
          title: Text('Excluir Jogo?'),
          content: Text(
            'Tem certeza que deseja excluir o jogo "$tituloJogo"?\n\nEsta ação não pode ser desfeita.',
          ),
          actions: <Widget>[
            TextButton(
              child: Text('Cancelar', style: TextStyle(color: Colors.white70)),
              onPressed: () {
                Navigator.of(context).pop(false); 
              },
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
              child: Text('Excluir'),
              onPressed: () {
                Navigator.of(context).pop(true); 
              },
            ),
          ],
        );
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blueGrey[900],
      appBar: AppBar(
        backgroundColor: Colors.grey[900],
        title: Text("Biblioteca"),
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        actions: [
          PopupMenuButton<OpcoesOrdenacao>(
            icon: Icon(Icons.sort, color: Colors.white),
            itemBuilder: (context) => <PopupMenuEntry<OpcoesOrdenacao>>[
              PopupMenuItem(
                value: OpcoesOrdenacao.orderAZ,
                child: Text("Ordernar de A-Z"),
              ),
              PopupMenuItem(
                value: OpcoesOrdenacao.orderZA,
                child: Text("Ordernar de Z-A"),
              ),
            ],
            color: Colors.white,
            onSelected: (result) {
              _ordenarLista(result);
            },
          ),
          Padding(   //icone perfil
            padding: EdgeInsets.only(right: 12.0),
            child: CircleAvatar(
              backgroundColor: Colors.green,
              radius: 16,
              child: Icon(Icons.person, size: 20, color: Colors.white),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton( //add jogo
        onPressed: () {
          _mostrarPaginaJogo(); 
        },
        backgroundColor: Colors.blueAccent,
        child: Icon(Icons.add, color: Colors.white),
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(10.0),
            child: TextField(
              controller: _controladorBusca,
              style: TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "Buscar na biblioteca...",
                hintStyle: TextStyle(color: Colors.grey[400]),
                prefixIcon: Icon(Icons.search, color: Colors.grey[400]),
                suffixIcon: IconButton(
                  icon: Icon(Icons.clear, color: Colors.grey[400]),
                  onPressed: () {
                    _controladorBusca.clear(); 
                  },
                ),
                filled: true,
                fillColor: Colors.blueGrey[800],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10.0),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: EdgeInsets.fromLTRB(10.0, 0, 10.0, 10.0),  //espaçamento nos 4 cantos
              itemCount: _jogosFiltrados.length, 
              itemBuilder: (context, index) {
                return _cartaoJogo(context, index, _jogosFiltrados[index]);
              },
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, 
                crossAxisSpacing: 10.0,
                mainAxisSpacing: 10.0,
                childAspectRatio: 0.7, 
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cartaoJogo(BuildContext context, int index, Jogo jogo) {
    return GestureDetector(
      onTap: () {
        _mostrarOpcoes(context, jogo);
      },
      child: Card(
        clipBehavior: Clip.antiAlias, //corta a imagem para caber no card
        color: Colors.blueGrey[800],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(
              child: Image.network(
                jogo.urlImagem,
                fit: BoxFit.cover, 
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: Colors.grey[800],
                    child: Icon(
                      Icons.image_not_supported,
                      color: Colors.grey[600],
                      size: 50,
                    ),
                  );
                },
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Center(
                    child: CircularProgressIndicator(  
                      color: Colors.blueAccent,
                      value: loadingProgress.expectedTotalBytes != null
                          ? loadingProgress.cumulativeBytesLoaded /
                              loadingProgress.expectedTotalBytes!
                          : null,
                    ),
                  );
                },
              ),
            ),
            Padding(   // informaçoes em baixo da imagem
              padding: EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    jogo.titulo,
                    style: TextStyle(
                      fontSize: 16.0,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    maxLines: 1, 
                    overflow: TextOverflow.ellipsis, // add ... se for muito longo
                  ),
                  SizedBox(height: 4),
                  Text(
                    jogo.status,
                    style: TextStyle(fontSize: 12.0, color: Colors.blueAccent),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _mostrarOpcoes(BuildContext context, Jogo jogo) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.blueGrey[800],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.0),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min, 
            children: <Widget>[
              Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  jogo.titulo,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              Divider(color: Colors.blueGrey[600], height: 1),
              GestureDetector(
                onTap: () {
                  Navigator.pop(context); 
                  _mostrarPaginaDetalhes(jogo: jogo); 
                },
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 12.0,
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.blueAccent),
                      SizedBox(width: 16.0),
                      Text(
                        "Ver Detalhes",
                        style: TextStyle(color: Colors.white, fontSize: 16.0),
                      ),
                    ],
                  ),
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.pop(context); 
                  _mostrarPaginaJogo(jogo: jogo);
                },
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 12.0,
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.edit, color: Colors.blueAccent),
                      SizedBox(width: 16.0),
                      Text(
                        "Editar",
                        style: TextStyle(color: Colors.white, fontSize: 16.0),
                      ),
                    ],
                  ),
                ),
              ),
              GestureDetector(
                onTap: () async {
                  Navigator.pop(context); 
                  final bool? shouldDelete = await _confirmarExcluir(
                    context: context,
                    tituloJogo: jogo.titulo,
                  );
                  if (shouldDelete == true) {
                    if (jogo.id != null) {
                      await helper.deletarJogo(jogo.id!); 
                      _atualizarListaJogos(); 
                    }
                  }
                },
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 12.0,
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline, color: Colors.redAccent),
                      SizedBox(width: 16.0),
                      Text(
                        "Excluir",
                        style: TextStyle(color: Colors.white, fontSize: 16.0),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  void _mostrarPaginaJogo({Jogo? jogo}) async {
    final jogoAtualizado = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => JogoPage(jogo: jogo)),
    );
    if (jogoAtualizado != null) {
      _atualizarListaJogos(); 
    }
  }

  void _mostrarPaginaDetalhes({required Jogo jogo}) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => DetalhesJogoPage(jogo: jogo)),
    );
  }

  void _ordenarLista(OpcoesOrdenacao result, {List<Jogo>? lista}) {
    var listaParaOrdenar = lista ?? _jogosFiltrados;

    switch (result) {
      case OpcoesOrdenacao.orderAZ:
        listaParaOrdenar.sort((a, b) {
          return a.titulo.toLowerCase().compareTo(b.titulo.toLowerCase());
        });
        break;
      case OpcoesOrdenacao.orderZA:
        listaParaOrdenar.sort((a, b) {
          return b.titulo.toLowerCase().compareTo(a.titulo.toLowerCase());
        });
        break;
    }

    if (lista == null) {
      _ordenarLista(result, lista: _listaCompletaJogos);
      setState(() {});
    }
  }
}