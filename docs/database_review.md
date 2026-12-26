# Revisión de Base de Datos - DDD Compliance

## Resumen
Esta revisión verifica que todas las tablas de la base de datos tengan los campos estándar (`id`, `created_at`, `updated_at`) y que las entidades del dominio estén correctamente estructuradas siguiendo DDD (Domain-Driven Design).

## Estado: ✅ COMPLETO

Todas las tablas y entidades cumplen con los requisitos.

---

## Tablas de Base de Datos

### 1. `usuario`
- ✅ `id` (TEXT PRIMARY KEY NOT NULL)
- ✅ `created_at` (TEXT NOT NULL)
- ✅ `updated_at` (TEXT NOT NULL)
- Campos adicionales: `first_name`, `last_name`, `email`, `password`, `phone`, `address`, `status`

### 2. `exercise`
- ✅ `id` (TEXT PRIMARY KEY NOT NULL)
- ✅ `created_at` (TEXT NOT NULL)
- ✅ `updated_at` (TEXT NOT NULL)
- Campos adicionales: `name`, `min_repetitions`, `max_repetitions`, `initial_weight`, `max_weight`, `goal`

### 3. `user_exercise`
- ✅ `id` (TEXT PRIMARY KEY NOT NULL)
- ✅ `created_at` (TEXT NOT NULL)
- ✅ `updated_at` (TEXT NOT NULL)
- Campos adicionales: `user_id`, `exercise_id`, `date`, `time`, `weight`, `repetitions`
- Foreign Keys: `user_id` → `usuario(id)`, `exercise_id` → `exercise(id)`

### 4. `rest_time`
- ✅ `id` (TEXT PRIMARY KEY NOT NULL)
- ✅ `created_at` (TEXT NOT NULL)
- ✅ `updated_at` (TEXT NOT NULL)
- Campos adicionales: `name` (UNIQUE), `hours`, `minutes`, `seconds`

### 5. `exercise_schedule`
- ✅ `id` (TEXT PRIMARY KEY NOT NULL)
- ✅ `created_at` (TEXT NOT NULL)
- ✅ `updated_at` (TEXT NOT NULL)
- Campos adicionales: `user_id`, `exercise_id`, `day_of_week`
- Foreign Keys: `user_id` → `usuario(id)`, `exercise_id` → `exercise(id)`
- Constraint: UNIQUE(`user_id`, `exercise_id`, `day_of_week`)

---

## Entidades del Dominio

### 1. `User` (`lib/domain/entities/user.dart`)
- ✅ `id` (String)
- ✅ `createdAt` (DateTime)
- ✅ `updatedAt` (DateTime)
- Método: `copyWith()`

### 2. `Exercise` (`lib/domain/entities/exercise.dart`)
- ✅ `id` (String)
- ✅ `createdAt` (DateTime)
- ✅ `updatedAt` (DateTime)
- Método: `copyWith()`

### 3. `UserExercise` (`lib/domain/entities/user_exercise.dart`)
- ✅ `id` (String)
- ✅ `createdAt` (DateTime)
- ✅ `updatedAt` (DateTime)
- Método: `copyWith()`

### 4. `RestTime` (`lib/domain/entities/rest_time.dart`)
- ✅ `id` (String)
- ✅ `createdAt` (DateTime)
- ✅ `updatedAt` (DateTime)
- Método: `copyWith()`
- Propiedad calculada: `totalSeconds`

### 5. `ExerciseSchedule` (`lib/domain/entities/exercise_schedule.dart`)
- ✅ `id` (String)
- ✅ `createdAt` (DateTime)
- ✅ `updatedAt` (DateTime)
- Método: `copyWith()`

---

## Arquitectura DDD

### Separación de Capas

#### Domain Layer (Dominio)
- **Entidades**: Contienen la lógica de negocio y son independientes de la base de datos
- **Repositorios (Interfaces)**: Definen contratos abstractos para acceso a datos
- Ubicación: `lib/domain/`

#### Infrastructure Layer (Infraestructura)
- **Repositorios (Implementaciones)**: Implementan las interfaces del dominio usando SQLite
- **Database Helper**: Maneja la creación y migración de la base de datos
- Ubicación: `lib/infrastructure/`

### Mapeo Entidad ↔ Tabla

| Entidad (Domain) | Tabla (Database) | Mapeo |
|-----------------|------------------|-------|
| `User` | `usuario` | `UserRepositoryImpl._mapToUser()` |
| `Exercise` | `exercise` | `ExerciseRepositoryImpl._mapToExercise()` |
| `UserExercise` | `user_exercise` | `UserExerciseRepositoryImpl._mapToUserExercise()` |
| `RestTime` | `rest_time` | `RestTimeRepositoryImpl._mapToRestTime()` |
| `ExerciseSchedule` | `exercise_schedule` | `ExerciseScheduleRepositoryImpl._mapToExerciseSchedule()` |

### Convenciones de Nombres

- **Entidades**: PascalCase (`User`, `Exercise`)
- **Tablas**: snake_case (`usuario`, `exercise`)
- **Columnas**: snake_case (`created_at`, `updated_at`)
- **Campos de Entidad**: camelCase (`createdAt`, `updatedAt`)

---

## Facilidad de Cambio de Base de Datos

### ✅ Ventajas Actuales

1. **Separación de Capas**: Las entidades del dominio no dependen de SQLite
2. **Interfaces de Repositorio**: Los casos de uso dependen de interfaces, no de implementaciones
3. **Mapeo Centralizado**: Cada repositorio tiene métodos de mapeo dedicados
4. **Constantes de Base de Datos**: `DatabaseConstants` centraliza nombres de tablas/columnas

### 🔄 Para Cambiar de Base de Datos

1. **Crear nuevas implementaciones de repositorio** en `lib/infrastructure/repositories/`
2. **Actualizar `DatabaseHelper`** o crear nuevo helper para la nueva BD
3. **Actualizar `DatabaseConstants`** si los nombres cambian
4. **Las entidades y casos de uso NO necesitan cambios** ✅

---

## Conclusión

✅ **Todas las tablas tienen `id`, `created_at`, `updated_at`**
✅ **Todas las entidades tienen `id`, `createdAt`, `updatedAt`**
✅ **La arquitectura sigue DDD correctamente**
✅ **El código está preparado para cambios de base de datos**

**Fecha de revisión**: 2024
**Versión de base de datos**: 10 (actualizado 2026-12-26)

---

## Cambios posteriores (v7 – v10)

| Versión | Cambio |
|---------|--------|
| 7 | Tabla `theme_config` (8 colores del tema). **En desuso desde v9**: la app usa la paleta fija y el modo claro/oscuro. |
| 8 | Columna `status` en todas las tablas. Desde la Fase 0, **todo borrado es lógico** (`status = 0`; en `usuario` es `'false'`). |
| 9 | Tabla `app_setting` (clave/valor: `theme_mode`). Índices `idx_user_exercise_user_date` y `idx_user_exercise_exercise_date`. |
| 10 | Catálogo: `muscle_group`, `equipment`, `exercise_template` (con semilla de IDs fijos, `is_custom` para lo escrito por el usuario). `gym_attendance` (marcas manuales, se usa en la Fase 2). Columnas `exercise.muscle_group_id`, `exercise.equipment_id`, `exercise.template_id`, `user_exercise.note`. Índice `idx_gym_attendance_user_date`. |

Las reglas vigentes de base de datos están en [ARQUITECTURA.md §4](ARQUITECTURA.md#4-reglas-de-base-de-datos).
