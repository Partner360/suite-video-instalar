# Instalar Partner 360 Studio

**Partner 360 Studio** es una suite de vídeo con IA gratuita que se instala en tu propia VPS (Hostinger, Ubuntu 24.04).

## ¿Aún no tienes VPS?

Contrata una VPS **KVM 2** (8 GB de memoria) con **Ubuntu 24.04** en Hostinger:
**[hostinger.com/FABIOVPS10](https://hostinger.com/FABIOVPS10)** y usa el cupón **FABIO** para tener un **10 % de descuento**.

## Instalación

Abre la consola web de tu VPS (en Hostinger: tu VPS → *Terminal*) y pega esta línea:

```bash
curl -fsSL https://raw.githubusercontent.com/Partner360/suite-video-instalar/main/instalar.sh | bash
```

Al terminar verás la dirección de tu panel y un **código de alta**. Abre la dirección, escribe el código y crea tu contraseña.

¿Tienes dominio propio apuntando a la VPS? Usa:

```bash
curl -fsSL https://raw.githubusercontent.com/Partner360/suite-video-instalar/main/instalar.sh | DOMINIO=videos.midominio.com bash
```

## Antes de ejecutarlo

El instalador ([instalar.sh](instalar.sh)) es corto a propósito para que puedas leerlo. Hace esto:

1. Comprueba que la VPS tiene memoria y disco suficientes, y crea memoria de reserva si no la hay.
2. Activa la seguridad básica: actualizaciones de seguridad automáticas y un cortafuegos que solo deja abierta la web y la consola.
3. Instala Docker y descarga la suite en `/opt/suite-video`.
4. Prepara tus ajustes privados (solo la primera vez) y arranca la suite.

No da acceso a tu VPS a nadie más.

## Actualizar

Desde el panel: **Actualizar la suite** (abajo del todo). Se hace una copia de seguridad antes y, si algo sale mal, la suite vuelve sola a la versión anterior.

Si tu suite se instaló antes de que existiera ese botón, vuelve a pegar la línea de instalación una vez: conserva tus vídeos, claves y ajustes.
