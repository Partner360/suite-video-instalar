#!/usr/bin/env bash
# Instalador de Suite Vídeo para una VPS con Ubuntu 24.04.
#
# Uso (una sola línea, como root):
#   curl -fsSL https://raw.githubusercontent.com/Partner360/suite-video-instalar/main/instalar.sh | bash
#
# Opcional: si tienes dominio propio apuntando a la VPS, ponlo delante:
#   curl -fsSL https://raw.githubusercontent.com/Partner360/suite-video-instalar/main/instalar.sh | DOMINIO=videos.midominio.com bash
#
# Qué hace: instala Docker, descarga la suite y la arranca.
# No crea usuarios ni da acceso a nadie más a tu VPS.
set -euo pipefail

IMAGEN="${IMAGEN:-ghcr.io/partner360/suite-video:latest}"
CARPETA=/opt/suite-video

[ "$(id -u)" -eq 0 ] || { echo "Ejecútalo como root (o pon 'sudo' delante de 'bash')."; exit 1; }

echo "==> 1/4 Instalando Docker (si hace falta)..."
if ! command -v docker >/dev/null; then
  apt-get update -qq
  apt-get install -y -qq docker.io docker-compose-v2
fi
docker compose version >/dev/null 2>&1 || apt-get install -y -qq docker-compose-v2
systemctl enable --now docker >/dev/null

echo "==> 2/4 Descargando la suite..."
mkdir -p "$CARPETA/datos"
cd "$CARPETA"
docker pull -q "$IMAGEN"
docker run --rm "$IMAGEN" cat /despliegue/docker-compose.yml > docker-compose.yml
docker run --rm "$IMAGEN" cat /despliegue/Caddyfile > Caddyfile

echo "==> 3/4 Preparando tus ajustes (solo la primera vez)..."
if [ ! -f .env ]; then
  IP="$(curl -4 -fsS https://api.ipify.org || hostname -I | awk '{print $1}')"
  cat > .env <<EOF
IMAGEN=$IMAGEN
DOMINIO=${DOMINIO:-${IP//./-}.sslip.io}
CLAVE_SECRETA=$(openssl rand -hex 32)
CODIGO_ALTA=$(openssl rand -hex 3)
EOF
  chmod 600 .env
fi

echo "==> 4/4 Arrancando..."
docker compose up -d --remove-orphans
source .env

echo
echo "¡Listo! Abre tu panel en:   https://$DOMINIO"
echo "Código de alta (te lo pedirá la primera vez):   $CODIGO_ALTA"
echo "Si no carga al momento, espera 1 minuto: se está creando el candado HTTPS."
