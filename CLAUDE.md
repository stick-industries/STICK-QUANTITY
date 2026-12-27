# STICK QUANTITY — bitácora del proyecto

## Estado actual
- **Qué es:** calculadora web de cantidades de obra: mampostería, concreto de columnas con formaleta y acero de refuerzo (despiece, croquis acotado y cartilla `.xlsx`). Un solo `index.html`, sin compilación, sin servidor y sin cuentas.
- **Versión:** `v2.0.0` (2026-12-27), pasada al STICK UI SYSTEM v8. **Está en la rama local `v8`, sin publicar**: falta el visto bueno del Señor Stick. En línea sigue la v1.18.0 (rama `main`).
- **En línea:** https://stick-industries.github.io/STICK-QUANTITY/ · repositorio **público** `stick-industries/STICK-QUANTITY`, rama `main`, raíz `/`. No poner datos personales ni de obra en el código.
- **Siguiente paso grande:** Supabase + Vercel con login y nivel de obra (ver Pendientes).
- El historial de versiones está en Git; aquí queda solo lo que sigue vigente.

## Archivos
| Archivo | Qué es |
|---|---|
| `index.html` | Toda la app. Los tramos entre `/* STICK … */` y `/* fin STICK */` son del sistema de diseño: los pone `nucleo/copiar.py QUANTITY` y **no se editan aquí** |
| `LOGO.png` | Maestro del logo (sección de columna, estribo con gancho y tres barras). Sale de `99. MARCA/08. PROPUESTAS/01. LOGOS APPS/generar.py` |
| `favicon.svg`, `favicon.png`, `icon-512.png` | Íconos. Safari no admite favicon en SVG: por eso está el PNG. `icon-512.png` es también la imagen del enlace compartido |
| `apple-touch-icon.png` | Ícono de iPhone con la textura de la marca (`?v=8`). Lo hace `icono_ios.py` (STICK UI SYSTEM, `nucleo/marca`) desde `icon-512.png` |
| `tools/gen-favicon.ps1` | Rehace `icon-512.png` y `favicon.png` desde `LOGO.png` |
| `README.md` | Documento público: fórmulas, uso y advertencias técnicas |

**Publicar:** `push` a `main`. Si GitHub no compila solo: `gh api -X POST repos/stick-industries/STICK-QUANTITY/pages/builds`, y `…/pages/builds/latest --jq .status` hasta `built`. La dirección vieja (zafirosad.github.io) redirige desde un repositorio aviso que **no se borra**.

## Diseño (STICK UI SYSTEM v8)
- **Dock** con los tres capítulos, el «+» y, en iPad y PC, Ajustes. Cabecera: flecha a la izquierda; copiar, exportar y (en el celular) Ajustes a la derecha.
- **Cada capítulo:** el total sobre el fondo, sin tarjeta; debajo lo que se configura, la lista y, en PC, una columna derecha con el resumen, el botón de entrega y la nota técnica. Color: naranja mampostería, azul columnas, verde azulado acero.
- **«+» registra** (`STICK.registro`): «Agregar otro» o Enter anota y deja listo el siguiente; «Agregar» anota y cierra. En acero Enter no anota: una viga se llena por partes. Si se cierra sin agregar, lo escrito queda como borrador y vuelve la próxima vez.
- **Tocar un renglón** lo abre en ficha (`STICK.ficha`), con los mismos campos; ahí cada cambio se guarda al escribirlo, como siempre. Eliminar pide confirmación.
- **Un solo código para los tres:** `CAPITULOS` dice en qué cambia cada uno; `registrar`, `abrir` y `pintarLista` son comunes. El editor (`editorMuro`, `editorCol`, `editorAce`) es el mismo en el registro y en la ficha.
- La app siempre guarda al menos un renglón (así lo esperan los archivos que exporta). Mientras ese renglón siga en blanco, `sinEstrenar` muestra la lista vacía y el primer registro lo reemplaza.
- `pon()` no toca la página si no cambió lo que se ve.

## Cálculo: qué hace cada función
**Agregar referencias en los catálogos (`CATALOGO`, `RESISTENCIAS`, `FORMALETAS`, `ACEROS`, `FIGURAS`, `ESTRIBOS`), nunca en la interfaz.**

**Mampostería** · `porM2()` = `10000 / ((l+j)·(h+j))` en cm · `morteroPorM2()` = `[1 − l·h/((l+j)(h+j))] · e · f` (f = 1,00 junta llena; 0,55 solo paredes) · `calcFila`, `totales` · `csvTexto`, `resumenTexto`. El total se redondea hacia arriba **una sola vez**, sobre el agregado.

**Columnas** · `V = A·altura·cantidad` · `cubrir` reparte piezas sobre una longitud; `elegirCorte` prefiere exacto → menos piezas → menos sobrante; `encofrarCara` cubre la cara por hiladas de altura uniforme, con `PENA_ANCHO` contra la hilada que no cierra a lo ancho · `formaletaCol`, `calcCol`, `totalesCol` · `resumenTextoCol` arma el mensaje de WhatsApp.

**Acero** · `calcBarra` (una barra), `calcAce` (el elemento), `totalesAce` (la tanda) · `geomAce` es la **única fuente de la geometría**: de ella salen `miniAce`, `croquisAce` y la figura del Excel (`trazosAce`, `figuraXlsx`) · `sumaCant` lee «11+7+11».
- Datos: `tanda = { id, titulo, filas }`, `fila = { id, elem, barras }`, `barra = { id, det, cant, dia, fig, est, a, b, c, sb, sh, ge, iguales, abierta }`. `abierta` es solo cómo se ve.
- `migrarFilaAce` y `sanearBarra` convierten las tres formas viejas del guardado; no quitarlas.
- Longitudes comprobadas contra la cartilla real: recta 4,20 · estribo 0,27×0,27 + 0,08 = 1,24 · gancho C 0,53 · gancho S 0,64 · doble escuadra 2,70. Columna de 30×30 y 3,60 m, 4 caras, panel 30×120 = 12 formaletas.

**Datos guardados** (`localStorage`): `stick-quantity-v1`, `stick-quantity-columnas-v1`, `stick-quantity-acero-v1`, `stick-quantity-borrador-v1` (lo que quedó sin agregar), `stick:capitulo`, `stick:tema`. El respaldo `.json` lleva las tres primeras.

## La hoja de Excel
La escribe la app sin librerías (`zipStore`, `crc32`; ZIP sin comprimir). `hojaAceroXml` por tanda, `hojaConsolidadoXml` si hay más de una, `libroAceroXlsx` arma el archivo.
- **La cartilla del Señor Stick es el patrón** (`CARTILLA HIERROS CUBIERTAS LOTE 23.xlsx`, en su Drive): ante la duda de una columna o un formato, se mira ahí.
- Columnas A libre · B n.º · C posición · D figura · E croquis · F Ø · G kg/m · H medidas · I L. unit · J reparto · K cant · L L. total · M peso. Una barra, una fila; el elemento abre con banda gris y cierra con subtotal.
- Century Gothic 10, reja de borde medio, unidades dentro del formato del número. **Gris `D9D9D9` = lo calcula la hoja; blanco = se escribe a mano; `D8D8D8` = cabecera o total.** Una celda calculada nunca sale en blanco.
- Fórmulas vivas; el peso usa la celda kg/m (`=L·G`): si un número entra en una fórmula, tiene su celda. Las **varillas** van como número: salen de un corte real, no de una multiplicación.
- Cabecera una sola vez, inmovilizada y reimpresa (`Print_Titles`). `fitToWidth` solo funciona junto con `<pageSetUpPr fitToPage="1"/>`.
- Croquis vectorial (`custGeom`), sin cotas. En los resúmenes `I:J` van combinadas.
- **Todo aviso que salga en pantalla sale también en la hoja**: la pieza que no cabe en una varilla se nombra bajo el subtotal y al pie, y no se cuenta en VARILLAS (NSR-10 C.12).

## Decisiones tomadas
- Un solo HTML sin compilación ni backend, y repositorio público porque no expone datos de nadie. Se revisa con la migración.
- Medidas del catálogo **nominales típicas**, con advertencia visible y opción Personalizada. No inventar precisión.
- El mortero es solo el volumen de junta.
- Los campos numéricos son de texto con `inputmode="decimal"`: `type=number` descarta la coma decimal y daba cero en silencio.
- **Formaleta en piezas, no en m².** El total alcanza para encofrar todas las columnas a la vez; el detalle de cada una muestra las piezas de una sola.
- Las caras que se retiran son las del largo: 4 → a, l, a, l · 3 → a, a, l · 2 → a, a · 1 → a.
- Catálogo de fábrica: 25 a 60 cm de 5 en 5, todo de 1,20 m, agrupado por altura. Lo demás se agrega en la app.
- La resistencia es de cada columna. Sin dosificación, suministro ni usos: los quitó él.
- Modo Libre (área y perímetro) en vez de un catálogo de secciones raras.
- El mensaje de WhatsApp se copia por partes (concreto, formaleta o ambos; nunca ninguno), con el total arriba y sin emojis.
- **La tarjeta de acero es el elemento** y cada barra lleva su figura, que se escoge tocando el dibujo. Anula la idea anterior de una tarjeta por longitud de corte: no volver a proponerla.
- Las barras se abren y se cierran. Al abrir un elemento solo llegan abiertas las que faltan por llenar.
- **Ningún gancho ni estribo se calcula solo:** se escriben. La NSR-10 C.7.1 queda como referencia, no como fórmula.
- La longitud es la suma cara a cara, sin descontar el doblez (del lado de la seguridad). Masas de la NTC 2289.
- La cantidad se guarda como se escribió («11+7+11»): el reparto es dato de obra.
- Botón «B = C» solo en la doble escuadra. La Z no lo lleva: sus patas casi nunca son iguales.
- El croquis va a escala, con una sola escala para los dos ejes, para que la forma no mienta.
- Una hoja por tanda más un consolidado. Las varillas no se combinan entre barras ni entre tandas.
- Un elemento nuevo hereda figura y diámetro de la última barra, pero no el nombre: dos nombres iguales se juntarían en el Excel. Una columna nueva hereda resistencia, altura, caras y formaleta.
- El respaldo lleva siempre los tres capítulos, con la fecha local (no UTC).

## Pendientes y problemas conocidos
- **Migrar a Supabase + Vercel con login y obra** (decidido el 2026-08-13): obra → tanda → elemento → barra. Hoy hay un solo juego de datos por navegador. Mirar cómo lo hacen AROS y PROJECTS; pasar las tres claves a tablas; decidir si el repositorio sigue público y si pasa a React + Vite.
- Capítulos por hacer: vigas y losas, pañete, pisos y enchapes.
- Catálogos sin verificar contra proveedores: ladrilleras (dudosos el estructural 33×23 y el tolete 25×6,5×12,5) y formaletas.
- Con paneles de solo 1,20 m, las alturas que no son múltiplo no cierran: falta decidir si se agrega una serie corta (30, 45, 60, 90 cm).
- Las secciones circular y libre solo dan volumen; no hay camisa circular. El conteo no incluye grapas, pines, alineadores ni puntales.
- El acero no resuelve traslapos ni longitudes de desarrollo (NSR-10 C.12), y no hay figuras de más de dos dobleces.
- Aparejos distintos al de soga: con la opción Personalizada. Columnas de sección variable: varias filas.
- No es instalable sin conexión (sin service worker).
- **De la v8, sin probar en equipo real:** iPhone, iPad y teclado del celular; se probó en Chromium con esos tamaños.
