// Pantalla "Probabilidad": calculadoras de binomial, Poisson, normal y
// técnicas de conteo. No usan la tabla de datos: se escriben los números
// del problema. Cada cálculo se muestra aquí mismo y queda en Resultados.

import 'package:backend/backend.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../componentes/guia/descripcion_pantalla.dart';
import '../componentes/guia/pregunta_de_ejemplo.dart';
import '../componentes/resultados/tarjeta_resultado.dart';
import '../estado/estado_navegacion.dart';
import '../estado/estado_proyecto.dart';
import '../guia/textos_guia.dart';
import '../tema/colores.dart';
import '../tema/tema_ucal.dart';

enum _Calculadora { binomial, poisson, normal, conteo }

/// Un número que pide la calculadora (n, p, λ, μ, σ, a, b, r…).
class _Campo {
  final String clave;
  final String etiqueta;
  final String ejemplo; // valor inicial: el del problema de ejemplo

  const _Campo(this.clave, this.etiqueta, this.ejemplo);
}

const _camposPorCalculadora = {
  _Calculadora.binomial: [
    _Campo('n', 'n (número de intentos)', '10'),
    _Campo('p', 'p (probabilidad de éxito)', '0.05'),
  ],
  _Calculadora.poisson: [
    _Campo('lambda', 'λ (promedio por intervalo)', '2.5'),
  ],
  _Calculadora.normal: [
    _Campo('media', 'μ (media)', '70'),
    _Campo('desviacion', 'σ (desviación estándar)', '8'),
  ],
  _Calculadora.conteo: [
    _Campo('n', 'n (total de elementos)', '10'),
    _Campo('r', 'r (cuántos se toman)', '3'),
  ],
};

/// Valor de "a" del problema de ejemplo de cada calculadora.
const _aDeEjemplo = {
  _Calculadora.binomial: '2',
  _Calculadora.poisson: '5',
  _Calculadora.normal: '80',
  _Calculadora.conteo: '',
};

const _consultaDeEjemplo = {
  _Calculadora.binomial: TipoConsulta.igual,
  _Calculadora.poisson: TipoConsulta.mayorOIgual,
  _Calculadora.normal: TipoConsulta.menorOIgual,
  _Calculadora.conteo: TipoConsulta.igual,
};

const _nombresDeConteo = {
  TipoConteo.permutacion: 'Permutación (importa el orden)',
  TipoConteo.combinacion: 'Combinación (no importa el orden)',
  TipoConteo.permutacionConRepeticion: 'Permutación con repetición',
  TipoConteo.combinacionConRepeticion: 'Combinación con repetición',
  TipoConteo.permutacionCircular: 'Permutación circular (mesa redonda)',
};

class PantallaProbabilidad extends StatefulWidget {
  const PantallaProbabilidad({super.key});

  @override
  State<PantallaProbabilidad> createState() => _PantallaProbabilidadState();
}

class _PantallaProbabilidadState extends State<PantallaProbabilidad> {
  var _calculadora = _Calculadora.binomial;
  var _tipoConsulta = TipoConsulta.igual;
  var _tipoConteo = TipoConteo.permutacion;
  final _controladores = <String, TextEditingController>{};
  final _controladorA = TextEditingController();
  final _controladorB = TextEditingController();
  Resultado? _ultimo;

  @override
  void initState() {
    super.initState();
    _cargarEjemplo();
  }

  @override
  void dispose() {
    for (final controlador in _controladores.values) {
      controlador.dispose();
    }
    _controladorA.dispose();
    _controladorB.dispose();
    super.dispose();
  }

  /// Llena el formulario con los números del problema de ejemplo.
  void _cargarEjemplo() {
    for (final campo in _camposPorCalculadora[_calculadora]!) {
      _controladores.putIfAbsent(campo.clave, TextEditingController.new);
      _controladores[campo.clave]!.text = campo.ejemplo;
    }
    _controladorA.text = _aDeEjemplo[_calculadora]!;
    _controladorB.text = '';
    _tipoConsulta = _consultaDeEjemplo[_calculadora]!;
    _tipoConteo = TipoConteo.permutacion;
  }

  void _cambiarCalculadora(_Calculadora nueva) {
    setState(() {
      _calculadora = nueva;
      _ultimo = null;
      _cargarEjemplo();
    });
  }

  double? _leer(String clave) {
    return convertirANumero(_controladores[clave]!.text.trim());
  }

  void _calcular() {
    final resultado = _resolver();
    if (resultado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Completa todos los campos con números (puedes usar coma o punto).')),
      );
      return;
    }
    context.read<EstadoProyecto>().agregarResultado(resultado);
    setState(() => _ultimo = resultado);
  }

  /// Arma el cálculo con lo escrito. Devuelve null si falta algún número.
  Resultado? _resolver() {
    if (_calculadora == _Calculadora.conteo) {
      final n = _leer('n');
      final r = _leer('r') ?? 0;
      if (n == null) {
        return null;
      }
      return calcularConteo(_tipoConteo, n.round(), r.round());
    }

    final a = convertirANumero(_controladorA.text.trim());
    final b = convertirANumero(_controladorB.text.trim()) ?? 0;
    if (a == null || (_tipoConsulta == TipoConsulta.entre && _controladorB.text.trim().isEmpty)) {
      return null;
    }
    final consulta = Consulta(_tipoConsulta, a, b);

    switch (_calculadora) {
      case _Calculadora.binomial:
        final n = _leer('n');
        final p = _leer('p');
        return n == null || p == null ? null : calcularBinomial(n.round(), p, consulta);
      case _Calculadora.poisson:
        final lambda = _leer('lambda');
        return lambda == null ? null : calcularPoisson(lambda, consulta);
      case _Calculadora.normal:
        final media = _leer('media');
        final desviacion = _leer('desviacion');
        return media == null || desviacion == null ? null : calcularNormal(media, desviacion, consulta);
      case _Calculadora.conteo:
        return null; // resuelto arriba
    }
  }

  @override
  Widget build(BuildContext context) {
    final esAncha = MediaQuery.sizeOf(context).width >= 1100;

    final formulario = _Formulario(
      calculadora: _calculadora,
      alCambiarCalculadora: _cambiarCalculadora,
      campos: [
        for (final campo in _camposPorCalculadora[_calculadora]!)
          if (!(campo.clave == 'r' && _tipoConteo == TipoConteo.permutacionCircular))
            _CampoNumero(etiqueta: campo.etiqueta, controlador: _controladores[campo.clave]!),
      ],
      consulta: _calculadora == _Calculadora.conteo ? _selectorDeConteo() : _selectorDeConsulta(),
      alCalcular: _calcular,
    );

    final resultado = AnimatedSwitcher(
      duration: MediaQuery.of(context).disableAnimations ? Duration.zero : const Duration(milliseconds: 260),
      child: _ultimo == null
          ? const _AunSinResultado()
          : TarjetaResultado(key: ObjectKey(_ultimo), resultado: _ultimo!),
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(28, 24, 28, 110),
      children: [
        const DescripcionPantalla(pagina: Pagina.probabilidad),
        const SizedBox(height: 24),
        if (esAncha)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 400, child: formulario),
              const SizedBox(width: 24),
              Expanded(child: resultado),
            ],
          )
        else ...[
          formulario,
          const SizedBox(height: 24),
          resultado,
        ],
      ],
    );
  }

  Widget _selectorDeConsulta() {
    final esNormal = _calculadora == _Calculadora.normal;
    final opciones = [
      if (!esNormal) (TipoConsulta.igual, 'Exactamente a', 'P(X = a)'),
      (TipoConsulta.menorOIgual, 'Como máximo a', 'P(X ≤ a)'),
      (TipoConsulta.mayorOIgual, 'Al menos a', 'P(X ≥ a)'),
      (TipoConsulta.entre, 'Entre a y b', 'P(a ≤ X ≤ b)'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('¿Qué probabilidad buscas?', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        for (final opcion in opciones)
          _OpcionConsulta(
            texto: opcion.$2,
            formula: opcion.$3,
            elegida: _tipoConsulta == opcion.$1,
            alElegir: () => setState(() => _tipoConsulta = opcion.$1),
          ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _CampoNumero(etiqueta: 'a', controlador: _controladorA)),
            if (_tipoConsulta == TipoConsulta.entre) ...[
              const SizedBox(width: 12),
              Expanded(child: _CampoNumero(etiqueta: 'b', controlador: _controladorB)),
            ],
          ],
        ),
      ],
    );
  }

  Widget _selectorDeConteo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('¿Qué quieres contar?', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        for (final tipo in TipoConteo.values)
          _OpcionConsulta(
            texto: _nombresDeConteo[tipo]!,
            formula: '',
            elegida: _tipoConteo == tipo,
            alElegir: () => setState(() => _tipoConteo = tipo),
          ),
      ],
    );
  }
}

/// La hoja blanca con: selector de calculadora, cuándo usarla, los números
/// y el botón Calcular.
class _Formulario extends StatelessWidget {
  final _Calculadora calculadora;
  final ValueChanged<_Calculadora> alCambiarCalculadora;
  final List<Widget> campos;
  final Widget consulta;
  final VoidCallback alCalcular;

  const _Formulario({
    required this.calculadora,
    required this.alCambiarCalculadora,
    required this.campos,
    required this.consulta,
    required this.alCalcular,
  });

  static const _ayudas = {
    _Calculadora.binomial: ayudaBinomial,
    _Calculadora.poisson: ayudaPoisson,
    _Calculadora.normal: ayudaNormal,
    _Calculadora.conteo: ayudaConteo,
  };

  @override
  Widget build(BuildContext context) {
    final ayuda = _ayudas[calculadora]!;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: ColoresUcal.tarjeta,
        borderRadius: BorderRadius.circular(radioTarjeta),
        border: Border.all(color: ColoresUcal.borde),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedButton<_Calculadora>(
            showSelectedIcon: false,
            // Compacto, para que "Binomial" no se parta en dos líneas en celular.
            style: const ButtonStyle(
              visualDensity: VisualDensity.compact,
              padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 4)),
            ),
            segments: const [
              ButtonSegment(value: _Calculadora.binomial, label: Text('Binomial')),
              ButtonSegment(value: _Calculadora.poisson, label: Text('Poisson')),
              ButtonSegment(value: _Calculadora.normal, label: Text('Normal')),
              ButtonSegment(value: _Calculadora.conteo, label: Text('Conteo')),
            ],
            selected: {calculadora},
            onSelectionChanged: (elegidas) => alCambiarCalculadora(elegidas.first),
          ),
          const SizedBox(height: 16),
          Text(ayuda.cuandoUsarla, style: const TextStyle(color: ColoresUcal.textoSuave, height: 1.45)),
          const SizedBox(height: 10),
          PreguntaDeEjemplo(pregunta: ayuda.ejemplo),
          const SizedBox(height: 18),
          for (final campo in campos) ...[campo, const SizedBox(height: 12)],
          const SizedBox(height: 4),
          consulta,
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: alCalcular,
            icon: const Icon(Icons.calculate_outlined),
            label: const Text('Calcular'),
          ),
        ],
      ),
    );
  }
}

class _CampoNumero extends StatelessWidget {
  final String etiqueta;
  final TextEditingController controlador;

  const _CampoNumero({required this.etiqueta, required this.controlador});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controlador,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: const TextStyle(fontFeatures: cifrasTabulares),
      decoration: InputDecoration(labelText: etiqueta, isDense: true),
    );
  }
}

/// Un renglón elegible (como un radio button, pero todo el renglón se toca).
class _OpcionConsulta extends StatelessWidget {
  final String texto;
  final String formula;
  final bool elegida;
  final VoidCallback alElegir;

  const _OpcionConsulta({
    required this.texto,
    required this.formula,
    required this.elegida,
    required this.alElegir,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: alElegir,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: Row(
          children: [
            Icon(
              elegida ? Icons.radio_button_checked : Icons.radio_button_off,
              size: 20,
              color: elegida ? ColoresUcal.primario : ColoresUcal.textoSuave,
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(texto)),
            Text(formula, style: const TextStyle(color: ColoresUcal.textoSuave, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

class _AunSinResultado extends StatelessWidget {
  const _AunSinResultado();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 220,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radioTarjeta),
        border: Border.all(color: ColoresUcal.borde),
      ),
      child: const Text(
        'El formulario ya trae el problema de ejemplo.\nToca "Calcular" para ver la solución aquí.',
        textAlign: TextAlign.center,
        style: TextStyle(color: ColoresUcal.textoSuave, height: 1.5),
      ),
    );
  }
}
