# Plan de desarrollo — LC Gym (gym_rep_app)

> Documento vivo. Antes de empezar cualquier fase, revisar este plan, las
> [reglas de arquitectura](ARQUITECTURA.md) y registrar el avance en la
> [bitácora](BITACORA.md).
>
> Última actualización: 2026-12-26

---

## Índice

1. [Qué es la app hoy (estado actual)](#1-qué-es-la-app-hoy-estado-actual)
2. [Diagnóstico: qué se puede mejorar](#2-diagnóstico-qué-se-puede-mejorar)
3. [Nueva estructura de navegación](#3-nueva-estructura-de-navegación)
4. [Dashboard y gráficas: dónde van y qué muestran](#4-dashboard-y-gráficas-dónde-van-y-qué-muestran)
5. [Calendario de asistencia y compartir](#5-calendario-de-asistencia-y-compartir)
6. [Catálogo de máquinas, ejercicios y opciones](#6-catálogo-de-máquinas-ejercicios-y-opciones)
7. [Cambios en base de datos (versión 9)](#7-cambios-en-base-de-datos-versión-9)
8. [Paquetes a agregar](#8-paquetes-a-agregar)
9. [Fases y tareas](#9-fases-y-tareas)
10. [Fuera de alcance por ahora](#10-fuera-de-alcance-por-ahora)

---

## 1. Qué es la app hoy (estado actual)

App Flutter **offline, de un solo usuario**, para registrar series de gimnasio.
Todo se guarda en SQLite en el teléfono (`sqflite`). No hay backend.

### 1.1 Funcionalidades que ya existen

| # | Funcionalidad | Dónde está |
|---|---------------|-----------|
| 1 | Registro inicial del usuario (nombre, apellido, email, contraseña). Solo se muestra si no hay usuarios. | [register_screen.dart](../lib/presentation/auth/screens/register_screen.dart), `AuthWrapper` en [main.dart](../lib/main.dart) |
| 2 | Inicio: saludo "Hola, X! Feliz <día>" y lista de **ejercicios programados para hoy** con peso máximo y meta. | `MyHomePage` en [main.dart](../lib/main.dart) |
| 3 | Programar ejercicios para **el día de la semana actual** (agregar / quitar). | [add_exercise_to_schedule_screen.dart](../lib/presentation/exercises/screens/add_exercise_to_schedule_screen.dart) |
| 4 | Crear ejercicio: nombre (texto libre), reps mín/máx, peso inicial/máximo, meta de peso. | [add_exercise_screen.dart](../lib/presentation/exercises/screens/add_exercise_screen.dart) |
| 5 | Listar, editar y eliminar ejercicios (eliminación lógica, `status = 0`) y **restaurar** eliminados. | [exercise_list_screen.dart](../lib/presentation/exercises/screens/exercise_list_screen.dart), [edit_exercise_screen.dart](../lib/presentation/exercises/screens/edit_exercise_screen.dart) |
| 6 | Pantalla de entrenamiento: número de serie del día, cronómetro de la serie, peso, al detener pide repeticiones, guarda la serie y lista "Series realizadas hoy". | `ExerciseWorkoutScreen` en [exercise_list_screen.dart](../lib/presentation/exercises/screens/exercise_list_screen.dart) |
| 7 | Al guardar una serie se actualizan automáticamente peso inicial, peso máximo y reps mín/máx del ejercicio. | [create_user_exercise_usecase.dart](../lib/application/usecases/create_user_exercise_usecase.dart) |
| 8 | Temporizador de descanso entre series (pausa, reanudar, saltar). Por defecto 3 min. | [rest_timer_screen.dart](../lib/presentation/exercises/screens/rest_timer_screen.dart) |
| 9 | Configuración: nombre del usuario, tiempo de descanso y 8 colores del tema elegibles con color picker. | [settings_screen.dart](../lib/presentation/settings/screens/settings_screen.dart), [theme_service.dart](../lib/presentation/theme/services/theme_service.dart) |

### 1.2 Arquitectura actual

Clean Architecture / DDD en 4 capas:

```
lib/
├── domain/           Entidades + interfaces de repositorio (sin dependencias)
├── application/      Casos de uso (1 clase = 1 acción, método execute)
├── infrastructure/   SQLite: DatabaseHelper, DatabaseConstants, *RepositoryImpl
└── presentation/     Pantallas y servicios de UI (auth, exercises, settings, theme)
```

La inyección de dependencias es manual: `MyHomePage` en `main.dart` crea todos los
repositorios y los ~20 casos de uso, y los pasa por constructor a cada pantalla.

### 1.3 Base de datos actual (versión 8)

| Tabla | Para qué | Campos clave |
|-------|----------|-------------|
| `usuario` | Usuario único | first_name, last_name, email, password, status (TEXT 'true') |
| `exercise` | Ejercicios creados por el usuario | name, min/max_repetitions, initial/max_weight, goal, status |
| `user_exercise` | **Cada serie realizada** | user_id, exercise_id, date (día), time (duración HH:mm:ss), weight, repetitions |
| `exercise_schedule` | Qué ejercicio toca qué día de la semana | user_id, exercise_id, day_of_week (1=lunes … 7=domingo) |
| `rest_time` | Tiempos de descanso con nombre | name ('descanso entre series'), hours, minutes, seconds |
| `theme_config` | Colores personalizados del tema | 8 colores ARGB en INTEGER |

Todas tienen `id` (UUID texto), `status`, `created_at`, `updated_at`.

> **Dato clave para lo nuevo:** `user_exercise` ya guarda la fecha de cada serie.
> Con eso se puede calcular, **sin datos nuevos**, qué días fue la persona al gym,
> rachas, volumen (peso × reps), progreso de peso por ejercicio, etc.
> Las gráficas y el calendario funcionarán desde el primer día con el historial existente.

---

## 2. Diagnóstico: qué se puede mejorar

Ordenado por prioridad. Cada punto se convierte en tarea de la [Fase 0](#fase-0--fundaciones-y-correcciones) o posterior.

### 2.1 Errores o riesgos reales

| # | Problema | Dónde | Propuesta |
|---|----------|-------|-----------|
| E1 | `ExerciseRepositoryImpl.delete()` hace **borrado físico**; el borrado lógico vive en `softDelete()` fuera de la interfaz. `DeleteExerciseUseCase` depende de la implementación concreta (rompe la regla de capas). | [exercise_repository_impl.dart:76](../lib/infrastructure/repositories/exercise_repository_impl.dart#L76), [delete_exercise_usecase.dart](../lib/application/usecases/delete_exercise_usecase.dart) | `delete()` de la interfaz = borrado lógico. El caso de uso depende de `ExerciseRepository`. |
| E2 | `user_exercise`, `exercise_schedule`, `rest_time` y `usuario` tienen columna `status` pero su `delete()` borra físicamente. | `*_repository_impl.dart` | Unificar: todo `delete()` es lógico (`status = 0`). |
| E3 | Los cronómetros usan `Future.delayed` recursivo: se desfasan y se detienen si el teléfono bloquea la pantalla o la app pasa a segundo plano. | `ExerciseWorkoutScreen._runTimer`, `RestTimerScreen._runTimer` | Guardar la hora de inicio y calcular `DateTime.now() - inicio` con un `Timer.periodic` que solo refresca la vista. |
| E4 | No se puede **editar ni borrar una serie** mal registrada. Además, si se borra, el peso máximo del ejercicio no se recalcula. | Pantalla de entrenamiento | Deslizar sobre la serie → editar / eliminar. Recalcular máximos desde `user_exercise`. |
| E5 | El test por defecto (`Counter increments`) prueba un contador que no existe y **falla siempre**. | [widget_test.dart](../test/widget_test.dart) | Reemplazar por tests reales (ver Fase 0). |
| E6 | Contraseña guardada en texto plano y pedida en una app offline de un solo usuario. | `usuario`, `RegisterScreen` | Pedir solo nombre (y opcional apellido). Email/contraseña se quitan del formulario; columnas se dejan por compatibilidad. |
| E7 | Release firmado con la clave **debug** y `applicationId = com.example.gym_rep_app`. Instalar desde otra PC da error de firma. | [build.gradle.kts](../android/app/build.gradle.kts) | Crear keystore propio y cambiar a `com.lcgym.app` (al cambiar el id se instala como app nueva: hacer antes de usuarios reales o exportar datos antes). |

### 2.2 Rendimiento

| # | Problema | Propuesta |
|---|----------|-----------|
| R1 | `CountTodaySeriesUseCase` y `GetTodayExercisesStatsUseCase` traen **todas** las series del usuario y filtran en memoria. Con meses de uso será lento, y el dashboard lo empeoraría. | Consultas SQL por rango de fechas (`WHERE date >= ? AND date < ?`) y agregaciones (`COUNT`, `MAX`, `SUM(weight*repetitions)`, `GROUP BY date`). |
| R2 | `AddExerciseToScheduleScreen` hace una consulta por ejercicio para saber si está programado (N+1). | Una consulta que devuelve todos los `exercise_id` programados del día. |
| R3 | `GetTodayScheduledExercisesUseCase` hace un `getById` por cada programación. | `JOIN exercise` en una sola consulta. |
| R4 | Sin índices. | Índices en `user_exercise(user_id, date)` y `user_exercise(exercise_id, date)`. |

### 2.3 Código y mantenimiento

| # | Problema | Propuesta |
|---|----------|-----------|
| M1 | `main.dart` (588 líneas) crea todos los repos y casos de uso; cada pantalla recibe 5–11 casos de uso por constructor. | Crear `lib/app/di.dart` (raíz de composición) con un `AppDependencies` único, o usar `get_it`. Mover `MyHomePage` a `presentation/home/`. |
| M2 | `exercise_list_screen.dart` contiene dos pantallas (lista + entrenamiento, 799 líneas). | Separar `ExerciseWorkoutScreen` en su propio archivo y extraer widgets. |
| M3 | Colores fijos por todo el código (`Colors.blue`, `Colors.green`, `Colors.orange`, `Colors.red`, `Colors.grey[400]`…). Ignoran el tema. | Usar solo [app_colors.dart](../lib/presentation/theme/app_colors.dart) y el `ColorScheme`. Ver [ARQUITECTURA.md §6](ARQUITECTURA.md#6-reglas-de-colores). |
| M4 | El tema personalizable (8 colores libres) permite combinaciones ilegibles (texto negro sobre fondo negro). | Reemplazar por la paleta fija + selector **Claro / Oscuro / Sistema**. Opcional: elegir solo el color de acento de una lista curada. |
| M5 | `ThemeService` usa APIs obsoletas (`background`, `onBackground`, `Color.value`). | Migrar a `surface` / `surfaceContainer*` y `toARGB32()`. |
| M6 | Código muerto: `ThemeConfigScreen` (no se usa) y `GetTodayExercisesStatsUseCase` (no se usa). | Borrar `ThemeConfigScreen`. Reutilizar la lógica de stats en el dashboard o borrarla. |
| M7 | `DatabaseConstants` existe pero los repositorios usan strings literales (`'user_exercise'`, `'status'`). | Usar las constantes en todos los repositorios. |
| M8 | `print()` en `DatabaseHelper`. | `debugPrint` o `dart:developer log`. |
| M9 | [database_review.md](database_review.md) está desactualizado (dice versión 6). | Actualizarlo al terminar la migración v9. |
| M10 | Textos de fechas armados a mano (`'${d.day}/${d.month}'`, lista de días en español repetida). | `intl` con locale `es`. |

### 2.4 Experiencia de uso

| # | Problema | Propuesta |
|---|----------|-----------|
| U1 | Solo se puede programar el **día de hoy**; no se puede armar la rutina de la semana. | Selector L M M J V S D en la pantalla de programación (con el día actual preseleccionado). |
| U2 | Dos FAB apilados ("lista" y "+") sin etiqueta; no se entiende cuál es cuál. | Barra de navegación inferior (ver §3). Un solo FAB contextual por pantalla. |
| U3 | El nombre del ejercicio es texto libre: "press banca", "Press de Banca", "press banca " se vuelven 3 ejercicios y las estadísticas se parten. | Catálogo con buscador + opción "escribir otro" (ver §6). |
| U4 | En la pantalla de entrenamiento no se ve qué hizo la última vez. | Tarjeta "Última vez: 40 kg × 10, 10 kg × 8 …" y mini‑gráfica (ver §4.4). |
| U5 | Al terminar el descanso no hay aviso si la persona no está mirando. | Vibración + sonido corto al llegar a 0. |
| U6 | No hay respaldo: si se borra la app se pierde todo. | Exportar / importar respaldo (archivo JSON) desde Configuración. |

---

## 3. Nueva estructura de navegación

Pasar de "inicio + FABs" a una **barra de navegación inferior con 4 pestañas**.
Configuración queda como ícono en la AppBar.

```
┌───────────────────────────────────────┐
│  LC Gym                          ⚙️   │  ← AppBar (Configuración)
├───────────────────────────────────────┤
│                                       │
│          contenido de la pestaña      │
│                                       │
├─────────┬─────────┬─────────┬─────────┤
│  🏠 Hoy │📊Progreso│📅Calendario│🏋️Ejercicios│ ← NavigationBar (Material 3)
└─────────┴─────────┴─────────┴─────────┘
```

| Pestaña | Contenido | Viene de |
|---------|-----------|----------|
| **Hoy** | Saludo, resumen de la semana (mini), ejercicios programados de hoy, botón "Empezar". | `MyHomePage` actual, mejorado |
| **Progreso** | Dashboard con indicadores y gráficas generales. | Nuevo |
| **Calendario** | Calendario de asistencia mes / año + compartir. | Nuevo |
| **Ejercicios** | Mis ejercicios (buscar, filtrar por grupo muscular), crear desde catálogo, eliminados, detalle con gráficas. | `ExerciseListScreen` actual, mejorado |

La pantalla de entrenamiento, el descanso, crear/editar ejercicio y programación
se abren **encima** de las pestañas (rutas normales con `Navigator.push`).

---

## 4. Dashboard y gráficas: dónde van y qué muestran

Regla: **cada gráfica responde una pregunta concreta**. Si no responde nada útil, no va.

Todas las gráficas se calculan desde `user_exercise` (series) + `exercise` (+ grupo muscular, tras la Fase 1).
Definiciones usadas en todo el documento:

- **Día de gym (asistencia):** un día con al menos 1 serie registrada (`status = 1`), o marcado a mano (ver §5.2).
- **Volumen:** `Σ peso × repeticiones` de las series.
- **1RM estimado (Epley):** `peso × (1 + reps / 30)`. Se muestra como "fuerza estimada".
- **Racha:** días de gym consecutivos según la meta semanal (ver §4.2).

### 4.1 Pestaña "Hoy" — resumen pequeño (arriba de los ejercicios de hoy)

Pregunta: *¿cómo voy esta semana?*

```
┌───────────────────────────────────────┐
│ Hola, Luis!  Feliz viernes            │
│                                       │
│ ┌───────────────────────────────────┐ │
│ │ Esta semana        3 de 4 días ✓  │ │
│ │  L   M   M   J   V   S   D        │ │
│ │  ●   ○   ●   ●   ◐   ·   ·        │ │ ← ● fue  ○ no fue  ◐ hoy  · futuro
│ │ 🔥 Racha: 5 semanas               │ │
│ └───────────────────────────────────┘ │
│                                       │
│ Ejercicios de hoy               [＋]  │
│ ┌───────────────────────────────────┐ │
│ │ Prensa 45°   máx 120 kg  meta 140 │ │
│ │ ▓▓▓▓▓▓▓▓▓▓▓▓▓▓░░░░  86% de la meta│ │ ← barra de progreso a la meta
│ └───────────────────────────────────┘ │
└───────────────────────────────────────┘
```

- Fila de 7 días de la semana (no es gráfica pesada; es un widget simple).
- Barra de progreso hacia la meta por ejercicio (ya existe `goal` y `maxWeight`).

### 4.2 Pestaña "Progreso" — dashboard general

Selector de periodo arriba: **Semana · Mes · 3 meses · Año**.

```
┌───────────────────────────────────────┐
│  [Semana] [Mes] [3M] [Año]            │
│ ┌────────┐┌────────┐┌────────┐┌──────┐│
│ │ 14     ││ 🔥 5   ││ 186    ││ 32 t ││ ← KPIs
│ │ días   ││ semanas││ series ││volumen│
│ │ ▲ +3   ││ racha  ││ ▲ 12%  ││ ▲ 8% ││ ← comparación con el periodo anterior
│ └────────┘└────────┘└────────┘└──────┘│
│                                       │
│ Días por semana            (barras)   │
│  4┤    ▇     ▇  ▇                     │
│  2┤ ▇  ▇  ▇  ▇  ▇  ▇                  │
│   └─S1─S2─S3─S4─S5─S6──  - - meta - - │
│                                       │
│ Volumen por grupo muscular (barras ↔) │
│  Piernas  ▇▇▇▇▇▇▇▇▇▇▇ 38%             │
│  Espalda  ▇▇▇▇▇▇▇ 24%                 │
│  Pecho    ▇▇▇▇▇ 18%                   │
│                                       │
│ Ejercicios con más progreso           │
│  1. Prensa 45°     +20 kg  ▁▂▃▅▇      │ ← sparkline
│  2. Jalón al pecho +10 kg  ▁▃▄▅▆      │
│                                       │
│ Récords personales recientes 🏆       │
│  12 dic · Press pecho máq. · 70 kg×8  │
└───────────────────────────────────────┘
```

| Bloque | Pregunta que responde | Tipo | Cálculo |
|--------|----------------------|------|---------|
| KPI Días | ¿Cuántos días fui? | Número + variación | `COUNT(DISTINCT date)` en el periodo vs. periodo anterior |
| KPI Racha | ¿Estoy siendo constante? | Número | Semanas seguidas cumpliendo la **meta semanal de días** (configurable, por defecto 3). Se usa racha **semanal** y no diaria porque nadie va al gym todos los días. |
| KPI Series | ¿Cuánto trabajo hice? | Número + variación | `COUNT(*)` |
| KPI Volumen | ¿Cuánto peso moví? | Número (kg o toneladas) | `SUM(weight * repetitions)` |
| Días por semana | ¿Cumplo mi meta semana a semana? | Barras verticales + línea de meta | Últimas 8 semanas (mes) / 12 (3M) / 52 agrupadas por mes (año) |
| Volumen por grupo muscular | ¿Estoy descuidando algún grupo? | Barras horizontales ordenadas | `SUM(weight*reps) GROUP BY muscle_group` (requiere Fase 1) |
| Más progreso | ¿Dónde estoy mejorando? | Lista + sparkline | Diferencia entre 1RM estimado al inicio y al final del periodo |
| Récords personales | ¿Qué logré? | Lista | Series donde el peso superó el máximo anterior del ejercicio |

> No usar gráfica de pastel/dona para grupos musculares: con 8–12 grupos no se leen.
> Barras horizontales ordenadas de mayor a menor.

### 4.3 Detalle de un ejercicio (desde la pestaña "Ejercicios")

Al tocar un ejercicio se abre su **detalle** (hoy abre directamente "editar"; editar pasa a un ícono ✏️).

```
┌───────────────────────────────────────┐
│ ← Prensa 45°                    ✏️ 🗑 │
│ Piernas · Máquina                     │
│ ┌────────┐┌────────┐┌────────┐        │
│ │ 120 kg ││ 138 kg ││ 24     │        │
│ │ máximo ││ 1RM est││sesiones│        │
│ └────────┘└────────┘└────────┘        │
│                                       │
│ Peso máximo por sesión      (línea)   │
│ 140┤- - - - - - - - - - - meta - -    │
│ 120┤              ●──●───●            │
│ 100┤     ●──●──●─╯                    │
│  80┤ ●──╯                             │
│    └──────────────────────────        │
│  [Peso máx] [1RM] [Volumen]           │ ← cambia la métrica de la línea
│                                       │
│ Historial                             │
│  20 dic · 4 series · 120×8 120×7 ...  │
│  17 dic · 4 series · 115×10 ...       │
└───────────────────────────────────────┘
```

| Bloque | Tipo | Cálculo |
|--------|------|---------|
| Peso máximo por sesión | Línea con puntos + línea punteada de **meta** | `MAX(weight) GROUP BY date` |
| 1RM estimado por sesión | Línea | `MAX(weight * (1 + reps/30)) GROUP BY date` |
| Volumen por sesión | Barras | `SUM(weight*reps) GROUP BY date` |
| Historial | Lista agrupada por día | Series de ese ejercicio, más recientes primero, con editar/eliminar |

### 4.4 Pantalla de entrenamiento — contexto mínimo

Pregunta: *¿qué hice la última vez para superarlo hoy?*

- Tarjeta compacta arriba del cronómetro: **"Última vez (17 dic): 115×10 · 115×9 · 115×8"**.
- Sparkline (sin ejes) de las últimas 8 sesiones del peso máximo.
- Si la serie que se guarda supera el máximo histórico → aviso **"¡Nuevo récord! 🏆"**.

No poner gráficas grandes aquí: la pantalla debe seguir siendo rápida de usar con una mano.

### 4.5 Resumen de ubicación de gráficas

| Pantalla | Qué se agrega | Peso visual |
|----------|---------------|-------------|
| Hoy | Fila semanal de días + racha + barra de progreso a la meta | Bajo |
| Progreso | 4 KPIs + barras días/semana + barras volumen por grupo + top progreso + récords | Alto (es su propósito) |
| Detalle de ejercicio | 3 KPIs + línea de progreso con meta + historial | Medio |
| Entrenamiento | "Última vez" + sparkline + aviso de récord | Mínimo |
| Calendario | Mapa de días (ver §5) | Medio |

---

## 5. Calendario de asistencia y compartir

### 5.1 Pestaña "Calendario"

Selector arriba: **Mes | Año**.

**Vista mes**

```
┌───────────────────────────────────────┐
│   [ Mes ]  Año            Compartir ⤴ │
│      ‹   Diciembre 2026   ›           │
│  L   M   M   J   V   S   D            │
│     1   2   3   4   5   6             │
│    (●) (●)  ·  (●)  ·   ·             │
│  7   8   9  10  11  12  13            │
│ (●)  ·  (●)(●)  ·  (●)  ·             │
│ ...                                   │
│ ───────────────────────────────────── │
│ 14 días · 186 series · racha 5 sem    │ ← resumen del mes
└───────────────────────────────────────┘
```

- Día con gym = círculo relleno con el color de acento. La intensidad del relleno
  puede variar según el volumen del día (4 niveles, ver `AppColors.heatmapLight`).
- Hoy = borde marcado. Días futuros = texto atenuado.
- **Tocar un día** → hoja inferior con lo que se hizo: ejercicios, series, volumen
  y duración total. Desde ahí también se puede "marcar como día de gym" (ver §5.2).

**Vista año**

```
┌───────────────────────────────────────┐
│   Mes  [ Año ]            Compartir ⤴ │
│          ‹   2026   ›                 │
│  Ene        Feb        Mar            │
│  ▪▫▪▪▫▫▫    ▪▪▫▪▫▫▫    ...            │ ← 12 mini‑meses en cuadrícula 3×4
│  ...                                  │
│  Oct        Nov        Dic            │
│ ───────────────────────────────────── │
│ 168 días en 2026 · mejor mes: Mar (18)│
└───────────────────────────────────────┘
```

- 12 mini‑calendarios (3 columnas × 4 filas) con cuadritos por día, coloreados
  igual que la vista mes. Tocar un mes abre ese mes en la vista mes.

### 5.2 De dónde salen los días marcados

1. **Automático:** cualquier día con al menos una serie registrada.
2. **Manual (nuevo):** tabla `gym_attendance` para marcar días en que la persona fue
   pero no registró series (por ejemplo, solo cardio, o olvidó registrar).
   Desde la hoja del día: "Marcar como día de gym" / "Quitar marca".

Un día cuenta como asistencia si cumple (1) **o** (2).

### 5.3 Compartir (mes o año completo)

Botón **Compartir ⤴** en la AppBar del calendario → hoja con dos opciones:

- **Compartir este mes** (el mes que se está viendo)
- **Compartir todo el año** (el año que se está viendo)

Se genera una **imagen PNG** (no captura de pantalla) diseñada para redes:

```
┌─────────────────────────────┐
│  LC GYM                     │
│  Luis · Diciembre 2026      │
│                             │
│  L  M  M  J  V  S  D        │
│  ●  ●  ·  ●  ·  ·  ·        │
│  ●  ·  ●  ●  ·  ●  ·        │
│  ...                        │
│                             │
│  14 días   🔥 5 semanas     │
│  186 series · 32 t movidas  │
└─────────────────────────────┘
```

- Formato vertical **1080 × 1350** (sirve para Instagram, WhatsApp y estados).
- Versión año: los 12 mini‑meses + total de días + mejor mes + racha más larga.
- Implementación: widget dedicado `ShareableCalendarCard` fuera de pantalla
  → `RepaintBoundary.toImage(pixelRatio: 3)` → PNG en carpeta temporal
  (`path_provider`) → `share_plus` (abre el menú nativo de compartir).
- La imagen usa siempre la paleta clara (se ve bien en cualquier fondo de chat).
- Opción en la hoja: incluir o no el nombre de la persona.

### 5.4 Decisión técnica: calendario propio vs. paquete

Se recomienda **calendario propio** (un `GridView` de 7 columnas) en lugar de
`table_calendar`, porque:

- la vista año (12 mini‑meses) no existe en los paquetes comunes;
- la imagen para compartir necesita el mismo dibujo sin interacción;
- son ~150 líneas y se controla 100 % el estilo con `AppColors`.

---

## 6. Catálogo de máquinas, ejercicios y opciones

Objetivo: que la persona **elija de una lista** (rápido y sin errores de escritura)
y, si no encuentra lo que busca, **pueda escribir uno propio**, que se guarda y
queda disponible la próxima vez.

Patrón de UI común para todos los selectores (`CatalogPicker`):

```
┌───────────────────────────────────────┐
│ 🔍 Buscar máquina...                  │
│ [Todos] [Máquina] [Polea] [Libre] ... │ ← chips de filtro
│ ───────────────────────────────────── │
│  Prensa de piernas 45°                │
│  Sentadilla hack                      │
│  Extensión de cuádriceps              │
│  ...                                  │
│ ───────────────────────────────────── │
│  ＋ Escribir otra: "prensa horizon…"   │ ← usa lo escrito en el buscador
└───────────────────────────────────────┘
```

- El buscador ignora mayúsculas y tildes ("extension" encuentra "Extensión").
- Lo que el usuario escribe se guarda con `is_custom = 1` y aparece primero la
  próxima vez, marcado como "Personalizado". Se puede editar o eliminar (lógico).
- Los elementos del catálogo base (`is_custom = 0`) no se pueden borrar, solo ocultar.

### 6.1 Nuevo flujo "Crear ejercicio"

```
Paso 1  ¿Qué ejercicio?   → Catálogo de ejercicios (buscador) o "Escribir otro"
          │  si elige del catálogo, se autocompletan grupo muscular y equipo
          ▼
Paso 2  Grupo muscular     → Chips (selección única)   + "Otro"
        Máquina / equipo   → CatalogPicker de equipos  + "Escribir otra"
          ▼
Paso 3  Opcionales         → Rango de reps (presets: 4‑6 · 6‑8 · 8‑12 · 12‑15 · 15‑20 · Otro)
                             Peso inicial, meta de peso
                             Días de la semana (L M M J V S D)   ← programa directo
          ▼
        Guardar
```

### 6.2 Grupos musculares (semilla)

| Grupo | Grupo | Grupo |
|-------|-------|-------|
| Pecho | Espalda | Hombros |
| Bíceps | Tríceps | Antebrazos |
| Cuádriceps | Isquiotibiales | Glúteos |
| Pantorrillas | Aductores / abductores | Abdomen / core |
| Lumbar | Cardio | Cuerpo completo |

### 6.3 Máquinas y equipos (semilla)

Tipo de equipo: `maquina`, `polea`, `peso_libre`, `peso_corporal`, `cardio`, `otro`.

| Máquina / equipo | Tipo | Grupo principal |
|------------------|------|-----------------|
| Prensa de piernas 45° | maquina | Cuádriceps |
| Prensa de piernas horizontal | maquina | Cuádriceps |
| Sentadilla hack | maquina | Cuádriceps |
| Máquina Smith | maquina | Cuerpo completo |
| Extensión de cuádriceps | maquina | Cuádriceps |
| Curl femoral acostado | maquina | Isquiotibiales |
| Curl femoral sentado | maquina | Isquiotibiales |
| Máquina de aductores | maquina | Aductores / abductores |
| Máquina de abductores | maquina | Aductores / abductores |
| Patada de glúteo en máquina | maquina | Glúteos |
| Hip thrust en máquina | maquina | Glúteos |
| Pantorrilla de pie | maquina | Pantorrillas |
| Pantorrilla sentado | maquina | Pantorrillas |
| Press de pecho en máquina | maquina | Pecho |
| Press inclinado en máquina | maquina | Pecho |
| Pec deck / aperturas | maquina | Pecho |
| Fondos asistidos | maquina | Tríceps |
| Dominadas asistidas | maquina | Espalda |
| Remo en máquina (hammer) | maquina | Espalda |
| Remo en T | maquina | Espalda |
| Pullover en máquina | maquina | Espalda |
| Press de hombro en máquina | maquina | Hombros |
| Elevaciones laterales en máquina | maquina | Hombros |
| Deltoide posterior (pec deck invertido) | maquina | Hombros |
| Curl de bíceps en máquina (Scott) | maquina | Bíceps |
| Extensión de tríceps en máquina | maquina | Tríceps |
| Abdominales en máquina | maquina | Abdomen / core |
| Rotación de torso | maquina | Abdomen / core |
| Banco de hiperextensiones | maquina | Lumbar |
| Jalón al pecho (polea alta) | polea | Espalda |
| Remo sentado en polea baja | polea | Espalda |
| Cruce de poleas (crossover) | polea | Pecho |
| Polea para tríceps | polea | Tríceps |
| Polea para bíceps | polea | Bíceps |
| Face pull en polea | polea | Hombros |
| Barra olímpica | peso_libre | Cuerpo completo |
| Barra Z | peso_libre | Bíceps |
| Mancuernas | peso_libre | Cuerpo completo |
| Kettlebell | peso_libre | Cuerpo completo |
| Banco plano | peso_libre | Pecho |
| Banco inclinado / declinado | peso_libre | Pecho |
| Rack de sentadilla | peso_libre | Cuádriceps |
| Barra de dominadas | peso_corporal | Espalda |
| Paralelas | peso_corporal | Tríceps |
| Peso corporal (sin equipo) | peso_corporal | Cuerpo completo |
| Bandas elásticas | otro | Cuerpo completo |
| Caminadora | cardio | Cardio |
| Bicicleta estática | cardio | Cardio |
| Elíptica | cardio | Cardio |
| Escaladora | cardio | Cardio |
| Remo ergómetro | cardio | Cardio |

### 6.4 Ejercicios (semilla) — nombre + grupo + equipo sugerido

| Ejercicio | Grupo | Equipo |
|-----------|-------|--------|
| Press de banca plano | Pecho | Barra olímpica |
| Press de banca inclinado con mancuernas | Pecho | Mancuernas |
| Press de pecho en máquina | Pecho | Press de pecho en máquina |
| Aperturas en pec deck | Pecho | Pec deck / aperturas |
| Cruce de poleas | Pecho | Cruce de poleas (crossover) |
| Jalón al pecho | Espalda | Jalón al pecho (polea alta) |
| Remo sentado en polea | Espalda | Remo sentado en polea baja |
| Remo con barra | Espalda | Barra olímpica |
| Remo con mancuerna a una mano | Espalda | Mancuernas |
| Dominadas | Espalda | Barra de dominadas |
| Peso muerto | Espalda | Barra olímpica |
| Press militar | Hombros | Barra olímpica |
| Press de hombro con mancuernas | Hombros | Mancuernas |
| Elevaciones laterales | Hombros | Mancuernas |
| Face pull | Hombros | Face pull en polea |
| Curl de bíceps con barra | Bíceps | Barra Z |
| Curl martillo | Bíceps | Mancuernas |
| Curl en banco Scott | Bíceps | Curl de bíceps en máquina (Scott) |
| Extensión de tríceps en polea | Tríceps | Polea para tríceps |
| Press francés | Tríceps | Barra Z |
| Fondos en paralelas | Tríceps | Paralelas |
| Sentadilla con barra | Cuádriceps | Rack de sentadilla |
| Prensa de piernas | Cuádriceps | Prensa de piernas 45° |
| Sentadilla hack | Cuádriceps | Sentadilla hack |
| Extensión de cuádriceps | Cuádriceps | Extensión de cuádriceps |
| Zancadas | Cuádriceps | Mancuernas |
| Peso muerto rumano | Isquiotibiales | Barra olímpica |
| Curl femoral acostado | Isquiotibiales | Curl femoral acostado |
| Hip thrust | Glúteos | Barra olímpica |
| Patada de glúteo | Glúteos | Patada de glúteo en máquina |
| Abducción de cadera | Aductores / abductores | Máquina de abductores |
| Elevación de talones de pie | Pantorrillas | Pantorrilla de pie |
| Crunch en máquina | Abdomen / core | Abdominales en máquina |
| Plancha | Abdomen / core | Peso corporal (sin equipo) |
| Elevación de piernas colgado | Abdomen / core | Barra de dominadas |
| Hiperextensiones | Lumbar | Banco de hiperextensiones |
| Caminata / carrera | Cardio | Caminadora |
| Bicicleta | Cardio | Bicicleta estática |

### 6.5 Otras opciones que pasan a ser "lista + escribir otro"

| Campo | Lista predefinida | ¿Permite escribir? |
|-------|-------------------|--------------------|
| Nombre del ejercicio | §6.4 | Sí |
| Máquina / equipo | §6.3 | Sí |
| Grupo muscular | §6.2 | Sí |
| Rango de repeticiones | 4‑6 · 6‑8 · 8‑12 · 12‑15 · 15‑20 | Sí (mín / máx a mano) |
| Tiempo de descanso | 0:45 · 1:00 · 1:30 · 2:00 · 3:00 · 5:00 | Sí (mm:ss) |
| Peso en la serie | Botones rápidos −2.5 / +2.5 / +5 sobre el último peso | Sí (campo numérico) |
| Repeticiones en la serie | Chips del rango del ejercicio (p. ej. 8 9 10 11 12) | Sí |
| Unidad de peso | kg · lb (en Configuración) | No |

---

## 7. Cambios en base de datos (versiones 9 y 10)

> **Actualización 2026-12-26:** la tabla `app_setting` y los índices (§7.3) se adelantaron
> a la Fase 0 como **versión 9** (hacía falta guardar el modo claro/oscuro). El resto de
> esta sección (catálogo, asistencia, columnas nuevas) será la migración **`oldVersion < 10`**
> de la Fase 1, siguiendo las reglas de [ARQUITECTURA.md §4](ARQUITECTURA.md#4-reglas-de-base-de-datos).

### 7.1 Tablas nuevas

```sql
CREATE TABLE muscle_group (
  id TEXT PRIMARY KEY NOT NULL,
  name TEXT NOT NULL,
  is_custom INTEGER NOT NULL DEFAULT 0,
  sort_order INTEGER NOT NULL DEFAULT 0,
  status INTEGER NOT NULL DEFAULT 1,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);

CREATE TABLE equipment (
  id TEXT PRIMARY KEY NOT NULL,
  name TEXT NOT NULL,
  type TEXT NOT NULL,                 -- maquina | polea | peso_libre | peso_corporal | cardio | otro
  muscle_group_id TEXT,               -- grupo principal sugerido
  is_custom INTEGER NOT NULL DEFAULT 0,
  status INTEGER NOT NULL DEFAULT 1,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  FOREIGN KEY (muscle_group_id) REFERENCES muscle_group(id)
);

CREATE TABLE exercise_template (      -- catálogo de ejercicios sugeridos
  id TEXT PRIMARY KEY NOT NULL,
  name TEXT NOT NULL,
  muscle_group_id TEXT NOT NULL,
  equipment_id TEXT,
  is_custom INTEGER NOT NULL DEFAULT 0,
  status INTEGER NOT NULL DEFAULT 1,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  FOREIGN KEY (muscle_group_id) REFERENCES muscle_group(id),
  FOREIGN KEY (equipment_id) REFERENCES equipment(id)
);

CREATE TABLE gym_attendance (         -- marcas manuales de asistencia
  id TEXT PRIMARY KEY NOT NULL,
  user_id TEXT NOT NULL,
  date TEXT NOT NULL,                 -- 'YYYY-MM-DD'
  note TEXT,
  status INTEGER NOT NULL DEFAULT 1,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  FOREIGN KEY (user_id) REFERENCES usuario(id),
  UNIQUE(user_id, date)
);

CREATE TABLE app_setting (            -- preferencias clave/valor
  id TEXT PRIMARY KEY NOT NULL,
  key TEXT NOT NULL UNIQUE,           -- theme_mode, weight_unit, weekly_goal_days, share_show_name
  value TEXT NOT NULL,
  status INTEGER NOT NULL DEFAULT 1,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);
```

> **Implementado (v10):** `equipment` y `exercise_template` también tienen `sort_order`,
> y `exercise_template.muscle_group_id` admite NULL (un nombre escrito a mano puede no tener grupo).
> La semilla vive en `lib/infrastructure/database/seeds/catalog_seed.dart`.

Los IDs de la semilla son **fijos y legibles** (`mg_pecho`, `eq_prensa_45`, `tpl_press_banca`)
para que la semilla sea idempotente (`INSERT OR IGNORE`) y se pueda ampliar en versiones futuras.

### 7.2 Columnas nuevas en tablas existentes

```sql
ALTER TABLE exercise ADD COLUMN muscle_group_id TEXT;   -- NULL = "sin clasificar" para los existentes
ALTER TABLE exercise ADD COLUMN equipment_id TEXT;
ALTER TABLE exercise ADD COLUMN template_id TEXT;       -- de qué plantilla salió (opcional)
ALTER TABLE user_exercise ADD COLUMN note TEXT;         -- nota opcional por serie
```

Los ejercicios que ya existen quedan "Sin clasificar". En la pestaña Ejercicios se
muestra un aviso: *"Tienes 5 ejercicios sin grupo muscular — clasificar"*, para que
el dashboard por grupo muscular sea útil.

### 7.3 Índices

```sql
CREATE INDEX IF NOT EXISTS idx_user_exercise_user_date ON user_exercise(user_id, date);
CREATE INDEX IF NOT EXISTS idx_user_exercise_exercise_date ON user_exercise(exercise_id, date);
CREATE INDEX IF NOT EXISTS idx_gym_attendance_user_date ON gym_attendance(user_id, date);
```

### 7.4 Normalizar la fecha de `user_exercise.date`

Hoy se guarda como ISO completo de medianoche (`2026-12-20T00:00:00.000`).
Se mantiene así por compatibilidad, pero **todas las consultas nuevas** agrupan por
`substr(date, 1, 10)` para obtener `YYYY-MM-DD`. Ver regla en ARQUITECTURA.md §4.

---

## 8. Paquetes a agregar

Verificar la última versión estable en pub.dev al momento de implementar.

| Paquete | Para qué | Fase |
|---------|----------|------|
| `fl_chart` | Barras, líneas y sparklines del dashboard | 3 |
| `share_plus` | Menú nativo de compartir la imagen del calendario | 2 |
| `path_provider` | Carpeta temporal para el PNG y para respaldos | 2 |
| `intl` (+ `flutter_localizations`) | Fechas y nombres de meses/días en español | 0 |
| `get_it` *(opcional)* | Inyección de dependencias si `AppDependencies` se queda corto | 0 |
| `vibration` o `HapticFeedback` (nativo) | Aviso al terminar el descanso | 4 |

Quitar `flutter_colorpicker` cuando se elimine el tema de colores libres (M4).

---

## 9. Fases y tareas

Cada fase termina con: app compilando, `flutter analyze` sin errores, tests en verde,
instalada y probada en el teléfono, y una entrada en la [bitácora](BITACORA.md).

### Fase 0 — Fundaciones y correcciones

Objetivo: dejar la base lista para crecer sin romper lo que existe.

**Estado: ✅ completada el 2026-12-26** (ver [bitácora](BITACORA.md)).

- [x] Aplicar la paleta: `ThemeData` claro y oscuro construidos desde [app_colors.dart](../lib/presentation/theme/app_colors.dart) (`AppTheme.light()` / `AppTheme.dark()`).
- [x] Reemplazar todos los `Colors.xxx` sueltos por tokens del tema (M3).
- [x] Configuración → Apariencia: Claro / Oscuro / Sistema (reemplaza los 8 colores libres) (M4, M5).
- [x] Eliminar `ThemeConfigScreen` y código muerto (M6).
- [x] Raíz de composición `lib/app/di.dart`; `main.dart` queda en < 60 líneas (M1).
- [x] Separar `ExerciseWorkoutScreen` en su archivo (M2).
- [x] Borrado lógico unificado en todos los repositorios; `DeleteExerciseUseCase` depende de la interfaz (E1, E2).
- [x] Usar `DatabaseConstants` en todos los repositorios; `print` → `debugPrint` (M7, M8).
- [x] Cronómetros basados en hora de inicio (E3).
- [x] Editar / eliminar serie + recálculo de máximos (E4).
- [x] Consultas SQL por rango y agregadas para las series (R1–R3) + índices (R4).
- [x] Registro simplificado (solo nombre) (E6).
- [x] `intl` en español para fechas (M10).
- [x] Tests: casos de uso de series y estadísticas con `sqflite_common_ffi` en memoria; borrar el test del contador (E5).
- [x] *(adelantado)* BD v9: tabla `app_setting` (para guardar el modo de apariencia) e índices de `user_exercise`.

### Fase 1 — Catálogo de máquinas y ejercicios

**Estado: ✅ completada el 2026-12-26** (ver [bitácora](BITACORA.md)).

- [x] Migración **v10**: tablas, columnas y semillas (§7). `app_setting` e índices ya existen desde la v9 (Fase 0).
- [x] Entidades + repositorio + casos de uso: `MuscleGroup`, `Equipment`, `ExerciseTemplate` (`CatalogRepository`, `usecases/catalog/`). `AppSetting` ya estaba desde la Fase 0.
- [x] Widget reutilizable `CatalogPicker` (buscar sin tildes, filtros, "escribir otro", quitar personalizados).
- [x] Nuevo flujo "Crear ejercicio" en 3 pasos (§6.1) con presets de reps — una sola pantalla con 3 secciones numeradas, compartida con "Editar".
- [x] Editar ejercicio: permitir cambiar grupo y equipo (y días de la semana).
- [x] Programación por día de la semana con selector L–D (U1).
- [x] Aviso "ejercicios sin clasificar" en Mis ejercicios + buscador y filtro por grupo.
- [x] Presets de tiempo de descanso en Configuración.
- [x] *(extra)* No se permiten dos ejercicios con el mismo nombre (ignora mayúsculas/tildes) — resuelve U3.

### Fase 2 — Navegación y calendario

- [ ] `NavigationBar` con 4 pestañas (§3); mover inicio a `presentation/home/`.
- [ ] Caso de uso `GetAttendanceDaysUseCase(userId, desde, hasta)` → días con series ∪ marcas manuales, con volumen por día.
- [ ] Vista mes (§5.1) con detalle del día en hoja inferior.
- [ ] Marcar / quitar día de gym manual (`gym_attendance`).
- [ ] Vista año con 12 mini‑meses.
- [ ] `ShareableCalendarCard` (mes y año) + exportar PNG + `share_plus` (§5.3).
- [ ] Fila semanal + racha en la pestaña Hoy (§4.1).

### Fase 3 — Dashboard y gráficas

- [ ] Casos de uso de estadísticas: `GetPeriodSummaryUseCase` (KPIs + comparación), `GetWeeklyFrequencyUseCase`, `GetVolumeByMuscleGroupUseCase`, `GetTopProgressUseCase`, `GetPersonalRecordsUseCase`, `GetExerciseHistoryUseCase`.
- [ ] Pestaña Progreso con selector de periodo (§4.2).
- [ ] Pantalla Detalle de ejercicio con línea de progreso + meta + historial (§4.3).
- [ ] Pantalla de entrenamiento: "Última vez", sparkline y aviso de récord (§4.4).
- [ ] Meta semanal de días configurable (para racha y línea de meta).
- [ ] Estados vacíos claros en cada gráfica ("Registra tu primera serie para ver tu progreso").

### Fase 4 — Pulido

- [ ] Vibración / sonido al terminar el descanso (U5).
- [ ] Botones rápidos de peso (±2.5 / +5) y chips de repeticiones.
- [ ] Unidad kg / lb.
- [ ] Exportar / importar respaldo JSON (U6).
- [ ] Keystore propio de release + `applicationId` definitivo (E7).
- [ ] Actualizar Gradle / AGP / Kotlin a las versiones que pide Flutter.
- [ ] Actualizar [database_review.md](database_review.md) y README.

---

## 10. Fuera de alcance por ahora

- Sincronización en la nube / varias cuentas / login real.
- Rutinas compartidas entre usuarios o red social.
- Planes de entrenamiento generados automáticamente.
- Integración con relojes o Google Fit / Health Connect.

Se pueden reevaluar después de la Fase 4.
