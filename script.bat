@echo off
echo ============================================
echo   Script de Despliegue - Aplicacion Kubernetes
echo ============================================

REM CONFIGURACIONES, USUARIO DE DOCKERHUB Y TAGS
set DOCKER_REGISTRY=lucasmpalu 
set API_VERSION=1.0
set FRONTEND_VERSION=1.0

echo.
echo [1/6] Construyendo imagen del backend (API)...
echo =============================================
cd backend
docker build -t %DOCKER_REGISTRY%/api:%API_VERSION% .
if %errorlevel% neq 0 (
    echo ERROR: Fallo al construir imagen del backend
    exit /b 1
)
cd ..

echo.
echo [2/6] Construyendo imagen del frontend...
echo ========================================
cd frontend
docker build -t %DOCKER_REGISTRY%/front:%FRONTEND_VERSION% .
if %errorlevel% neq 0 (
    echo ERROR: Fallo al construir imagen del frontend
    exit /b 1
)
cd ..

echo.
echo [3/6] Subiendo imagenes al Docker Hub...
echo =======================================
docker push %DOCKER_REGISTRY%/api:%API_VERSION%
if %errorlevel% neq 0 (
    echo ERROR: Fallo al subir la imagen de la API
    exit /b 1
)

docker push %DOCKER_REGISTRY%/front:%FRONTEND_VERSION%
if %errorlevel% neq 0 (
    echo ERROR: Fallo al subir la imagen del frontend
    exit /b 1
)

echo.
echo [4/6] Creando ConfigMap para inicializacion de la base de datos...
echo =================================================================
kubectl create configmap mysql-initdb --from-file=database/sql.sql --dry-run=client -o yaml | kubectl apply -f -
if %errorlevel% neq 0 (
    echo ERROR: Fallo al crear ConfigMap
    exit /b 1
)

echo.
echo [5/6] Aplicando secretos de Kubernetes...
echo ========================================
kubectl apply -f k8s/secrets/
if %errorlevel% neq 0 (
    echo ERROR: Fallo al aplicar secretos
    exit /b 1
)

echo.
echo [6/6] Aplicando deployments y servicios...
echo =========================================
kubectl apply -f k8s/deployments/
kubectl apply -f k8s/services/

if exist "k8s\ingress\" (
    echo.
    echo Aplicando configuracion de ingress...
    kubectl apply -f k8s/ingress/
)

echo.
echo ============================================
echo   Despliegue completado con exito!
echo ============================================
echo.
echo Verificando estado de los pods...
kubectl get pods
echo.
echo Verificando servicios...
kubectl get services
echo.
echo Para acceder a la aplicacion:
echo - Verifique la IP externa del servicio
echo - Use: kubectl get services
echo.
pause