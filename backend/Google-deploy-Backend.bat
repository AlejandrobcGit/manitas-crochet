@echo off
setlocal

echo ==================================================
echo ARIBA CROCHET - DEPLOY BACKEND - GOOGLE CLOUD RUN
echo ==================================================

set PROJECT_ID=arribacrochet
set REGION=europe-southwest1
set REPOSITORY=backend
set IMAGE=backend
set VERSION=latest
set KEEP=3

set IMAGE_PATH=%REGION%-docker.pkg.dev/%PROJECT_ID%/%REPOSITORY%/%IMAGE%

echo.
echo [1/5] Construyendo imagen...
docker build -t %IMAGE%:%VERSION% .

if errorlevel 1 (
    echo ERROR construyendo la imagen
    pause
    exit /b 1
)

echo.
echo [2/5] Etiquetando imagen...
docker tag %IMAGE%:%VERSION% %IMAGE_PATH%:%VERSION%

if errorlevel 1 (
    echo ERROR etiquetando la imagen
    pause
    exit /b 1
)

echo.
echo [3/5] Subiendo a Artifact Registry...
docker push %IMAGE_PATH%:%VERSION%

if errorlevel 1 (
    echo ERROR subiendo la imagen
    pause
    exit /b 1
)

echo.
echo [4/5] Desplegando Cloud Run...
gcloud run deploy backend ^
--image=%IMAGE_PATH%:%VERSION% ^
--region=%REGION% ^
--platform=managed ^
--allow-unauthenticated ^
--memory=512Mi ^
--cpu=1 ^
--min-instances=0 ^
--max-instances=3 ^
--env-vars-file=env.yaml ^
--set-secrets=MONGODB_URI=mongodb-uri:latest,EMAIL_PASSWORD=EMAIL_PASSWORD:latest,JWT_SECRET=JWT_SECRET:latest,IMAGEKIT_PUBLIC_KEY=IMAGEKIT_PUBLIC_KEY:latest,IMAGEKIT_PRIVATE_KEY=IMAGEKIT_PRIVATE_KEY:latest

if errorlevel 1 (
    echo ERROR desplegando Cloud Run
    pause
    exit /b 1
)

echo.
echo [5/5] Limpiando imagenes antiguas (se conservan las ultimas %KEEP%)...
for /f "skip=%KEEP% delims=" %%D in ('gcloud artifacts docker images list %IMAGE_PATH% --sort-by=~CREATE_TIME --format="value(version)"') do (
    echo Borrando %%D
    gcloud artifacts docker images delete "%IMAGE_PATH%@%%D" --delete-tags --quiet
)

echo.
echo ======================================
echo DESPLIEGUE COMPLETADO
echo ======================================

pause 	