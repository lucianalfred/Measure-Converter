// No final do arquivo, fora da classe MyAppState
class Conversion {
  double convert(double value, String? from, String? to) {
    if (from == null || to == null) return 0.0;
    if (from == to) return value;

    // Converter tudo para metros primeiro
    double inMeters = 0;
    switch (from) {
      case 'meters':
        inMeters = value;
        break;
      case 'kilometers':
        inMeters = value * 1000;
        break;
      case 'feet':
        inMeters = value * 0.3048;
        break;
      case 'miles':
        inMeters = value * 1609.34;
        break;
      default:
        return 0;
    }

    // Converter de metros para a unidade destino
    switch (to) {
      case 'meters':
        return inMeters;
      case 'kilometers':
        return inMeters / 1000;
      case 'feet':
        return inMeters / 0.3048;
      case 'miles':
        return inMeters / 1609.34;
      default:
        return 0;
    }
  }
}
