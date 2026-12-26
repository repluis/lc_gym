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
