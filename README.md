# Task Manager - Proyecto Final Ingenieria de Software

Aplicacion web completa con autenticacion, gestion de tareas, CI/CD y despliegue Blue-Green.

## Estructura

```
/
├── backend/          # API Node.js + Express + Prisma + PostgreSQL
├── frontend/         # React + Vite
├── nginx/            # Configuracion Nginx para Blue-Green
├── scripts/          # Scripts de utilidad (swap Blue-Green)
├── .github/workflows/# CI/CD con GitHub Actions
└── docker-compose.yml
```

## Requisitos

- Node.js 18+
- Docker y Docker Compose (opcional, para desarrollo local)
- Cuenta en Render.com (para deployment)
- GitHub (para CI/CD y repositorio)

## Desarrollo Local

### 1. Base de datos (Docker)

```bash
docker-compose up -d db
```

### 2. Backend

```bash
cd backend
cp .env.example .env
npm install
npx prisma migrate dev --name init
npx prisma db seed
npm run dev
```

### 3. Frontend

```bash
cd frontend
npm install
npm run dev
```

La app estara disponible en `http://localhost:5173` y la API en `http://localhost:3000`.

### Todo con Docker Compose

```bash
docker-compose up --build
```

## Despliegue en Render.com

### Backend (Web Service)

1. Crea un nuevo **Web Service** en Render.
2. Conecta tu repo de GitHub.
3. Configura:
   - **Root Directory:** `backend`
   - **Build Command:** `npm install && npx prisma generate && npx prisma migrate deploy`
   - **Start Command:** `node src/index.js`
4. Agrega variables de entorno:
   - `DATABASE_URL`: Internal Database URL de tu PostgreSQL en Render.
   - `JWT_SECRET`: Una clave secreta segura.
   - `FRONTEND_URL`: URL de tu frontend en Render.
   - `NODE_ENV`: `production`
5. Crea un **Deploy Hook** y copia la URL.

### Frontend (Static Site)

1. Crea un nuevo **Static Site** en Render.
2. Conecta tu repo de GitHub.
3. Configura:
   - **Root Directory:** `frontend`
   - **Build Command:** `npm install && npm run build`
   - **Publish Directory:** `dist`
4. Agrega variable de entorno:
   - `VITE_API_URL`: URL de tu backend en Render + `/api` (ej. `https://tu-api.onrender.com/api`)
5. Crea un **Deploy Hook** y copia la URL.

### CI/CD con GitHub Actions

En tu repositorio de GitHub, agrega estos **Secrets**:

- `RENDER_BACKEND_DEPLOY_HOOK`: URL del deploy hook del backend.
- `RENDER_FRONTEND_DEPLOY_HOOK`: URL del deploy hook del frontend.
- `VITE_API_URL`: URL de la API para el build del frontend.

Cada push a `main` o `develop` ejecutara automaticamente:
1. Tests
2. Build
3. Deploy a Render

## Blue-Green Deployment (Demostracion)

Para demostrar deployment sin downtime usando Docker + Nginx:

```bash
# 1. Iniciar ambos ambientes
docker-compose -f docker-compose.blue-green.yml up -d

# 2. Verificar estado actual (rutea a blue por defecto)
curl http://localhost:8080/health

# 3. Realizar cambios y deployar a green
#    (reconstruir la imagen green si es necesario)

# 4. Verificar que green esta saludable
curl http://localhost:3002/health

# 5. Ejecutar swap (cambiar trafico a green)
./scripts/swap.sh green

# 6. Verificar que el trafico ahora va a green
curl http://localhost:8080/health
```

### Evidencias para la presentacion

- Captura de pantalla antes del swap (trafico en blue).
- Captura del ambiente green funcionando en su puerto.
- Captura del script de swap ejecutado.
- Captura despues del swap (trafico en green).

## Ramas Git sugeridas

- `main`: Codigo en produccion.
- `develop`: Integracion continua.
- `feature/nombre`: Nuevas funcionalidades.

## Herramientas utilizadas (IA)

- **GitHub Copilot / ChatGPT**: Generacion de estructura base, configuracion de Docker y CI/CD, y estilos CSS.
- Partes generadas con IA: Dockerfiles, GitHub Actions YAML, Nginx configs, script swap.sh, README.

## Notas

- El objetivo es demostrar el **proceso moderno de Ingenieria de Software**, no la complejidad del sistema.
- El backend expone endpoints REST documentados implicitamente en `src/routes/`.
