// Los valores esperados salen de scipy (Python), que es la referencia
// estándar y da lo mismo que R y SPSS.

import 'package:backend/distribuciones/distribuciones.dart';
import 'package:test/test.dart';

void main() {
  const tolerancia = 1e-6;

  test('t de Student: t = 2.228 con 10 gl da p ≈ 0.05', () {
    expect(pValorT(2.228, 10), closeTo(0.05001177181711132, tolerancia));
  });

  test('t de Student: t = 0.3 con 3 gl', () {
    expect(pValorT(0.3, 3), closeTo(0.783763292039919, tolerancia));
  });

  test('valor crítico de t para 10 gl es 2.228', () {
    expect(valorCriticoT(10), closeTo(2.228138851986274, tolerancia));
  });

  test('F: F = 4.103 con (2, 10) gl da p ≈ 0.05', () {
    expect(pValorF(4.103, 2, 10), closeTo(0.049995084647059505, tolerancia));
  });

  test('F: F = 0.5 con (3, 7) gl', () {
    expect(pValorF(0.5, 3, 7), closeTo(0.6940363875688137, tolerancia));
  });

  test('chi-cuadrado: 3.841 con 1 gl da p ≈ 0.05', () {
    expect(pValorChiCuadrado(3.841, 1), closeTo(0.050013683763956804, tolerancia));
  });

  test('chi-cuadrado: 20 con 8 gl', () {
    expect(pValorChiCuadrado(20, 8), closeTo(0.010336050675925726, tolerancia));
  });

  test('normal: P(Z <= 1.96) ≈ 0.975', () {
    expect(probabilidadNormal(1.96), closeTo(0.9750021048517795, tolerancia));
  });
}
