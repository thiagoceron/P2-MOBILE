String tabelaJogos = "tabelaJogos";
String colunaId = "colunaId";
String colunaTitulo = "colunaTitulo";
String colunaDesenvolvedora = "colunaDesenvolvedora";
String colunaUrlImagem = "colunaUrlImagem";
String colunaAnoLancamento = "colunaAnoLancamento";
String colunaDescricao = "colunaDescricao";
String colunaStatus = "colunaStatus";
String colunaPlataforma = "colunaPlataforma";


class Jogo {
  int? id; //preenchido pelo banco, por isso é opcional
  String titulo;
  String desenvolvedora;
  String urlImagem;
  int anoLancamento;
  String descricao;
  String status;
  String plataforma;

  //construtor
  Jogo({
    this.id,
    required this.titulo,
    required this.desenvolvedora,
    required this.urlImagem,
    required this.anoLancamento,
    required this.descricao,
    required this.status,
    required this.plataforma,
  });

  // converte o map (vem do banco de dados) para o objeto jogo
  Jogo.doMap(Map<String, dynamic> map)
      : id = map[colunaId],
        titulo = map[colunaTitulo],
        desenvolvedora = map[colunaDesenvolvedora],
        urlImagem = map[colunaUrlImagem],
        anoLancamento = map[colunaAnoLancamento],
        descricao = map[colunaDescricao],
        status = map[colunaStatus],
        plataforma = map[colunaPlataforma];

  // ao contrario do "doMap"
  Map<String, dynamic> paraMap() {
    Map<String, dynamic> map = {
      colunaTitulo: titulo,
      colunaDesenvolvedora: desenvolvedora,
      colunaUrlImagem: urlImagem,
      colunaAnoLancamento: anoLancamento,
      colunaDescricao: descricao,
      colunaStatus: status,
      colunaPlataforma: plataforma,
    };
    if (id != null) {
      map[colunaId] = id;
    }
    return map;
  }

  // Sobrescrever
  @override
  String toString() {
    return "Jogo(id: $id, titulo: $titulo, desenvolvedora: $desenvolvedora, status: $status)";
  }
}