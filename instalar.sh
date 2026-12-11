#!/usr/bin/env bash
# Instalador de Partner 360 Studio para una VPS con Ubuntu 24.04.
#
# Uso (una sola línea, como root):
#   curl -fsSL https://raw.githubusercontent.com/Partner360/suite-video-instalar/main/instalar.sh | bash
#
# Opcional: si tienes dominio propio apuntando a la VPS, ponlo delante:
#   curl -fsSL https://raw.githubusercontent.com/Partner360/suite-video-instalar/main/instalar.sh | DOMINIO=videos.midominio.com bash
#
# Qué hace: comprueba la VPS, activa la seguridad básica, instala Docker,
# descarga la suite y la arranca. Si ya estaba instalada, la actualiza
# conservando tus vídeos, claves y ajustes.
# No crea usuarios ni da acceso a nadie más a tu VPS.
set -euo pipefail

IMAGEN="${IMAGEN:-ghcr.io/partner360/suite-video:latest}"
CARPETA=/opt/suite-video

[ "$(id -u)" -eq 0 ] || { echo "Ejecútalo como root (o pon 'sudo' delante de 'bash')."; exit 1; }

echo "==> Instalando Partner 360 Studio"
echo "==> 1/5 Comprobando la VPS..."
MEMORIA_GB=$(( $(awk '/MemTotal/ {print $2}' /proc/meminfo) / 1024 / 1024 ))
DISCO_GB=$(df -BG --output=avail / | tail -1 | tr -dc 0-9)
[ "$MEMORIA_GB" -ge 7 ] || echo "    AVISO: tu VPS tiene ${MEMORIA_GB} GB de memoria. Se recomiendan 8 GB (plan KVM 2) para transcribir en la VPS."
[ "$DISCO_GB" -ge 30 ] || echo "    AVISO: quedan ${DISCO_GB} GB libres. Se recomiendan al menos 30 GB para trabajar con vídeos."
if [ -z "$(swapon --show)" ] && [ "$DISCO_GB" -ge 20 ]; then
  # Memoria de reserva: evita que la transcripción se corte si falta memoria.
  { fallocate -l 4G /swapfile && chmod 600 /swapfile && mkswap -q /swapfile && swapon /swapfile \
    && { grep -q '^/swapfile' /etc/fstab || echo '/swapfile none swap sw 0 0' >> /etc/fstab; }; } \
    || echo "    (No se pudo crear la memoria de reserva. No es grave.)"
fi

echo "==> 2/5 Seguridad básica y Docker..."
apt-get update -qq
apt-get install -y -qq unattended-upgrades ufw >/dev/null  # actualizaciones de seguridad automáticas
if ! command -v docker >/dev/null; then
  apt-get install -y -qq docker.io docker-compose-v2 >/dev/null
fi
docker compose version >/dev/null 2>&1 || apt-get install -y -qq docker-compose-v2 >/dev/null
systemctl enable --now docker >/dev/null
if ! ufw status | grep -q "Status: active"; then
  # Cortafuegos: solo la web (80, 443) y la consola (SSH) quedan abiertas.
  for PUERTO in 22 $(sshd -T 2>/dev/null | awk '/^port /{print $2}'); do ufw allow "$PUERTO/tcp" >/dev/null; done
  ufw allow 80/tcp >/dev/null && ufw allow 443/tcp >/dev/null && ufw --force enable >/dev/null
fi

echo "==> 3/5 Descargando Partner 360 Studio..."
mkdir -p "$CARPETA/datos"
cd "$CARPETA"
docker pull -q "$IMAGEN"
sacar() { docker run --rm "$IMAGEN" cat "/despliegue/$1" > "$2"; }
sacar docker-compose.yml docker-compose.yml
sacar Caddyfile Caddyfile
# El botón «Actualizar la suite» del panel: el sistema vigila su aviso y actualiza.
sacar actualizar.sh actualizar.sh
sacar sistema/suite-video-actualizar.path /etc/systemd/system/suite-video-actualizar.path
sacar sistema/suite-video-actualizar.service /etc/systemd/system/suite-video-actualizar.service
systemctl daemon-reload && systemctl enable --now suite-video-actualizar.path >/dev/null 2>&1
echo '{"version": 1}' > datos/actualizador.json
docker image inspect -f '{{index .RepoDigests 0}}' "$IMAGEN" | sed 's/.*@//' > datos/version_instalada

echo "==> 4/5 Preparando tus ajustes (solo la primera vez)..."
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

echo "==> 5/5 Arrancando..."
docker compose up -d --remove-orphans
source .env

echo
echo "¡Listo! Partner 360 Studio está instalado."
echo "Abre tu panel en:   https://$DOMINIO"
echo "Código de alta (te lo pedirá la primera vez):   $CODIGO_ALTA"
echo "Si no carga al momento, espera 1 minuto: se está creando el candado HTTPS."
echo "Para actualizar en el futuro no hace falta volver aquí: usa el botón «Actualizar la suite» del panel."
