# Política de seguridad

## Revisión de dependencias (2026-12-08)

Revisión provocada por el fallo de la ejecución semanal del workflow `security.yml`.

### Frontend

`npm audit` detectó 4 vulnerabilidades (1 crítica, 1 alta, 1 moderada, 1 baja),
corregidas con `npm audit fix` sin cambios de versión mayor:

| Paquete | Severidad | Motivo |
| --- | --- | --- |
| cross-spawn | Crítica | Inyección de comandos/argumentos en Windows (GHSA-ghv9-86vm-4v8m, GHSA-m6qr-m48x-3xhh, GHSA-w3gc-668g-rf8f). Dependencia de herramientas de desarrollo. |
| react-router / react-router-dom | Alta | XSS, open redirect, ReDoS, prototype pollution y bypass de CSRF (GHSA-2rq8-3rm6-2w8f, GHSA-qhgm-jj2j-75wj, GHSA-mjj8-rxh9-q8f5, GHSA-7m2v-44vx-v55w, GHSA-x8j4-g9rr-8j87, GHSA-8wpx-2pj4-ggvx). Se eliminó además la copia anidada de `react-router` dentro de `react-router-dom`. |
| minimatch | Baja/Moderada | Bypass de la caché del matcher (GHSA-3924-r96c-gp9w). Dependencia de herramientas de desarrollo. |

Verificación: `npm audit` devuelve **0 vulnerabilidades** y `npm run build` compila sin errores.

### Backend

OSV-Scanner detectó una nueva vulnerabilidad en `spring-web` 6.2.19
(CVE-2026-59281 / GHSA-549f-4rpc-3rw9). Se acepta como riesgo; ver
[Riesgo aceptado: Spring Framework 6.2.19](#riesgo-aceptado-spring-framework-6219).

## Revisión de dependencias (2026-11-21)

Se auditaron las dependencias con `npm audit` (frontend) y con la base de datos
[OSV](https://osv.dev) sobre el árbol Maven realmente resuelto (backend), no solo
sobre las versiones declaradas en `pom.xml`.

### Frontend

- `npm audit`: **0 vulnerabilidades conocidas** (174 dependencias, 9 de producción).
- Dependencias de ejecución: React 19.2.7, React DOM 19.2.7, React Router DOM 7.18.2,
  React Icons 5.7.0.

### Backend

Parches aplicados en `backend/pom.xml` sobre Spring Boot 3.5.16:

| Componente | Antes | Después | CVEs corregidas |
| --- | --- | --- | --- |
| Apache Tomcat embebido | 10.1.55 | 10.1.62 | CVE-2026-55956, CVE-2026-65905, CVE-2026-65637, CVE-2026-65182, CVE-2026-68525, CVE-2026-53404, CVE-2026-55276 |
| Jackson (databind/core) | 2.21.4 | 2.21.8 | CVE-2026-59889, CVE-2026-54515, CVE-2026-91777, CVE-2026-83557, CVE-2026-68497, CVE-2026-77310, CVE-2026-19032, CVE-2026-91776, CVE-2026-89425, CVE-2026-89407, GHSA-mhm7-754m-9p8w |
| Log4j API | 2.24.3 | 2.25.5 | CVE-2026-49844 |

Verificación: `mvn dependency:tree` confirma las versiones parcheadas y
`mvn clean test` pasa con 206 tests (1 omitido), incluidos 7 nuevos tests de JWT.

### Runtime de Java

El 2026-11-17 Oracle publicó el *CPU Supplement* de noviembre de 2026, que
corrige 9 vulnerabilidades en Java SE 21.0.13 (referenciadas por Oracle como
21.0.13.0.3):

| CVE | Componente | CVSS |
| --- | --- | --- |
| CVE-2026-114938 | Compiler | 8.1 |
| CVE-2026-114939 | JGSS | 7.4 |
| CVE-2026-114940 | JSSE (TLS) | 7.4 |
| CVE-2026-114941 | Compiler | 7.0 |
| CVE-2026-114942 | Libraries | 7.0 |
| CVE-2026-114943 | Hotspot | 6.5 |
| CVE-2026-114944 | Core Java Libraries | 5.9 |
| CVE-2026-114945 | Libraries | 5.3 |
| CVE-2026-114946 | Compiler | 4.8 |

Afectan a APIs alcanzables desde un servicio web (no solo a clientes), por lo que
se actualizó la imagen de runtime del backend de `eclipse-temurin:21.0.13_9-jre`
a `eclipse-temurin:21.0.13.1_2-jre`, el *respin* de seguridad de Adoptium
publicado el mismo día.

Verificación: `docker run --rm eclipse-temurin:21.0.13.1_2-jre java -version`
devuelve `openjdk version "21.0.13.1" 2026-11-17 LTS`.

Pendiente en el entorno local: el JDK de desarrollo es 21.0.12 y la imagen de
build `maven:3.9.16-eclipse-temurin-21` trae JDK 21.0.12.1. Ninguno se expone a
entrada no confiable, pero conviene actualizarlos para mantener la paridad.

### Actualización de JJWT (sin CVE)

JJWT se actualizó de 0.11.5 a 0.13.0 en `jjwt-api`, `jjwt-impl` y `jjwt-jackson`.
No corrige una CVE, pero adopta la API 0.12+ y sus endurecimientos (rechazo de
JSON con miembros duplicados, límite de iteraciones PBES2, correcciones JPMS).
`JwtUtils` se migró a `Jwts.parser().verifyWith(...).build().parseSignedClaims(...)`
y `Jwts.SIG.HS256`, manteniendo la compatibilidad con los tokens ya emitidos.

### Riesgo aceptado: Spring Framework 6.2.19

| CVE | Módulo | Descripción | Aceptado hasta |
| --- | --- | --- | --- |
| CVE-2026-47890 (GHSA-j9f9-w8pj-32f8) | spring-webmvc | Corrupción de stream en Server-Sent Events con fragments. | 2027-06-30 |
| CVE-2026-47884 (GHSA-pc63-qcmh-9cmg) | spring-webmvc | SSRF/RCE en `XsltView` con mapeo `/**` y vista sin nombre explícito. | 2027-06-30 |
| CVE-2026-59281 (GHSA-549f-4rpc-3rw9) | spring-web | XSS al renderizar errores de validación con `EscapedErrors` (`getFieldErrors()` / `getFieldError()`). | 2027-03-31 |

La rama 6.2.x solo recibe parches con soporte Enterprise de Spring; la corrección
open source está en Spring Framework 7.0.9+ (Spring Boot 4.x).

**Justificación:** el backend es una API REST que devuelve JSON y se consume desde
React con `fetch`. No usa `SseEmitter`/SSE, `XsltView`, mapeos `/**` que rendericen
vistas por nombre, ni plantillas del lado servidor (Thymeleaf/JSP) que muestren
errores de validación como HTML. Las condiciones de explotación no se cumplen, por lo
que el riesgo residual se considera bajo.

**Excepciones en CI:** las tres CVEs están declaradas en `backend/osv-scanner.toml`
con fecha de caducidad (`ignoreUntil`). Al vencer, OSV-Scanner volverá a hacer fallar
el workflow y obligará a revisarlas. Las alertas equivalentes de Dependabot se han
descartado como *"Vulnerable code is not actually used"*.

**Seguimiento:** revisar en cada actualización de Spring Boot 3.5.x y planificar la
migración a Spring Boot 4.x antes del 2027-03-31.

### Deuda técnica pendiente (sin CVE conocida)

- spring-dotenv 4.0.0 → 5.1.0.
- image-kit-java 3.0.0 → 3.9.0.
- Caffeine 3.1.8 → 3.3.1.

## Cómo reproducir la auditoría

```bash
# Frontend
cd frontend
npm audit

# Backend: versiones resueltas
cd backend
mvn dependency:tree

# Backend: CVEs conocidas (OSV-Scanner)
osv-scanner --recursive .
```

El workflow `.github/workflows/security.yml` ejecuta estas comprobaciones en cada
push/PR y semanalmente.

## Reportar una vulnerabilidad

No abras un issue público con detalles explotables. Contacta de forma privada con
el mantenedor del repositorio e incluye versión afectada, impacto y pasos de
reproducción.