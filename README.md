# Partner 360 Studio

> **En beta.** La suite está en pruebas: puede tener fallos y cambiar a menudo.

**Partner 360 Studio** convierte tus grabaciones en vídeos listos para publicar, desde tu propia VPS:

- **Clipper:** de un vídeo largo saca de 5 a 15 clips verticales con gancho, subtítulos animados y textos para publicar.
- **Editor de bruto:** quita silencios, muletillas y tomas falsas; añade textos, iconos, B-roll, tu presentación junto a la cámara y música sin derechos; y te propone el título, la descripción y los capítulos para YouTube.

Tus vídeos se quedan en tu VPS. Tú pones tus claves (Claude y, si quieres, Deepgram o Pexels) y pagas solo lo que uses, normalmente céntimos por vídeo.

## Requisitos

- Una VPS **KVM 2** (8 GB de memoria) con **Ubuntu 24.04**. Contrátala en **[hostinger.com/FABIOVPS10](https://hostinger.com/FABIOVPS10)** con el cupón **FABIO** para tener un **10 % de descuento**.
- Una clave de la API de Claude.

## Instalación

Abre la consola web de tu VPS (en Hostinger: tu VPS → *Terminal*) y pega esta línea:

```bash
curl -fsSL https://raw.githubusercontent.com/Partner360/suite-video-instalar/main/instalar.sh | bash
```

Al terminar verás la dirección de tu panel y un **código de alta**. Abre la dirección, escribe el código y crea tu contraseña. El instalador ([instalar.sh](instalar.sh)) es corto para que puedas leerlo antes.

¿Tienes un dominio propio apuntando a la VPS? Usa:

```bash
curl -fsSL https://raw.githubusercontent.com/Partner360/suite-video-instalar/main/instalar.sh | DOMINIO=videos.midominio.com bash
```

Para actualizar, pulsa **Actualizar la suite** en el panel.
