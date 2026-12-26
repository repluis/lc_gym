# Reglas de arquitectura y colores — LC Gym

> Reglas obligatorias para todo código nuevo o modificado. El código existente que
> no las cumple está listado en [PLAN.md §2](PLAN.md#2-diagnóstico-qué-se-puede-mejorar)
> y se corrige en la Fase 0. Si una regla estorba, se cambia aquí primero (y se
> anota en la [bitácora](BITACORA.md)), no se ignora en silencio.
>
> Última actualización: 2026-12-26

---

## 1. Capas y regla de dependencias

```
presentation  ──►  application  ──►  domain  ◄──  infrastructure
 (pantallas)        (casos de uso)    (entidades,     (SQLite,
                                       interfaces)     implementaciones)
                         ▲
                     app/di.dart  (único lugar que conoce a todos)
```

| Capa | Puede importar | NO puede importar |
|------|----------------|-------------------|
| `domain/` | Solo Dart puro | Flutter, sqflite, application, infrastructure, presentation |
| `application/` | `domain/`, paquetes puros (`uuid`, `intl`) | Flutter (`material.dart`), `infrastructure/`, `presentation/` |
| `infrastructure/` | `domain/`, sqflite, path, path_provider | `application/`, `presentation/` |
| `presentation/` | `application/`, `domain/entities`, Flutter | `infrastructure/` (repositorios concretos, `DatabaseHelper`) |
| `app/` | Todo | — |

Reglas:

1. **Los casos de uso dependen de interfaces** (`ExerciseRepository`), nunca de `*RepositoryImpl`.
2. **Las pantallas reciben casos de uso**, nunca repositorios ni `DatabaseHelper`. Excepción: las pantallas raíz que coordinan navegación (`AuthGate`, `HomeScreen`) reciben `AppDependencies`, que solo expone casos de uso (los repositorios son privados).
3. **Solo `lib/app/di.dart` crea instancias** de repositorios y casos de uso. `main.dart` solo arranca.
4. Los métodos públicos de un `*RepositoryImpl` son **exactamente** los de su interfaz. Si hace falta uno nuevo, se agrega primero a la interfaz.

## 2. Estructura de carpetas (objetivo)

```
lib/
├── main.dart                     arranque (< 60 líneas)
├── app/
│   ├── di.dart                   AppDependencies: crea repos y casos de uso
│   └── app.dart                  MaterialApp, temas, rutas
├── domain/
│   ├── entities/                 una entidad por archivo
│   ├── repositories/             interfaces (abstract class)
│   └── value_objects/            p. ej. DateRange, StatsPeriod
├── application/
│   └── usecases/
│       ├── exercises/            agrupados por funcionalidad
│       ├── workout/
│       ├── catalog/
│       ├── attendance/
│       ├── stats/
│       └── settings/
├── infrastructure/
│   ├── database/                 DatabaseHelper, DatabaseConstants, migrations/, seeds/
│   └── repositories/
└── presentation/
    ├── theme/                    app_colors.dart, app_theme.dart, app_spacing.dart
    ├── widgets/                  widgets compartidos (CatalogPicker, KpiTile, EmptyState…)
    ├── home/                     pestaña Hoy
    ├── progress/                 pestaña Progreso (dashboard)
    ├── calendar/                 pestaña Calendario + compartir
    ├── exercises/                pestaña Ejercicios, detalle, crear/editar
    ├── workout/                  entrenamiento + descanso
    └── settings/
```

Cada funcionalidad en `presentation/` sigue: `screens/` (pantallas completas) y
`widgets/` (piezas usadas solo por esa funcionalidad).

## 3. Reglas de código

### 3.1 Nombres

| Elemento | Convención | Ejemplo |
|----------|-----------|---------|
| Archivos | `snake_case.dart` | `get_attendance_days_usecase.dart` |
| Clases | `PascalCase` | `GetAttendanceDaysUseCase` |
| Casos de uso | `Verbo + Sustantivo + UseCase` | `GetWeeklyFrequencyUseCase` |
| Implementaciones | `NombreInterfaz + Impl` | `EquipmentRepositoryImpl` |
| Pantallas | `...Screen` | `ExerciseDetailScreen` |
| Tablas / columnas | `snake_case` en inglés | `gym_attendance.muscle_group_id` |
| Textos visibles | Español | "Días por semana" |
| Código (identificadores) | Inglés | `weeklyGoalDays` |
| Comentarios | Español | `// Recalcula el máximo tras borrar` |

### 3.2 Casos de uso

- Una clase = una acción, con un único método público `execute(...)`.
- Reciben sus dependencias por constructor (`final` y privadas).
- Sin estado entre llamadas.
- Los cálculos (volumen, 1RM, racha, nivel de calendario) viven aquí o en `domain/`, **nunca en widgets**, para poder probarlos.
- Los resultados compuestos se devuelven como clases inmutables (`PeriodSummary`, `AttendanceDay`), no como `Map`.

### 3.3 Pantallas y widgets

- Un archivo = una pantalla pública. Máximo orientativo: **300 líneas**; si pasa, extraer widgets.
- `build()` sin lógica de negocio ni acceso a datos.
- Cargar datos en `initState` / al volver de una ruta; siempre comprobar `mounted` tras un `await`.
- Todo listado tiene tres estados: **cargando**, **vacío** (con mensaje y acción) y **con datos**.
- Nada de colores, tamaños de fuente ni espaciados "mágicos": usar el tema y los tokens (§5, §6).
- Textos de fecha con `intl` (`DateFormat('d MMM', 'es')`), nunca concatenando a mano.

### 3.4 Errores

- Los repositorios dejan subir la excepción; el caso de uso decide si la traduce.
- La pantalla muestra un `SnackBar` con texto entendible ("No se pudo guardar la serie"), no `'$e'`.
- Prohibido `print`. Usar `debugPrint` o `dart:developer` `log`.

### 3.5 Tests

- Todo caso de uso nuevo con lógica (estadísticas, rachas, asistencia, recálculo de máximos) lleva test.
- Tests de repositorio con `sqflite_common_ffi` y base en memoria.
- Ubicación espejo: `test/application/usecases/stats/get_weekly_frequency_usecase_test.dart`.
- `flutter analyze` y `flutter test` en verde antes de cada commit.

## 4. Reglas de base de datos

1. **Toda tabla** tiene: `id TEXT PRIMARY KEY` (UUID v4, o ID fijo legible para semillas), `status INTEGER NOT NULL DEFAULT 1`, `created_at TEXT NOT NULL`, `updated_at TEXT NOT NULL`.
2. **Borrado siempre lógico**: `delete()` pone `status = 0` y actualiza `updated_at`. Toda consulta de lectura filtra `status = 1` salvo las de "eliminados".
3. **Nunca se modifica una migración publicada.** Cada cambio sube `version` en `openDatabase` y agrega un bloque `if (oldVersion < N)`.
4. Cada cambio de esquema se aplica en **los dos caminos**: `_createDB` (instalación nueva) y `_onUpgrade` (actualización). Al pasar a v9, mover cada versión a su propio archivo en `infrastructure/database/migrations/`.
5. `ALTER TABLE ... ADD COLUMN` solo con columnas que acepten `NULL` o tengan `DEFAULT`.
6. Semillas idempotentes: IDs fijos + `INSERT OR IGNORE`.
7. Nombres de tablas y columnas solo desde `DatabaseConstants`.
8. **Fechas:**
   - Momentos (`created_at`, `updated_at`): ISO‑8601 local completo (`DateTime.toIso8601String()`).
   - Días (`user_exercise.date`, `gym_attendance.date`): se comparan y agrupan siempre por `substr(date, 1, 10)` → `YYYY-MM-DD`. Las tablas nuevas guardan directamente `YYYY-MM-DD`.
   - Rangos semiabiertos con claves de día: `date >= 'YYYY-MM-DD' AND date < 'YYYY-MM-DD(siguiente)'` (helper `DateKeys.dayRange`). Funciona con el formato ISO antiguo y el nuevo, y usa los índices.
9. Cálculos agregados (conteos, máximos, sumas, agrupaciones por día) **en SQL**, no trayendo todas las filas a memoria.
10. Datos derivados guardados (`exercise.max_weight`, `min_repetitions`…) se recalculan desde `user_exercise` cuando se edita o borra una serie.

## 5. Tokens de diseño (aparte de los colores)

Se definen en `presentation/theme/app_spacing.dart` y `app_theme.dart` (Fase 0).

| Token | Valores |
|-------|---------|
| Espaciado | 4 · 8 · 12 · 16 · 24 · 32 (solo estos) |
| Margen lateral de pantalla | 16 |
| Radio de esquinas | 8 (campos, chips) · 12 (tarjetas) · 20 (hojas inferiores) |
| Elevación | 0 en tarjetas (se separan con borde `border`); sombras solo en diálogos/FAB |
| Tipografía | La de Material 3 (`textTheme`); números grandes (cronómetro, KPIs) con `fontFeatures: [FontFeature.tabularFigures()]` para que no "bailen" |
| Área táctil mínima | 48 × 48 |
| Íconos | Material Symbols *outlined*; 24 por defecto, 20 en listas densas |

## 6. Reglas de colores

La paleta vive en **[lib/presentation/theme/app_colors.dart](../lib/presentation/theme/app_colors.dart)**.
Concepto: **"niebla y tinta"**: blancos azulados suaves + negro azulado + un solo acento azul acero.

### 6.1 Paleta

**Tema claro (por defecto)**

| Token | Hex | Uso |
|-------|-----|-----|
| `background` | `#F3F5F8` | Fondo de todas las pantallas |
| `surface` | `#FBFCFD` | Tarjetas, hojas inferiores, diálogos |
| `surfaceAlt` | `#E9EDF2` | Campos de texto, chips sin seleccionar |
| `border` | `#D5DCE5` | Borde de tarjetas y campos |
| `divider` | `#E3E8EE` | Separadores de lista |
| `textPrimary` | `#1A2230` | Texto principal, títulos |
| `textSecondary` | `#556070` | Subtítulos, etiquetas, valores secundarios |
| `textMuted` | `#8A94A3` | Deshabilitado y placeholders **solamente** |
| `primary` | `#1E2A3D` | AppBar, botón principal, pestaña activa |
| `accent` | `#44679A` | Foco, enlaces, días de gym, serie principal de gráficas |
| `accentSoft` | `#DDE6F2` | Fondo de chip seleccionado, resaltado suave |
| `success` / `successSoft` | `#357A5C` / `#DCEEE5` | Serie guardada, récord, meta alcanzada |
| `warning` / `warningSoft` | `#96671E` / `#F4E9D5` | Validación, línea de meta |
| `error` / `errorSoft` | `#B4473F` / `#F5DEDB` | Eliminar, errores |

**Tema oscuro**

| Token | Hex | Token | Hex |
|-------|-----|-------|-----|
| `background` | `#0E131B` | `primary` | `#C9D5E6` |
| `surface` | `#151C27` | `accent` | `#7FA0CF` |
| `surfaceAlt` | `#1C2533` | `accentSoft` | `#233752` |
| `border` | `#2A3445` | `success` | `#6DBF98` |
| `textPrimary` | `#E4E8EE` | `warning` | `#D9A752` |
| `textSecondary` | `#A0AAB8` | `error` | `#E07A72` |
| `textMuted` | `#6B7686` | | |

**Calendario (5 niveles, de "no fue" a "día de mayor volumen")**

| Nivel | Claro | Oscuro |
|-------|-------|--------|
| 0 | `#E9EDF2` | `#1C2533` |
| 1 | `#C8D5E8` | `#233752` |
| 2 | `#94ADD2` | `#33507A` |
| 3 | `#5F83B8` | `#4D70A3` |
| 4 | `#34557F` | `#7FA0CF` |

**Gráficas (usar en este orden)**

| # | Claro | Oscuro | Nombre |
|---|-------|--------|--------|
| 0 | `#4F74A8` | `#7FA0CF` | azul acero (serie principal) |
| 1 | `#4A9474` | `#6DBF98` | salvia |
| 2 | `#C08A35` | `#D9A752` | ámbar |
| 3 | `#8571AD` | `#A994D1` | lavanda |
| 4 | `#B95A52` | `#E07A72` | ladrillo |
| 5 | `#3F8E9B` | `#6CB7C3` | verde azulado |

### 6.2 Reglas de uso

1. **Prohibido** `Colors.xxx`, `Color(0x...)` y `Colors.grey[n]` fuera de `app_colors.dart` (única excepción: `Colors.transparent`). En widgets se usa `Theme.of(context).colorScheme` o `context.colors` (tokens del tema activo, definido en `app_theme.dart`). Para SnackBars usar `AppSnackBar.success/error/warning/info`.
2. **Nunca blanco puro (`#FFFFFF`) ni negro puro (`#000000`)**: cansan la vista por el contraste excesivo.
3. **Proporción 60‑30‑10:** ~60 % `background`, ~30 % `surface` + texto, ≤10 % `accent`/`primary`. Si una pantalla "se ve azul", sobra acento.
4. **Un solo acento** por pantalla. Los colores de estado (`success`, `warning`, `error`) solo comunican estado, nunca decoran.
5. **Contraste mínimo AA**: 4.5:1 para texto normal, 3:1 para texto grande (≥ 18 pt) e íconos. `textMuted` no se usa para información importante.
6. **El color nunca es la única señal**: un día de gym lleva relleno **y** el número en negrita; un récord lleva color **y** 🏆; un error lleva color **y** texto.
7. Botones:
   - Principal (uno por pantalla): fondo `primary`, texto `onPrimary`.
   - Secundario: borde `border`, texto `textPrimary`.
   - Destructivo: texto `error` (botón de texto); relleno `error` solo en el botón de confirmar dentro del diálogo.
8. SnackBars: fondo `textPrimary` (claro) / `surfaceAlt` (oscuro) con ícono del color de estado. No se pintan SnackBars enteros de verde o rojo.
9. Gráficas:
   - Una serie → `chart[0]`. Varias → `chart[0..5]` en orden; si hay más de 6, agrupar el resto en "Otros" (color `textMuted`).
   - Cuadrícula `chartGrid`, ejes `chartAxis`, meta `chartGoal` en línea punteada.
   - Sin degradados de colores arcoíris ni 3D.
10. Calendario: color por nivel con `AppColors.heatmapLevel(volumenDia, volumenMaxDelPeriodo)`. Hoy = borde `accent` de 2 px. Futuro = número en `textMuted`.
11. Modo oscuro obligatorio: toda pantalla nueva se revisa en claro **y** oscuro antes de cerrar la tarea.
12. Imagen para compartir: siempre `AppColors.share` (paleta clara).
13. Agregar un color nuevo = agregarlo en `app_colors.dart` (en claro **y** oscuro), en esta tabla y en la bitácora.

### 6.3 Mapeo a `ColorScheme` de Material 3 (para `AppTheme`, Fase 0)

| `ColorScheme` | Claro | Oscuro |
|---------------|-------|--------|
| `primary` / `onPrimary` | `primary` / `onPrimary` | `primary` / `onPrimary` |
| `secondary` / `onSecondary` | `accent` / `onAccent` | `accent` / `onAccent` |
| `secondaryContainer` | `accentSoft` | `accentSoft` |
| `surface` / `onSurface` | `surface` / `textPrimary` | `surface` / `textPrimary` |
| `onSurfaceVariant` | `textSecondary` | `textSecondary` |
| `surfaceContainerLowest` | `background` | `background` |
| `surfaceContainerHighest` | `surfaceAlt` | `surfaceAlt` |
| `outline` / `outlineVariant` | `border` / `divider` | `border` / `divider` |
| `error` / `onError` | `error` / `onStatus` | `error` / `onStatus` |
| `errorContainer` | `errorSoft` | `errorSoft` |
| `scrim` | `scrim` | `scrim` |

`scaffoldBackgroundColor` = `background`.

## 7. Flujo de trabajo

1. Tomar una tarea del [PLAN.md](PLAN.md) (en orden de fases).
2. Rama `feat/<tema>` o `fix/<tema>` desde `main`.
3. Commits con *Conventional Commits* (como el historial actual): `feat:`, `fix:`, `refactor:`, `docs:`, `test:`, `chore:`.
4. Antes de cerrar: `flutter analyze`, `flutter test`, probar en el teléfono (claro y oscuro).
5. Marcar la tarea `[x]` en el plan y agregar entrada en la [bitácora](BITACORA.md).
6. Si se cambia el esquema de BD, actualizar [database_review.md](database_review.md).
