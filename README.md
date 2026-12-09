# Instalar Suite Vídeo

Suite de vídeo con IA gratuita que se instala en tu propia VPS (Hostinger, Ubuntu 24.04).

## Instalación

Abre la consola web de tu VPS y pega esta línea:

```bash
curl -fsSL https://raw.githubusercontent.com/Partner360/suite-video-instalar/main/instalar.sh | bash
```

Al terminar verás la dirección de tu panel y un **código de alta**. Abre la dirección, escribe el código y crea tu contraseña.

¿Tienes dominio propio apuntando a la VPS? Usa:

```bash
curl -fsSL https://raw.githubusercontent.com/Partner360/suite-video-instalar/main/instalar.sh | DOMINIO=videos.midominio.com bash
```

## Antes de ejecutarlo

El instalador ([instalar.sh](instalar.sh)) es corto a propósito para que puedas leerlo. Solo instala Docker, descarga la suite en `/opt/suite-video` y la arranca. No da acceso a tu VPS a nadie más.

Puedes volver a ejecutarlo cuando quieras: conserva tus ajustes.
