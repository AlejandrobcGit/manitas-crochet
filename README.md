# 🧶 Manitas Crochet

![Java](https://img.shields.io/badge/Java-21-orange?logo=openjdk)
![Spring Boot](https://img.shields.io/badge/Spring_Boot-4.2.1-6DB33F?logo=springboot&logoColor=white)
![React](https://img.shields.io/badge/React-19.2.7-61DAFB?logo=react&logoColor=black)
![MongoDB](https://img.shields.io/badge/MongoDB-NoSQL-47A248?logo=mongodb&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-24.0-2496ED?logo=docker&logoColor=white)
![Estado](https://img.shields.io/badge/Estado-Versi%C3%B3n%204-brightgreen)
![Licencia](https://img.shields.io/badge/Licencia-MIT-blue)

Manitas Crochet es una aplicación full stack para publicar y gestionar un catálogo digital de figuras de crochet y amigurumis. La versión 4 incorpora un catálogo paginado con filtros combinables y ordenación sincronizados con la URL, mejoras de rendimiento en MongoDB y mantiene el dashboard de estadísticas, el almacenamiento de imágenes en ImageKit, la contenedorización con Docker y la monitorización con Actuator/Prometheus.

🌐 **Aplicación desplegada:** [arribacrochet.es](https://arribacrochet.es)

## ✨ Funcionalidades

### Catálogo público

- Catálogo público de figuras con tarjetas y detalle.
- Búsqueda por nombre, filtrado por categoría y filtro de favoritos.
- Filtros combinables con ordenación por recientes, antiguos, más valorados y más populares.
- Paginación del catálogo con navegación directa por número de página.
- Estado de filtros, ordenación y página sincronizado con la URL y restaurado al volver desde el detalle mediante `sessionStorage`.
- Página de detalle con descripción, dificultad, autor, colores, dimensiones, galería de imágenes y valoraciones.
- Comentarios públicos asociados a cada figura.
- Páginas informativas y legales, con diseño adaptable a escritorio y móvil.

### Usuarios y seguridad

- Registro e inicio de sesión.
- Autenticación mediante JWT y refresh token almacenado en cookie HTTP-only.
- Roles `USER` y `ADMIN`, con protección del panel de administración.
- Verificación de correo electrónico.
- Recuperación y restablecimiento de contraseña mediante correo.
- Cierre de sesión y renovación automática de la sesión.

### Administración

- CRUD de figuras, categorías y colores.
- Gestión de dificultad, autor, materiales y dimensiones.
- Carga de una imagen principal y varias imágenes secundarias.
- Gestión de favoritos y valoraciones desde el catálogo.

### Dashboard de estadísticas (v3)

- 5 tarjetas KPI: total figuras, visualizaciones, favoritos, comentarios y valoración media.
- 4 rankings Top-10: por visualizaciones, favoritos, comentarios y valoración.
- Sección de tendencias: Top-10 figuras con más visualizaciones en los últimos 30 días.
- 4 gráficas de evolución mensual: visualizaciones, favoritos, comentarios y valoraciones.
- Datos optimizados con caché de 30 s (Caffeine) y agregaciones en paralelo.

### Infraestructura (v3)

- Almacenamiento de imágenes en la nube mediante ImageKit con compresión WebP.
- Contenedorización completa con Docker y Docker Compose.
- Monitorización con Spring Actuator y métricas Prometheus.

### Mejoras del catálogo (v4)

- Paginación real en backend y frontend, con tamaño configurable y límite de 50 elementos por página.
- Filtros combinables por nombre, categoría y favoritos.
- Ordenación nativa por fecha de creación, valoración media y visualizaciones.
- Métricas denormalizadas en las figuras para acelerar las consultas de popularidad y valoración.
- Índices compuestos de MongoDB para las consultas principales del catálogo.
- Consulta de total y contenido mediante una única operación agregada (`$facet`).
- Panel de administración con búsqueda, filtros y paginación.

## 🏗️ Arquitectura

El proyecto sigue una arquitectura cliente-servidor simple y clara:

```text
React / Vite
   │
   └─> Spring Boot API REST
          │
          ├─> MongoDB
          └─> ImageKit (imágenes)
```

## 🛠️ Tecnologías principales

- Backend: Java 21, Spring Boot 4.2.1, Spring Web MVC, Spring Security, Spring Data MongoDB, Validation, JWT 0.13.0, Spring Mail, Spring Dotenv 5.1.0, ImageKit SDK 3.0.0, Caffeine (versión gestionada por Spring Boot), Actuator/Prometheus y Maven.
- Frontend: React `^19.2.7`, React DOM `^19.2.7`, Vite `~8.3.7`, React Router DOM `^7.18.1`, React Icons `^5.7.0`, Fetch API y CSS personalizado.
- Base de datos: MongoDB.
- Almacenamiento de imágenes: ImageKit (nube).
- Infraestructura: Docker, Docker Compose, Nginx.

## 📁 Estructura del repositorio

```text
manitas-crochet/
├── backend/           # API REST y lógica de negocio
├── frontend/          # Aplicación React/Vite
├── docs/              # Documentación de arquitectura y requisitos
├── docker-compose.yml # Orquestación de contenedores
└── README.md          # Documentación general del proyecto
```

Consulta las guías específicas de [frontend](frontend/README.md) y [backend](backend/README.md) para más detalles de cada módulo.

## ▶️ Inicio rápido

### Opción 1: Docker Compose (recomendado)

Requisitos:
- Docker y Docker Compose instalados.
- Un archivo `backend/.env` con la configuración del backend y un `.env` en la raíz con `VITE_API_URL`.

Para desarrollo local, el valor habitual de `VITE_API_URL` es `http://localhost:8080`. En producción debe apuntar a la URL pública de la API.

```bash
docker compose up --build
```

La aplicación quedará disponible en:

```text
Frontend: http://localhost:3000
Backend:  http://localhost:8080
```

### Opción 2: Ejecución manual

#### 1. Configurar el backend

Requisitos:
- Java 21
- Maven
- MongoDB accesible mediante la variable de entorno `MONGODB_URI`.
- Cuenta SMTP, necesaria para verificación de correo y recuperación de contraseña.
- Cuenta ImageKit para almacenamiento de imágenes.

Variables de entorno necesarias:

```bash
MONGODB_URI=mongodb://localhost:27017/manitas-crochet
PORT=8080
SERVER_ADDRESS=0.0.0.0
APP_PROTOCOLO=http
APP_FRONTEND_URL=http://localhost:5173
JWT_SECRET=una-clave-secreta-larga
EMAIL_ADDRESS=tu-cuenta@gmail.com
EMAIL_PASSWORD=tu-contraseña-de-aplicación
IMAGEKIT_PUBLIC_KEY=tu-public-key
IMAGEKIT_PRIVATE_KEY=tu-private-key
IMAGEKIT_URL_ENDPOINT=tu-url-endpoint
```

`JWT_SECRET` es el nombre de la variable de entorno; no incluyas credenciales reales en el repositorio. Para ejecutar con Docker Compose, configura estas variables en `backend/.env` y define `VITE_API_URL` en el `.env` de la raíz.

Ejecutar:

```bash
cd backend
./mvnw spring-boot:run
```

En Windows PowerShell:

```powershell
cd backend
mvnw.cmd spring-boot:run
```

La API estará disponible en:

```text
http://localhost:8080
```

#### 2. Frontend

```bash
cd frontend
npm install
npm run dev
```

La aplicación quedará disponible en:

```text
http://localhost:5173
```

## 🔗 Rutas principales

- Frontend público: `/`, `/figuras/:id` y `/sobre-nosotros`.
- Autenticación: `/login`, `/signup`, `/verificar-email` y `/recuperar-contrasena`.
- Información legal: `/politica-cookies`, `/politica-privacidad` y `/aviso-legal`.
- Panel de administración: `/administracion` (incluye dashboard de estadísticas).
- Respuesta de usuarios no autorizados: `/no-autorizado`.
- API: `/auth/**`, `/api/figuras`, `/api/categorias`, `/api/color`, `/api/imagenes`, `/api/favorito`, `/api/valoraciones`, `/api/comentarios` y `/api/dashboard/kpis`.

El listado paginado de figuras admite `page` (desde 0), `size` (de 1 a 50), `nombre`, `categoriaId`, `soloFavoritos` y `sortBy` (`recientes`, `antiguos`, `valorados` o `populares`). La respuesta incluye `contenido`, `paginaActual`, `totalPaginas`, `totalElementos` y `tamanoPagina`. El panel de administración y el dashboard están protegidos para el rol administrador.

La API también expone `GET /actuator/health` y `GET /actuator/info`; las métricas de Prometheus están disponibles en `GET /actuator/prometheus` para administradores.

## 📌 Evolución de versiones

- **Versión 1:** catálogo, búsqueda, filtros, CRUD de figuras, categorías, colores e imágenes.
- **Versión 2:** autenticación y autorización, verificación de correo, recuperación de contraseña, favoritos, valoraciones, comentarios y galería con varias imágenes.
- **Versión 3:** dashboard de estadísticas, almacenamiento de imágenes en ImageKit, Dockerización, monitorización con Actuator/Prometheus.
- **Versión 4:** paginación real del catálogo, filtros combinables, ordenación por métricas, métricas denormalizadas e índices MongoDB para mejorar el rendimiento.

## 👤 Autor

Proyecto desarrollado como ejercicio de portfolio y aprendizaje full stack.

## 📄 Licencia

Este proyecto se distribuye bajo la licencia MIT.
