# Prompts de la Sesión - Sistema de Reclutamiento

Este documento contiene todos los prompts utilizados durante la implementación del sistema de reclutamiento basado en DDD (Domain-Driven Design).

## Prompt Inicial - Conversión de ERD a SQL

```
Actua como un Architecto de Sistemas y DBA experto en el diseño de sistemas escalables usando DDD

Usando el siguiente ERD en formato Mermaid:

[ERD completo proporcionado]

Tu misión es actualizar la base de datos con las nuevas entidades que nos permitan operar el flujo completo de aplicación para diversas posiciones.

- Procede a convertir el ERD en formato mermaid que te proporcionamos, a un script SQL

El script SQL debe estar ubicado dentro de la carpeta backend
```

## Prompt de Actualización - Nomenclatura y Normalización

```
Actualiza el fichero con lo siguiente:
- Los nombres de las tablas deben seguir la misma nomenclatura y estilos que los ya existentes en el proyecto
- Normaliza las nuevas tablas
```

## Prompt de Migración a Prisma

```
- Actualiza el modelo @backend/prisma/schema.prisma acorde al script generado.
- Genera la migracion correspondiente para ejecutar en la BD
```

## Contexto Técnico Utilizado

### Arquitectura
- **Patrón**: Domain-Driven Design (DDD)
- **Base de Datos**: PostgreSQL
- **ORM**: Prisma
- **Nomenclatura**: 
  - Tablas: PascalCase (Company, Employee, Position, etc.)
  - Columnas: camelCase (companyId, interviewFlowId, firstName, etc.)

### Entidades Implementadas

#### Tablas de Catálogo (Normalización 3NF)
- `EmploymentType` - Tipos de empleo
- `Role` - Roles de empleados
- `PositionStatus` - Estados de posiciones
- `ApplicationStatus` - Estados de aplicaciones
- `InterviewResult` - Resultados de entrevistas

#### Dominios Principales
- `Company` - Compañías
- `InterviewType` - Tipos de entrevista
- `InterviewFlow` - Flujos de entrevistas
- `InterviewStep` - Pasos del flujo
- `Employee` - Empleados
- `Position` - Posiciones de trabajo
- `Candidate` - Candidatos (existente, actualizado)
- `Application` - Aplicaciones
- `Interview` - Entrevistas

#### Modelos Existentes (Mantenidos)
- `Education` - Educación de candidatos
- `WorkExperience` - Experiencia laboral
- `Resume` - Currículums
- `User` - Usuarios del sistema

## Comandos Utilizados

### Configuración Inicial
```bash
# Crear archivo .env
DATABASE_URL="postgresql://postgres:password@localhost:5432/mydatabase?schema=public"

# Validar schema
npx prisma validate

# Formatear schema
npx prisma format
```

### Sincronización de Base de Datos
```bash
# Sincronizar schema con base de datos (desarrollo)
npx prisma db push

# Introspectar base de datos existente
npx prisma db pull

# Generar cliente de Prisma
npx prisma generate
```

### Migraciones
```bash
# Crear nueva migración
npx prisma migrate dev --name nombre_migracion

# Aplicar migraciones en producción
npx prisma migrate deploy

# Ver estado de migraciones
npx prisma migrate status
```

## Problemas Resueltos

### 1. Variable de Entorno Faltante
**Error**: `Environment variable not found: DATABASE_URL`

**Solución**: Crear archivo `.env` en `backend/` con la cadena de conexión a PostgreSQL.

### 2. Migración Incompatible
**Error**: `Migration failed to apply cleanly to the shadow database`

**Causa**: La base de datos tenía una estructura diferente a la esperada.

**Solución**: 
- Usar `prisma db pull` para sincronizar el schema con la base de datos existente
- Actualizar el schema de Prisma con los modelos correctos
- Usar `prisma db push` para aplicar cambios sin crear migración

### 3. Estructura de Tabla Candidate Diferente
**Problema**: La tabla `Candidate` en la base de datos tenía campos diferentes (`cvPath` en lugar de relación con `Resume`).

**Solución**: Mantener compatibilidad con ambos enfoques, permitiendo `cvPath` como opcional y también la relación con `Resume`.

## Mejores Prácticas Aplicadas

1. **Normalización (3NF)**: Tablas de catálogo para valores repetitivos
2. **Nomenclatura Consistente**: PascalCase para tablas, camelCase para columnas
3. **Auditoría**: Campos `createdAt` y `updatedAt` en todas las tablas
4. **Índices Estratégicos**: Índices en foreign keys y campos de búsqueda frecuente
5. **Constraints**: Validaciones a nivel de base de datos (CHECK, UNIQUE, FOREIGN KEY)
6. **Relaciones**: Foreign keys con acciones apropiadas (CASCADE, RESTRICT, SET NULL)

## Archivos Generados

1. `backend/database_schema.sql` - Script SQL completo con todas las tablas
2. `backend/prisma/schema.prisma` - Schema de Prisma actualizado
3. `backend/prisma/migrations/` - Migraciones de Prisma
4. `backend/.env` - Variables de entorno (no versionado)
5. `backend/.env.example` - Ejemplo de configuración

## Notas Importantes

- ⚠️ El archivo `.env` contiene información sensible y NO debe ser commiteado
- ✅ Usar `prisma db push` en desarrollo para cambios rápidos
- ✅ Usar `prisma migrate dev` para crear migraciones versionadas
- ✅ En producción, usar `prisma migrate deploy` para aplicar migraciones
- 📝 Mantener el schema de Prisma como fuente de verdad del modelo de datos

## Próximos Pasos Sugeridos

1. Poblar tablas de catálogo con datos iniciales (seed data)
2. Crear servicios de aplicación para cada dominio
3. Implementar controladores y rutas para las nuevas entidades
4. Crear tests unitarios e integración
5. Documentar la API con OpenAPI/Swagger

