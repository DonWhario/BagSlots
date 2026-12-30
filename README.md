# BagSlots

Addon para **WoW Forever** que muestra, sobre el botón de la mochila, cuántas casillas libres te quedan en el inventario. Si tu personaje es cazador, también muestra cuántas flechas y balas llevas.

![Mochila de un cazador, con munición arriba y casillas libres abajo, junto a la de otras clases, solo con casillas libres](images/mochila.png)

*Las imágenes de esta página son ilustraciones; en el juego el aspecto puede variar un poco.*

## Qué muestra

- **Casillas libres** (abajo): espacios vacíos en la mochila y las bolsas normales. No cuenta los del carcaj ni otras bolsas especiales.
- **Munición** (arriba, solo cazadores): total de flechas y balas en todas las bolsas, incluido el carcaj.

El color indica cuánto queda:

![Los tres estados de color: normal, queda poco y en cero](images/colores.png)

| Color | Casillas libres | Munición |
| --- | --- | --- |
| Normal | Más de 5 (verde) | Más de 200 (blanco) |
| Amarillo | De 1 a 5 | De 1 a 200 |
| Rojo | 0 | 0 |

## Recuadro flotante

Es opcional y viene oculto. Actívalo con `/bagslots toggle` y arrástralo a donde quieras. Muestra las flechas y las balas por separado.

![Recuadro flotante de un cazador, con bolsas y flechas, y el de otras clases, solo con bolsas](images/recuadro.png)

## Instalación

1. Descarga el addon con **Code → Download ZIP** y descomprímelo.
2. Cambia el nombre de la carpeta `BagSlots-main` a `BagSlots`.
3. Cópiala en `World of Warcraft/_forever_/Interface/AddOns/`.
4. Reinicia el juego por completo.

## Comandos

También puedes usar `/bs` en lugar de `/bagslots`.

| Comando | Qué hace |
| --- | --- |
| `/bagslots` | Escribe el conteo en el chat |
| `/bagslots toggle` | Muestra u oculta el recuadro flotante |
| `/bagslots lock` | Bloquea el recuadro para que no se mueva |
| `/bagslots unlock` | Desbloquea el recuadro |
| `/bagslots reset` | Devuelve el recuadro a su posición inicial |
