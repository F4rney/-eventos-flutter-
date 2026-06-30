import 'package:flutter/material.dart';
import 'models/evento.dart';
import 'models/palestrante.dart';
import 'models/participante.dart';
import 'services/api_service.dart';
import 'app_config.dart';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  final ApiService api;

  MyApp({Key? key, ApiService? api})
      : api = api ?? ApiService(baseUrl: AppConfig.apiBaseUrl),
        super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Eventos',
      home: AppHome(api: api),
    );
  }
}

class AppHome extends StatefulWidget {
  final ApiService api;
  AppHome({Key? key, required this.api}) : super(key: key);

  @override
  State<AppHome> createState() => _AppHomeState();
}

class _AppHomeState extends State<AppHome> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final GlobalKey<State<StatefulWidget>> _eventosKey = GlobalKey<State<StatefulWidget>>();
  final GlobalKey<State<StatefulWidget>> _palestrantesKey = GlobalKey<State<StatefulWidget>>();
  final GlobalKey<State<StatefulWidget>> _participantesKey = GlobalKey<State<StatefulWidget>>();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _onCreatePressed() {
    switch (_tabController.index) {
      case 0:
        (_eventosKey.currentState as _EventosPageState?)?._showCreateDialog();
        break;
      case 1:
        (_palestrantesKey.currentState as _PalestrantesPageState?)?._showCreateDialog();
        break;
      case 2:
        (_participantesKey.currentState as _ParticipantesPageState?)?._showCreateDialog();
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Eventos'),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: 'Eventos'),
            Tab(text: 'Palestrantes'),
            Tab(text: 'Participantes'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          EventosPage(key: _eventosKey, api: widget.api),
          PalestrantesPage(key: _palestrantesKey, api: widget.api),
          ParticipantesPage(key: _participantesKey, api: widget.api),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: _onCreatePressed,
      ),
    );
  }
}

class PalestrantesPage extends StatefulWidget {
  final ApiService api;
  PalestrantesPage({Key? key, required this.api}) : super(key: key);

  @override
  State<PalestrantesPage> createState() => _PalestrantesPageState();
}

class _PalestrantesPageState extends State<PalestrantesPage> {
  late Future<List<Palestrante>> _futurePalestrantes;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() {
    setState(() {
      _futurePalestrantes = widget.api.fetchPalestrantes();
    });
  }

  Future<void> _showCreateDialog({Palestrante? palestrante}) async {
    final isEdit = palestrante != null;
    final nomeCtrl = TextEditingController(text: isEdit ? palestrante.nome : '');
    final curriculoCtrl = TextEditingController(text: isEdit ? palestrante.curriculo : '');
    final areaCtrl = TextEditingController(text: isEdit ? palestrante.areaAtuacao : '');

    final result = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(isEdit ? 'Editar Palestrante' : 'Criar Palestrante'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: nomeCtrl, decoration: InputDecoration(labelText: 'Nome')),
              TextField(controller: curriculoCtrl, decoration: InputDecoration(labelText: 'Currículo')),
              TextField(controller: areaCtrl, decoration: InputDecoration(labelText: 'Área de atuação')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(c).pop(false), child: Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              final novoPalestrante = Palestrante(
                id: isEdit ? palestrante.id : null,
                nome: nomeCtrl.text,
                curriculo: curriculoCtrl.text,
                areaAtuacao: areaCtrl.text,
              );
              try {
                if (isEdit) {
                  await widget.api.updatePalestrante(palestrante.id!, novoPalestrante);
                } else {
                  await widget.api.createPalestrante(novoPalestrante);
                }
                if (!mounted) return;
                Navigator.of(context).pop(true);
              } catch (e) {
                if (!mounted) return;
                Navigator.of(context).pop(false);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro: $e')));
              }
            },
            child: Text(isEdit ? 'Atualizar' : 'Criar'),
          ),
        ],
      ),
    );

    if (result == true) _refresh();
  }

  Future<void> _deletePalestrante(Palestrante palestrante) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Confirmar exclusão'),
        content: Text('Tem certeza que deseja excluir "${palestrante.nome}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(c).pop(false), child: Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.of(c).pop(true),
            child: Text('Deletar'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await widget.api.deletePalestrante(palestrante.id!);
        if (!mounted) return;
        _refresh();
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Palestrante deletado')));
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro ao deletar: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Palestrante>>(
      future: _futurePalestrantes,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) return Center(child: CircularProgressIndicator());
        if (snapshot.hasError) return Center(child: Text('Erro: ${snapshot.error}'));
        final itens = snapshot.data ?? [];
        if (itens.isEmpty) return Center(child: Text('Nenhum palestrante encontrado'));
        return RefreshIndicator(
          onRefresh: () async => _refresh(),
          child: ListView.builder(
            itemCount: itens.length,
            itemBuilder: (context, index) {
              final item = itens[index];
              return ListTile(
                title: Text(item.nome),
                subtitle: Text(item.areaAtuacao),
                trailing: PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'edit') {
                      _showCreateDialog(palestrante: item);
                    } else if (value == 'delete') {
                      _deletePalestrante(item);
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(value: 'edit', child: Text('Editar')),
                    PopupMenuItem(value: 'delete', child: Text('Deletar', style: TextStyle(color: Colors.red))),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class ParticipantesPage extends StatefulWidget {
  final ApiService api;
  ParticipantesPage({Key? key, required this.api}) : super(key: key);

  @override
  State<ParticipantesPage> createState() => _ParticipantesPageState();
}

class _ParticipantesPageState extends State<ParticipantesPage> {
  late Future<List<Participante>> _futureParticipantes;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() {
    setState(() {
      _futureParticipantes = widget.api.fetchParticipantes();
    });
  }

  Future<void> _showCreateDialog({Participante? participante}) async {
    final isEdit = participante != null;
    final nomeCtrl = TextEditingController(text: isEdit ? participante.nome : '');
    final emailCtrl = TextEditingController(text: isEdit ? participante.email : '');
    final cpfCtrl = TextEditingController(text: isEdit ? participante.cpf : '');

    final result = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(isEdit ? 'Editar Participante' : 'Criar Participante'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: nomeCtrl, decoration: InputDecoration(labelText: 'Nome')),
              TextField(controller: emailCtrl, decoration: InputDecoration(labelText: 'Email')),
              TextField(controller: cpfCtrl, decoration: InputDecoration(labelText: 'CPF')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(c).pop(false), child: Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              final novoParticipante = Participante(
                id: isEdit ? participante.id : null,
                nome: nomeCtrl.text,
                email: emailCtrl.text,
                cpf: cpfCtrl.text,
              );
              try {
                if (isEdit) {
                  await widget.api.updateParticipante(participante.id!, novoParticipante);
                } else {
                  await widget.api.createParticipante(novoParticipante);
                }
                if (!mounted) return;
                Navigator.of(context).pop(true);
              } catch (e) {
                if (!mounted) return;
                Navigator.of(context).pop(false);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro: $e')));
              }
            },
            child: Text(isEdit ? 'Atualizar' : 'Criar'),
          ),
        ],
      ),
    );
    if (result == true) _refresh();
  }

  Future<void> _deleteParticipante(Participante participante) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Confirmar exclusão'),
        content: Text('Tem certeza que deseja excluir "${participante.nome}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(c).pop(false), child: Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.of(c).pop(true),
            child: Text('Deletar'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await widget.api.deleteParticipante(participante.id!);
        if (!mounted) return;
        _refresh();
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Participante deletado')));
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro ao deletar: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Participante>>(
      future: _futureParticipantes,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) return Center(child: CircularProgressIndicator());
        if (snapshot.hasError) return Center(child: Text('Erro: ${snapshot.error}'));
        final itens = snapshot.data ?? [];
        if (itens.isEmpty) return Center(child: Text('Nenhum participante encontrado'));
        return RefreshIndicator(
          onRefresh: () async => _refresh(),
          child: ListView.builder(
            itemCount: itens.length,
            itemBuilder: (context, index) {
              final item = itens[index];
              return ListTile(
                title: Text(item.nome),
                subtitle: Text(item.email),
                trailing: PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'edit') {
                      _showCreateDialog(participante: item);
                    } else if (value == 'delete') {
                      _deleteParticipante(item);
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(value: 'edit', child: Text('Editar')),
                    PopupMenuItem(value: 'delete', child: Text('Deletar', style: TextStyle(color: Colors.red))),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class EventosPage extends StatefulWidget {
  final ApiService api;
  EventosPage({Key? key, required this.api}) : super(key: key);

  @override
  State<EventosPage> createState() => _EventosPageState();
}

class _EventosPageState extends State<EventosPage> {
  late Future<List<Evento>> _futureEventos;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() {
    setState(() {
      _futureEventos = widget.api.fetchEventos();
    });
  }

  Future<void> _showCreateDialog({Evento? evento}) async {
    final isEdit = evento != null;
    final nomeCtrl = TextEditingController(text: isEdit ? evento.nome : '');
    final descCtrl = TextEditingController(text: isEdit ? evento.descricao : '');
    final dataCtrl = TextEditingController(text: isEdit ? evento.data : '');
    final localCtrl = TextEditingController(text: isEdit ? evento.local : '');
    final capCtrl = TextEditingController(text: isEdit ? evento.capacidade.toString() : '');

    final result = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(isEdit ? 'Editar Evento' : 'Criar Evento'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: nomeCtrl, decoration: InputDecoration(labelText: 'Nome')),
              TextField(controller: descCtrl, decoration: InputDecoration(labelText: 'Descrição')),
              TextField(controller: dataCtrl, decoration: InputDecoration(labelText: 'Data (YYYY-MM-DD)')),
              TextField(controller: localCtrl, decoration: InputDecoration(labelText: 'Local')),
              TextField(controller: capCtrl, decoration: InputDecoration(labelText: 'Capacidade'), keyboardType: TextInputType.number),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(c).pop(false), child: Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              final novoEvento = Evento(
                id: isEdit ? evento.id : null,
                nome: nomeCtrl.text,
                descricao: descCtrl.text,
                data: dataCtrl.text,
                local: localCtrl.text,
                capacidade: int.tryParse(capCtrl.text) ?? 0,
              );
              try {
                if (isEdit) {
                  await widget.api.updateEvento(evento.id!, novoEvento);
                } else {
                  await widget.api.createEvento(novoEvento);
                }
                if (!mounted) return;
                Navigator.of(context).pop(true);
              } catch (e) {
                if (!mounted) return;
                Navigator.of(context).pop(false);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro: $e')));
              }
            },
            child: Text(isEdit ? 'Atualizar' : 'Criar'),
          ),
        ],
      ),
    );

    if (result == true) _refresh();
  }

  Future<void> _deleteEvento(Evento evento) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Confirmar exclusão'),
        content: Text('Tem certeza que deseja excluir "${evento.nome}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(c).pop(false), child: Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.of(c).pop(true),
            child: Text('Deletar'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await widget.api.deleteEvento(evento.id!);
        if (!mounted) return;
        _refresh();
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Evento deletado')));
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro ao deletar: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Evento>>(
      future: _futureEventos,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) return Center(child: CircularProgressIndicator());
        if (snapshot.hasError) return Center(child: Text('Erro: ${snapshot.error}'));
        final eventos = snapshot.data ?? [];
        if (eventos.isEmpty) return Center(child: Text('Nenhum evento encontrado'));
        return RefreshIndicator(
          onRefresh: () async => _refresh(),
          child: ListView.builder(
            itemCount: eventos.length,
            itemBuilder: (context, index) {
              final evento = eventos[index];
              return ListTile(
                title: Text(evento.nome),
                subtitle: Text('${evento.data} • ${evento.local}'),
                trailing: PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'edit') {
                      _showCreateDialog(evento: evento);
                    } else if (value == 'delete') {
                      _deleteEvento(evento);
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(value: 'edit', child: Text('Editar')),
                    PopupMenuItem(value: 'delete', child: Text('Deletar', style: TextStyle(color: Colors.red))),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}
