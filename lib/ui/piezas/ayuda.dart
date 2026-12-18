import 'package:material_ui/material_ui.dart';

import 'estilo.dart';

/// Textos de la hoja «?». Una frase por paso, menos de 12 palabras.
enum Ayuda {
  inicio(
    'Mi tienda',
    [
      'Tocá Vender para anotar lo que sale.',
      'Fiado y Caja de hoy están más abajo.',
      'Productos cambia la foto y el precio.',
      'Abajo también está Guardar copia.',
    ],
    ejemplo: 'Hoy vendiste Bs 80,00.',
  ),
  vender(
    'Vender',
    [
      'Tocá un producto para sumarlo a la venta.',
      'Buscar lo encuentra por el nombre.',
      'Pan o caramelos anota un monto suelto.',
      'Después tocá Cobrar o Fiado.',
    ],
    ejemplo: 'Dos gaseosas: tocá el producto dos veces.',
  ),
  laCuenta(
    'La cuenta',
    [
      'Acá ves lo que va en esta venta.',
      'El + suma y el − saca uno.',
      'Sacar lo quita. Vaciar borra todo.',
      'Tocá Está bien, cobrar o fiar.',
    ],
    ejemplo: 'Total Bs 15,00.',
  ),
  cobrar(
    'Cobrar',
    [
      'Tocá el billete con el que te paga.',
      'Me dio justo cuando no sobra plata.',
      'Otro monto es para otro número.',
      'Venta en QR si paga con el celular.',
    ],
    ejemplo: 'Total Bs 12. Paga con Bs 20.',
  ),
  cajaHoy(
    'Caja de hoy',
    [
      'Acá ves la plata que hay hoy.',
      'Abrir, Cerrar o Contar sin cerrar.',
      'Salgo un rato avisa que salís.',
      'Poner o sacar plata anota el cajón.',
    ],
    ejemplo: 'Empezaste con Bs 200,00.',
  ),
  contarCaja(
    'Contar la caja',
    [
      'Tocá cada billete las veces que hay.',
      'Escribir el total nomás anota la suma.',
      'Contar por billete vuelve a los billetes.',
      'Terminé de contar o Anotar el conteo guarda.',
    ],
    ejemplo: 'Tres billetes de Bs 10 son Bs 30.',
  ),
  plata(
    'Poner o sacar plata',
    [
      'Elegí Puse plata o Saqué plata.',
      'Presté plata es para alguien de casa.',
      'Me devolvieron anota esa vuelta.',
      'Anotar guarda el monto que escribiste.',
    ],
    ejemplo: 'Saqué plata: Bs 20,00 para el pan.',
  ),
  fiado(
    'Fiado',
    [
      'Acá ves quién te debe plata.',
      'Tocá el nombre para abrir su ficha.',
      'Buscar encuentra a esa persona.',
      'Agregar persona anota un nombre nuevo.',
    ],
    ejemplo: 'Ana debe Bs 15,00.',
  ),
  persona(
    'Persona',
    [
      'Arriba dice cuánto te debe.',
      'Anotar lo que se llevó suma a la deuda.',
      'Me pagó anota la plata que te dio.',
      'Pasar del cuaderno es la deuda vieja.',
    ],
    ejemplo: 'Debe Bs 15,00 y pagó Bs 10,00.',
  ),
  deudaVieja(
    'Deuda vieja',
    [
      'Es deuda vieja: no es venta de hoy.',
      'Agregar productos pone lo que se llevó.',
      'Agregar un monto si no recordás cuáles.',
      'Guardar lo anota en su ficha.',
    ],
    ejemplo: 'Total: Bs 25,00.',
  ),
  mercaderia(
    'Mercadería',
    [
      'Estoy esperando muestra tus pedidos.',
      'Anotar un pedido deja lo que falta.',
      'Llegó mercadería anota lo que entró.',
      'Solo el total pagado anota la plata.',
    ],
    ejemplo: 'Llegaron 6 gaseosas.',
  ),
  pedido(
    'Anotar un pedido',
    [
      'Elegir productos marca lo que pedís.',
      'Proveedor (si querés) dice quién trae.',
      'Anotar el pedido lo deja esperando.',
      'Ya no viene lo saca de la lista.',
    ],
    ejemplo: 'Pediste 10 de arroz.',
  ),
  llego(
    'Llegó mercadería',
    [
      'Elegí qué llegó y cuántos hay.',
      'Siguiente pasa a lo que pagaste.',
      'Pagué de la caja o Todavía no pagué.',
      'Guardar deja anotada la llegada.',
    ],
    ejemplo: '6 gaseosas y pagaste Bs 40,00.',
  ),
  productos(
    'Productos',
    [
      'Buscar producto lo halla por el nombre.',
      'Tocá uno para ver su ficha.',
      'La estrella lo deja arriba en Vender.',
      'Agregar producto crea uno nuevo.',
    ],
  ),
  producto(
    'Producto',
    [
      '− 0,50 y + 0,50 cambian el precio.',
      'Escribir el precio pone otro número.',
      'Este precio está bien lo guarda.',
      'Ya no lo vendo lo saca de Vender.',
    ],
    ejemplo: 'De Bs 5,00 pasás a Bs 5,50.',
  ),
  repasar(
    'Repasar cantidades',
    [
      'Te propone un producto para contar.',
      'Sí, hay confirma esa cantidad.',
      'Escribir cuántos pone otro número.',
      'Después lo deja para más tarde.',
    ],
    ejemplo: 'Había 4 y contás 3.',
  ),
  historial(
    'Historial',
    [
      'Día, Semana o Mes cambian la lista.',
      'Anterior y Siguiente cambian el día.',
      'Tocá una venta para ver el detalle.',
      'Ver todo lo que vendiste abre la lista.',
    ],
    ejemplo: 'Venta 12 por Bs 8,00.',
  ),
  comoVa(
    'Cómo va la tienda',
    [
      'Esta semana o Este mes cambian el tiempo.',
      'Vendiste muestra la plata de ese tiempo.',
      'Lo que más se vende está más abajo.',
      'Ver todo lo que vendiste abre la lista.',
    ],
    ejemplo: 'Esta semana vendiste Bs 300,00.',
  ),
  guardarCopia(
    'Guardar copia',
    [
      'Guardar copia arma un archivo de la tienda.',
      'Elegís por dónde mandarla, como WhatsApp.',
      'Si salió, anota el día de la copia.',
      'Hacelo cada tanto, por si acaso.',
    ],
    ejemplo: 'Última copia mandada: hoy.',
  ),
  restaurar(
    'Volver a una copia vieja',
    [
      'Elegí una copia de la lista.',
      'Buscar la copia abre las del celular.',
      'Mirá la fecha y cuántos apuntes trae.',
      'Sí, restaurar vuelve a ese día.',
    ],
    ejemplo: 'Copia del 01/12/2026, con 40 apuntes.',
  );

  const Ayuda(this.titulo, this.pasos, {this.ejemplo});

  final String titulo;
  final List<String> pasos;
  final String? ejemplo;
}

/// El título entra al lado del «?»: si una palabra no cabe, se achica
/// un poco, pero no se corta.
class TituloEncabezado extends StatelessWidget {
  const TituloEncabezado(this.texto, {super.key, required this.estilo});

  final String texto;
  final TextStyle estilo;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, caja) {
        final ancho = caja.maxWidth;
        if (!ancho.isFinite) {
          return Text(texto, style: estilo, softWrap: true);
        }
        final escala = MediaQuery.textScalerOf(context);
        final larga = texto.split(RegExp(r'\s+')).fold<String>(
          '',
          (a, b) => b.length > a.length ? b : a,
        );
        var tamano = estilo.fontSize ?? 27;
        while (tamano > 16) {
          final medida = TextPainter(
            text: TextSpan(text: larga, style: estilo.copyWith(fontSize: tamano)),
            textDirection: TextDirection.ltr,
            textScaler: escala,
          )..layout();
          final cabe = medida.width <= ancho + 1;
          medida.dispose();
          if (cabe) break;
          tamano -= 1;
        }
        return Text(
          texto,
          style: estilo.copyWith(fontSize: tamano),
          softWrap: true,
        );
      },
    );
  }
}

/// Círculo de 60×60. La letra del teléfono no lo agranda: la hoja sí.
class BotonAyuda extends StatelessWidget {
  const BotonAyuda(this.ayuda, {super.key});

  final Ayuda ayuda;

  @override
  Widget build(BuildContext context) {
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1,
      child: IconButton(
        key: const Key('ayuda'),
        tooltip: 'Ayuda',
        onPressed: () => abrirAyuda(context, ayuda),
        style: IconButton.styleFrom(
          fixedSize: const Size(60, 60),
          minimumSize: const Size(60, 60),
          maximumSize: const Size(60, 60),
          padding: EdgeInsets.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          backgroundColor: Colors.white,
          foregroundColor: Estilo.azul,
          side: const BorderSide(color: Estilo.azul, width: 2),
          shape: const CircleBorder(),
        ),
        icon: const Text(
          '?',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w800,
            color: Estilo.azul,
            height: 1,
          ),
        ),
      ),
    );
  }
}

Future<void> abrirAyuda(BuildContext context, Ayuda ayuda) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    useSafeArea: true,
    builder: (context) {
      const paso = TextStyle(
        fontSize: 22,
        height: 1.25,
        color: Estilo.textoOscuro,
        fontWeight: FontWeight.w700,
      );
      final alto = MediaQuery.sizeOf(context).height * 0.92;
      return ConstrainedBox(
        constraints: BoxConstraints(maxHeight: alto),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                ayuda.titulo,
                style: const TextStyle(
                  fontSize: 28,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                  color: Estilo.azul,
                ),
              ),
              const SizedBox(height: 12),
              for (var i = 0; i < ayuda.pasos.length; i++) ...[
                Text('${i + 1}. ${ayuda.pasos[i]}', style: paso),
                const SizedBox(height: 8),
              ],
              if (ayuda.ejemplo != null) ...[
                const SizedBox(height: 4),
                Text('Ejemplo: ${ayuda.ejemplo}', style: paso),
                const SizedBox(height: 8),
              ],
              FilledButton(
                style: botonGrande(Estilo.azul, Colors.white, letra: 26),
                onPressed: () => Navigator.pop(context),
                child: const Text('Entendí', textAlign: TextAlign.center),
              ),
            ],
          ),
        ),
      );
    },
  );
}
