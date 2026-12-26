# Bitácora — LC Gym

> Registro cronológico de lo que se hace en el proyecto: qué cambió, por qué y qué
> quedó pendiente. La entrada más reciente va **arriba**.
>
> Relacionado: [PLAN.md](PLAN.md) · [ARQUITECTURA.md](ARQUITECTURA.md)

## Cómo escribir una entrada

```markdown
### AAAA-MM-DD — Título corto
**Fase:** 0 | 1 | 2 | 3 | 4 | — · **Tipo:** feat | fix | refactor | docs | chore
**Hecho:**
- ...
**Decisiones:** (por qué se eligió algo, alternativas descartadas)
**Pendiente / problemas:**
- ...
**Commits:** `abc1234`
```

---

## 2026-12-26 — Fase 1 completada: catálogo de máquinas y ejercicios

**Fase:** 1 · **Tipo:** feat

**Hecho:**
- **BD v10:** tablas `muscle_group`, `equipment`, `exercise_template`, `gym_attendance` (para la
  Fase 2); columnas `exercise.muscle_group_id / equipment_id / template_id` y `user_exercise.note`;
  índice `idx_gym_attendance_user_date`. Semilla idempotente con 15 grupos, 51 equipos y 38
  ejercicios (`seeds/catalog_seed.dart`).
- **Dominio:** entidades `MuscleGroup`, `Equipment` (+ `EquipmentType`), `ExerciseTemplate`;
  `Catalog` (búsquedas por id y texto "Grupo · Equipo"); `TextNormalizer` (sin tildes/mayúsculas);
  `Exercise` con grupo, equipo y plantilla, y `copyWith` que permite vaciar campos.
- **Casos de uso:** `GetCatalog`, `AddCustomMuscleGroup / Equipment / ExerciseTemplate` (sin
  duplicar), `DeleteCustomCatalogItem` (solo personalizados), `Get/SetExerciseScheduleDays`.
  `Create/UpdateExercise` rechazan nombres repetidos (`DuplicateExerciseNameException`).
- **UI:**
  - `CatalogPicker`: hoja con buscador, chips de filtro, "Usar «texto»" y quitar personalizados.
  - `ExerciseFormScreen` (crear y editar): ejercicio del catálogo → grupo y máquina se
    autocompletan → rango de reps (4‑6 … 15‑20 / Otro), peso inicial, meta y días L–D.
    Reemplaza `AddExerciseScreen` y `EditExerciseScreen`.
  - Mis ejercicios: buscador, filtro por grupo, aviso "sin grupo muscular", botón "Nuevo",
    grupo · máquina en cada tarjeta.
  - Programar rutina: selector de día L–D (antes solo hoy).
  - Inicio: cada ejercicio muestra grupo · máquina.
  - Configuración: opciones rápidas de descanso (0:45, 1:00, 1:30, 2:00, 3:00, 5:00).
- **Tests:** 22 en total (+8): semilla y relaciones del catálogo, personalizados sin duplicar,
  borrado solo de personalizados, nombres repetidos, clasificación, días de la semana,
  normalizador y **migración de una base v8 con datos a la versión actual**.
- Instalado con `adb install -r` en el TECNO KJ7: **la migración v9 → v10 conservó los datos**.
  Probado en el teléfono: crear ejercicio desde el catálogo, autocompletado, días, lista.

**Decisiones:**
- Crear/Editar comparten una sola pantalla con 3 secciones numeradas (más rápido que un asistente
  de varias pantallas).
- El campo "peso máximo" ya no se pide al crear: se llena solo con las series.
- Un nombre escrito a mano se guarda también como plantilla personalizada del catálogo.
- Los equipos del grupo muscular elegido aparecen primero (marcados "Sugerido").

**Pendiente / problemas:**
- Quedó un ejercicio de prueba "Prensa de piernas" (programado sábado y lunes) en el teléfono.
- No se pueden *editar* (renombrar) los elementos personalizados del catálogo, solo quitarlos.

---

## 2026-12-26 — Fase 0 completada: fundaciones y correcciones

**Fase:** 0 · **Tipo:** refactor / fix / feat

**Hecho:**
- **Tema:** `AppTheme.light()` / `AppTheme.dark()` construidos desde `app_colors.dart`;
  `context.colors` para leer tokens; `AppSnackBar` (fondo neutro + ícono de estado);
  `app_spacing.dart`. Eliminados todos los `Colors.xxx` sueltos.
- **Apariencia:** Configuración ahora tiene Claro / Oscuro / Sistema (`ThemeController`),
  guardado en la tabla nueva `app_setting`. Se eliminaron los 8 colores libres,
  `ThemeService`, `ThemeConfigScreen`, la entidad/repositorio/casos de uso de `ThemeConfig`
  y el paquete `flutter_colorpicker`. La tabla `theme_config` queda en la BD sin uso.
- **Estructura:** `lib/app/di.dart` (`AppDependencies`, único lugar que crea repos y casos de uso),
  `lib/app/app.dart` (MaterialApp + localización `es`), `main.dart` de 588 → 18 líneas.
  Inicio movido a `presentation/home/`, entrenamiento y descanso a `presentation/workout/`,
  `AuthWrapper` → `AuthGate`.
- **Borrado lógico** en todos los repositorios (`delete()` = `status = 0`). Programar de nuevo un
  ejercicio quitado reactiva la fila (la tabla tiene `UNIQUE`). Casos de uso de ejercicios ya no
  dependen de `ExerciseRepositoryImpl`.
- **Repositorios** reescritos con `DatabaseConstants`; `print` → `debugPrint`.
- **Rendimiento:** contar/listar series del día con SQL por rango (`DateKeys`); resumen agregado
  por ejercicio; programación del día en 2 consultas (antes N+1); índices en `user_exercise`.
- **BD v9:** tabla `app_setting` + índices `idx_user_exercise_user_date` / `_exercise_date`.
- **Cronómetros:** el de serie usa la hora de inicio y el de descanso la hora de fin
  (`Timer.periodic` solo refresca la vista). El descanso vibra al terminar y se cierra solo.
- **Series:** menú en cada serie de hoy → Editar / Eliminar, con recálculo de peso inicial,
  máximo y reps mín/máx desde las series activas (`RecalculateExerciseStatsUseCase`).
- **Registro:** solo nombre (apellido opcional). Email/contraseña se guardan con valores internos.
- **Fechas:** `intl` en español (`DateFormats`).
- **Tests:** 14 tests nuevos (series, recálculo, borrado lógico, programación, usuario, modo de
  tema, formatos, paleta). Se borró el test del contador que fallaba.
- `flutter analyze`: sin problemas. `flutter test`: 14/14. Probado en TECNO KJ7 (registro + inicio).

**Decisiones:**
- `app_setting` e índices se adelantaron a la v9; el catálogo de la Fase 1 será la **v10**.
- Si se borran todas las series de un ejercicio, su peso inicial/máximo y reps vuelven a vacío.
- El temporizador de descanso usa siempre la paleta oscura (pantalla de enfoque).
- Pantallas raíz (`AuthGate`, `HomeScreen`) reciben `AppDependencies`; el resto, casos de uso.

**Pendiente / problemas:**
- `flutter install` **desinstala antes de instalar** (borra los datos del teléfono). Para
  actualizar conservando datos usar `adb install -r build/app/outputs/flutter-apk/app-release.apk`.
  Por eso la migración v8 → v9 no se probó en el teléfono (sí en instalación nueva).
- Los ejercicios existentes no se migran de nombre/grupo (eso es Fase 1).

---

## 2026-12-26 — Plan de evolución, reglas y paleta de colores

**Fase:** — · **Tipo:** docs

**Hecho:**
- Revisión completa del código existente (capas, BD v8, pantallas, casos de uso).
- Creado [PLAN.md](PLAN.md): estado actual, diagnóstico de mejoras (errores, rendimiento,
  mantenimiento, experiencia), nueva navegación por pestañas, ubicación de cada gráfica,
  calendario de asistencia con vista mes/año y compartir como imagen, catálogo de
  máquinas/ejercicios/grupos con opción "escribir otro", migración BD v9 y 5 fases de trabajo.
- Creado [ARQUITECTURA.md](ARQUITECTURA.md): reglas de capas, carpetas, código, BD, tokens
  de diseño y reglas de colores.
- Creado [app_colors.dart](../lib/presentation/theme/app_colors.dart): paleta "niebla y tinta"
  (claro + oscuro, estados, calendario de 5 niveles, 6 colores de gráficas). **Todavía no se usa**;
  se conecta en la Fase 0.

**Decisiones:**
- Asistencia al gym = días con al menos una serie **o** marcados a mano (tabla `gym_attendance`).
  Así el calendario funciona desde ya con el historial existente.
- Racha **semanal** (semanas seguidas cumpliendo la meta de días), no diaria.
- Calendario propio en lugar de `table_calendar` (necesitamos vista año e imagen para compartir).
- Se propone reemplazar los 8 colores libres de Configuración por Claro/Oscuro/Sistema
  para evitar combinaciones ilegibles.

**Pendiente / problemas detectados:**
- El test `widget_test.dart` falla (es el test por defecto de un contador).
- Release firmado con clave debug: instalar desde otra PC da error de firma.
- Advertencias de Flutter: Gradle 8.14, AGP 8.11.1 y Kotlin 2.2.20 dejarán de ser soportados.

---

## 2026-12-26 — Instalación en teléfono

**Fase:** — · **Tipo:** chore

**Hecho:**
- Build release (`flutter build apk --release`, 48.5 MB) instalado en TECNO KJ7 (Android 14).

**Problemas:**
- Al inicio el teléfono no aparecía en `adb devices`: faltaba activar la depuración USB.
- `INSTALL_FAILED_UPDATE_INCOMPATIBLE`: quedaba registrado un paquete
  `com.example.gym_rep_app` de una instalación anterior (2025-11-14) con otra firma y sin
  datos. Se limpió con `adb uninstall` y se instaló de nuevo.

**Pendiente:** keystore propio de release (PLAN Fase 4, E7).

---

## 2025-11-10 — Desarrollo inicial (reconstruido desde git)

**Fase:** — · **Tipo:** feat

Toda la base actual se desarrolló este día:

| Commit | Cambio |
|--------|--------|
| `22b4244` | Proyecto inicial con Clean Architecture: usuario, ejercicios, series (SQLite). |
| `04ded39` | Temporizador de descanso, contador de series del día, estadísticas del día. |
| `28d4e7a` | Programación de ejercicios por día de la semana. |
| `7c5a43d` | Campo "meta de peso" y edición de ejercicios. |
| `69a44a4` | Sistema de configuración de colores del tema. |
| `fd92d51` | Pantalla de configuración global: nombre, tiempo de descanso, colores. |
| `fff51a3` | Borrado lógico con columna `status` en todas las tablas (BD v8). |
| `f92e7d9` | Lista de series de hoy en la pantalla de entrenamiento. |
| `b4422ed` | Validación de peso antes de iniciar y detalles de ejercicio en el inicio. |
| `304ebd6` | Restaurar ejercicios eliminados. |
| `057d7ab` | Se quitó el reloj de la pantalla de inicio. |
