# Karate-ServeRest-Automation

> 🔗 **Repositorio:** https://github.com/jeisontaboada/Karate-ServeRest-Automation



Suite de pruebas automatizadas para la API REST de Usuarios de ServeRest utilizando Karate DSL, implementando patrones de testing moderno y BDD.


## Descripción

Este proyecto implementa una suite de pruebas automatizadas end-to-end para validar las operaciones CRUD completas de la API de Usuarios de [ServeRest](https://serverest.dev/):

- Listado y búsqueda de usuarios
- Registro de nuevos usuarios
- Actualización de información de usuarios existentes
- Eliminación de usuarios del sistema

## Tecnologías Utilizadas

- **Java 17 LTS** - Lenguaje de programación
- **Maven 3.9.6** - Gestión de dependencias y build
- **Karate DSL 1.4.1** - Framework de testing de APIs con BDD

## Requisitos Previos

Asegúrate de tener instalado:

- Java JDK 11 o superior
- Maven 3.6 o superior
- Git

## Instalación

1. Clonar el repositorio:

```bash
git clone https://github.com/jeisontaboada/Karate-ServeRest-Automation
cd karate-serverest-automation
```

2. Instalar las dependencias:

```bash
mvn clean install
```

## Configuración

### Ambientes

El proyecto está configurado para trabajar con múltiples ambientes mediante el archivo `karate-config.js`. Los ambientes disponibles son:

- **int** (por defecto) - Ambiente de integración continua
- **cert** - Ambiente de certificación / pre-producción
- **prod** - Ambiente de producción

Todos apuntan a `https://serverest.dev` en este proyecto, pero pueden configurarse fácilmente para diferentes URLs.

### Configuración de Timeouts

Los timeouts están configurados en `karate-config.js`:

```javascript
karate.configure('connectTimeout', 10000); // 10 segundos
karate.configure('readTimeout',    10000); // 10 segundos
```


### Ejecutar por tag (ejecución selectiva)

El filtrado se realiza vía parámetro `karate.options` al comando Maven. No requiere múltiples runners.

```bash
# Solo pruebas críticas (smoke test)
mvn test -Dkarate.options="--tags @smoke"

# Solo casos happy path
mvn test -Dkarate.options="--tags @happyPath"

# Solo casos unhappy path (errores y validaciones)
mvn test -Dkarate.options="--tags @unhappyPath"

# Solo casos de comportamiento edge/borde
mvn test -Dkarate.options="--tags @edge"
```

### Ejecutar con ambientes específicos

```bash
# Ambiente de integración (por defecto)
mvn test -Dkarate.env=int

# Ambiente de certificación
mvn test -Dkarate.env=cert

# Ambiente de producción
mvn test -Dkarate.env=prod
```

### Combinación de parámetros

```bash
# Ejecución smoke en ambiente de certificación
mvn test -Dkarate.options="--tags @smoke" -Dkarate.env=cert
```

### Notas de ejecución

- Los 5 features se ejecutan **en paralelo** gracias a `Runner.path().parallel(5)` — Karate gestiona el pool de hilos internamente
- El paralelismo es seguro porque cada escenario genera datos únicos (timestamp + random) y no comparte estado
- Karate genera automáticamente reportes HTML después de cada ejecución
- Los logs detallados se muestran en consola durante la ejecución

## Reportes

Después de ejecutar los tests, se generan automáticamente:

### Reportes de Karate

- **HTML Principal:** `target/karate-reports/karate-summary.html` - Reporte visual interactivo con todos los resultados
- **JSON:** `target/karate-reports/karate-summary-json.txt` - Para integración con otras herramientas
- **Timeline:** `target/karate-reports/karate-timeline.html` - Visualización temporal de la ejecución
- **Tags:** `target/karate-reports/karate-tags.html` - Reporte organizado por tags

### Reportes por Feature

Cada feature file genera su propio reporte HTML detallado:

- `features.usuarios.get-usuarios.html`
- `features.usuarios.post-usuarios.html`
- `features.usuarios.get-usuarios-{id}.html`
- `features.usuarios.put-usuarios-{id}.html`
- `features.usuarios.delete-usuarios-{id}.html`

### Abrir Reportes

```bash
# Windows
start target/karate-reports/karate-summary.html

```

Cada reporte incluye:
- Estado de cada escenario (✅ Pass / ❌ Fail)
- Tiempos de ejecución
- Request/Response completo de cada llamada HTTP
- Headers, status codes y body
- Logs detallados de cada paso

## Estrategia de Automatización

### Enfoque BDD (Behavior Driven Development)

Se utiliza Karate DSL que combina Gherkin con capacidades nativas de API testing, permitiendo:

- Escenarios escritos en lenguaje natural (Given-When-Then)
- Validaciones declarativas y expresivas
- Documentación viva de los requisitos
- Fácil mantenimiento y comprensión de los tests

### Cobertura de Pruebas

El proyecto cubre los siguientes flujos:

1. **Listar Usuarios - GET /usuarios (4 escenarios)**
   - Listar todos los usuarios `@smoke`
   - Verificar estructura completa de respuesta
   - Listar con parámetro de búsqueda por ID
   - Listar usuarios administradores (con precondición y guardia de array vacío)

2. **Crear Usuario - POST /usuarios (8 escenarios)**
   - Crear usuario válido como administrador `@smoke`
   - Crear usuario como no administrador
   - Crear múltiples usuarios con emails únicos
   - Error: Email duplicado
   - Error: Campo `nome` faltante
   - Error: Campo `email` faltante
   - Error: Campo `password` faltante
   - Error: Formato de email inválido

3. **Buscar Usuario - GET /usuarios/{_id} (4 escenarios)**
   - Buscar usuario existente por ID válido `@smoke`
   - Verificar que los datos retornados coinciden con los enviados
   - Error: ID de formato inválido
   - Error: ID válido pero inexistente

4. **Actualizar Usuario - PUT /usuarios/{_id} (7 escenarios)**
   - Actualizar usuario con datos válidos `@smoke`
   - Actualizar y verificar persistencia del cambio vía GET
   - Actualizar campo administrador
   - Comportamiento upsert con ID inexistente `@edge`
   - Comportamiento upsert con ID de formato corto `@edge`
   - Error: Email ya registrado en otro usuario
   - Error: Campo `nome` faltante

5. **Eliminar Usuario - DELETE /usuarios/{_id} (6 escenarios)**
   - Eliminar usuario existente `@smoke`
   - Eliminar y verificar que el usuario ya no existe vía GET
   - Eliminar múltiples usuarios consecutivamente
   - Eliminar con ID inexistente o formato inválido devuelve 200 sin error `@edge` *(Scenario Outline × 2)*
   - Error: Eliminar sin especificar ID retorna 405

**Total: 29 escenarios**

### Clasificación por tipo

| Tag | Cantidad | Descripción |
|---|---|---|
| `@happyPath` | 18 | Flujos exitosos esperados |
| `@unhappyPath` | 10 | Errores y validaciones de negocio |
| `@edge` | 4 | Comportamientos borde con resultado contraintuitivo |
| `@smoke` | 5 | Subconjunto crítico de regresión rápida |

## Patrones de Diseño

### Arquitectura Feature-Based

El proyecto implementa una arquitectura basada en features para:

- **Separación de responsabilidades:** Cada endpoint tiene su propio feature file
- **Reutilización de código:** Helpers JavaScript compartidos
- **Mantenibilidad:** Cambios en la API se reflejan en un solo lugar
- **Legibilidad:** Los escenarios son claros y autodocumentados

**Estructura de Features:**

```
features/usuarios/
├── get-usuarios.feature           # GET /usuarios
├── post-usuarios.feature          # POST /usuarios
├── get-usuarios-{id}.feature      # GET /usuarios/{_id}
├── put-usuarios-{id}.feature      # PUT /usuarios/{_id}
└── delete-usuarios-{id}.feature   # DELETE /usuarios/{_id}
```

### Test Data Builder Pattern

Generación dinámica de datos únicos mediante el helper `data-helper.js`:

```javascript
function fn() {
  var timestamp = java.lang.System.currentTimeMillis();
  var random = Math.floor(Math.random() * 10000);

  return {
    nome: 'User ' + timestamp,
    email: 'user' + timestamp + random + '@test.com',
    password: 'Test@1234',     // password fijo, sin acoplar a lógica interna
    administrador: 'true'
  };
}
```

**Beneficios:**
- Evita colisiones de datos en API pública
- Cada ejecución usa datos únicos
- No requiere limpieza manual de datos
- Permite ejecuciones paralelas sin conflictos

### Otros Patrones Implementados

- **Background Pattern:** Setup común (URL base, ruta del endpoint, helper, schemas) compartido entre todos los escenarios del mismo feature.
- **DRY (Don’t Repeat Yourself):** Configuración centralizada en `karate-config.js`; datos de prueba en `data-helper.js`; schemas de respuesta definidos una vez en el Background y reutilizados en todos los `match`.
- **Test Isolation:** Cada escenario es completamente independiente — crea sus propios datos y no depende de estado de otros escenarios, lo que hace que la ejecución paralela sea segura.
- **Data Hygiene:** Los escenarios que crean usuarios en la API pública ejecutan `eliminar-postcondicion.feature` al finalizar, garantizando que no queden datos residuales entre ejecuciones.
- **Fail-Fast:** Los tests fallan inmediatamente al detectar cualquier discrepancia en status code o body.
- **BDD Narratives:** Cada `Feature` incluye la narrativa `Como/Quiero/Para que` que mapea directamente a la Historia de Usuario, haciendo los features autodescriptivos.
- **Tagging Semántico:** Tres categorías (`@happyPath`, `@unhappyPath`, `@edge`) con `@smoke` ortogonal para selección de regresión rápida.

## Escenarios de Prueba

### Tags Utilizados

Los escenarios están organizados con tres categorías semánticas más el tag de smoke:

| Tag | Propósito |
|---|---|
| `@smoke` | Tests críticos de regresión rápida — 1 por endpoint |
| `@happyPath` | Flujos donde el resultado esperado es éxito |
| `@unhappyPath` | Flujos donde el resultado esperado es un error de negocio o validación |
| `@edge` | Comportamientos borde cuyo resultado puede ser contraintuitivo (upsert, IDs atípicos) |

Un escenario puede tener múltiples tags: `@happyPath @smoke`, `@happyPath @edge`, etc.

### Convenciones de Nombres

Todos los escenarios siguen una convención clara:

```gherkin
@happyPath @smoke
Scenario: Listar todos los usuarios
  # Valida el caso más básico y crítico

@unhappyPath
Scenario: Crear usuario con email duplicado
  # Valida el manejo de errores de negocio

@happyPath @edge
Scenario: Actualizar con ID inexistente crea nuevo usuario (comportamiento upsert)
  # Documenta comportamiento borde del servidor
```

## Criterios de Aceptación Validados

El proyecto valida todos los criterios de aceptación del reto:

1. ✅ Se puede obtener una lista de todos los usuarios — `GET /usuarios` (4 escenarios)
2. ✅ Se puede registrar un nuevo usuario con datos válidos — `POST /usuarios` (8 escenarios)
3. ✅ Se puede buscar un usuario específico por su ID — `GET /usuarios/{_id}` (4 escenarios)
4. ✅ Se puede actualizar la información de un usuario — `PUT /usuarios/{_id}` (7 escenarios)
5. ✅ Se puede eliminar un usuario del sistema — `DELETE /usuarios/{_id}` (6 escenarios)

**Total: 29 escenarios automatizados**

**Validaciones implementadas:**
- Schema JSON con matchers nativos de Karate (`#string`, `#number`, `#array`)
- Códigos de estado HTTP (`200`, `201`, `400`, `405`)
- Mensajes de error exactos del servidor para cada caso de fallo
- Integridad de datos: creación → consulta → modificación → verificación → eliminación
- Validación de campos obligatorios (`nome`, `email`, `password`)
- Validación de formato de email
- Comportamiento de upsert en `PUT` con IDs inexistentes o de formato corto

## Buenas Prácticas Implementadas

- **BDD con narrativas** `Como/Quiero/Para que` en cada Feature — los escenarios son documentación viva que mapea a la Historia de Usuario
- **Ejecución paralela:** 5 features corren en paralelo vía `Runner.path().parallel(5)` — un único método JUnit5 con reporte HTML consolidado
- **Test Isolation:** Cada escenario genera datos únicos; no existe estado compartido entre escenarios ni entre features
- **Data Builders:** Generación dinámica con timestamp + random garantiza unicidad en API pública compartida, incluso en ejecución paralela
- **Background Sections:** Setup no duplicado + schemas de respuesta definidos una vez y reutilizados con `match response == schema`
- **Tagging Semántico de 3 niveles:** `@happyPath` / `@unhappyPath` / `@edge` con `@smoke` ortogonal — ejecución selectiva real vía CLI
- **Configuración Centralizada:** URL por ambiente en mapa de objetos, timeout, `Accept` header global y validación defensiva de ambiente inválido en `karate-config.js`
- **Reportes Automáticos:** HTML interactivo generado por Karate tras cada ejecución, sin configuración adicional
- **Validaciones Declarativas:** Matchers nativos de Karate (`#string`, `#number`, `#array`) + schemas nombrados para validación de estructura y valor exacto desacoplados
- **Scenario Outline (data-driven):** Las 4 validaciones de campo obligatorio/formato consolidas en una tabla de Examples — agregar un nuevo campo es solo agregar una fila

## Autor

