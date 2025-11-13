import 'package:jogos/model/jogo_model.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class JogoHelper {
  //apenas uma instância desta classe exista
  static final JogoHelper _instancia = JogoHelper.interno();
  factory JogoHelper() => _instancia;
  JogoHelper.interno();

  Database? _banco;

  // get para banco de dados e inicializa (se ainda nao estiver).
  Future<Database> get banco async {
    if (_banco != null) {
      return _banco!;
    } else {
      _banco = await iniciarBanco();
      return _banco!;
    }
  }

  // Método para inicializar o banco de dados
  Future<Database> iniciarBanco() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, "jogosDB.db");
    return await openDatabase(
      path,
      version: 1, 
      onCreate: (Database db, int newVersion) async {
        await db.execute('''
          CREATE TABLE $tabelaJogos(
            $colunaId INTEGER PRIMARY KEY, 
            $colunaTitulo TEXT, 
            $colunaDesenvolvedora TEXT, 
            $colunaUrlImagem TEXT, 
            $colunaAnoLancamento INTEGER, 
            $colunaDescricao TEXT,
            $colunaStatus TEXT,
            $colunaPlataforma TEXT
          )
          ''');
      },
    );
  }

  Future<Jogo> salvarJogo(Jogo jogo) async {
    Database dbJogo = await banco;
    jogo.id = await dbJogo.insert(tabelaJogos, jogo.paraMap());    // obtem id do jogo (convertido para map)
    return jogo;
  }

  Future<Jogo?> buscarJogo(int id) async {
    Database dbJogo = await banco;
    List<Map<String, dynamic>> maps = await dbJogo.query(
      tabelaJogos,
      columns: [
        colunaId,
        colunaTitulo,
        colunaDesenvolvedora,
        colunaUrlImagem,
        colunaAnoLancamento,
        colunaDescricao,
        colunaStatus,
        colunaPlataforma,
      ],
      where: "$colunaId = ?", 
      whereArgs: [id], 
    );
    if (maps.isNotEmpty) {
      return Jogo.doMap(maps.first); // se achar, converte map para o jogo
    } else {
      return null; 
    }
  }


  Future<List<Jogo>> buscarTodosJogos() async {
    Database dbJogo = await banco;
    List<Map<String, dynamic>> listMap = await dbJogo.query(tabelaJogos);
    List<Jogo> listJogo = [];
    for (Map<String, dynamic> m in listMap) {  //converte para objeto jogo, nao tem "where"
          listJogo.add(Jogo.doMap(m));
    }
    return listJogo;
  }

  Future<int> deletarJogo(int id) async {
    Database dbJogo = await banco;
    return await dbJogo.delete(
      tabelaJogos,
      where: "$colunaId = ?",
      whereArgs: [id],
    );
  }

  Future<int> atualizarJogo(Jogo jogo) async {
    Database dbJogo = await banco;
    return await dbJogo.update(
      tabelaJogos,
      jogo.paraMap(), 
      where: "$colunaId = ?",
      whereArgs: [jogo.id], 
    );
  }
}
