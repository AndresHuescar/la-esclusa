# UT3.2 · La esclusa

Práctica de colisiones, capas, máscaras y disparadores (RA3.a–b y RA3.g) en Godot 4.7.

## Cómo abrirlo

1. Clonar el repositorio.
2. En Godot 4.7, **Importar** → elegir `project.godot`.
3. Pulsar **F5**. Flechas para moverse, **R** para reiniciar.
4. Para ver las formas: **Depuración → Formas de colisión visibles**.

## 1. Qué forma corta el paso y cuál detecta

- **Corta el paso:** la `Forma` (CollisionShape2D) de **Puerta**, que es un `StaticBody2D` en la capa 1 (Escenario). El jugador tiene la máscara en la capa 1, así que choca con ella mientras está cerrada.
- **Detecta la entrada:** la `Forma` de **Sensor**, que es un `Area2D` (la zona azul). No bloquea: solo emite `body_entered` cuando entra un cuerpo de una capa que esté en su máscara.

## 2. Capas y máscara (el fallo del dron)

| Nodo    | Capa         | Máscara                     |
|---------|--------------|-----------------------------|
| Jugador | 2 (Jugador)  | 1 (Escenario)               |
| Dron    | 3 (Dron)     | 1 (Escenario)               |
| Sensor  | ninguna      | **antes 3 (Dron) → ahora 2 (Jugador)** |

La máscara del sensor tenía marcada la **casilla 3**, la capa del dron. Por eso la puerta la abría el dron y no el jugador.
**Cambio:** en `Sensor` → Inspector → Collision → Mask, desmarco la casilla **3** y marco la **2**. Ahora el sensor solo detecta al **Jugador** y el dron pasa por la zona sin abrir nada.

## 3. Señal y condición (volver a pisar la zona)

En Nodo → Señales, `body_entered` de `Sensor` va a `_on_sensor_body_entered` en `esclusa.gd`. Cada vez que el jugador entra se emite otra vez, así que el contador subía a 2, 3…
Al principio de la función he puesto una condición con el contador que ya existía:

```gdscript
func _on_sensor_body_entered(cuerpo: Node2D) -> void:
	if activaciones > 0:
		return
	activaciones += 1
	...
```

Si la puerta ya se abrió, la función sale sin hacer nada.

## 4. Resultados de las pruebas

| Caso | Esperado | Antes de corregir | Después de corregir |
|------|----------|-------------------|---------------------|
| El jugador pisa el sensor por primera vez | Se abre la puerta. Contador a 1. | La puerta sigue cerrada, contador a 0 (el sensor no ve al jugador). | ✅ Se abre la puerta. Contador a 1. «Jugador ha activado el sensor.» |
| El dron cruza antes que el jugador | La puerta sigue cerrada. Contador a 0. | El dron abre la puerta, contador a 1. «Dron ha activado el sensor.» | ✅ La puerta sigue cerrada. Contador a 0. Al pisar después el jugador se abre y marca 1. |
| El jugador sale de la zona y vuelve a entrar | La puerta sigue abierta. Contador a 1. | Con solo la máscara arreglada, el contador sube a 2. | ✅ La puerta sigue abierta. Contador a 1. |
| Partida completa (2 baterías → sensor → salida) | «Entrega completada.» | — | ✅ «Entrega completada. Pulsa R para repetir.» |

Las he repetido después de pulsar R y también con la regla nueva activada: dan lo mismo.

## 5. Mi regla: el dron

**Qué he cambiado:** el dron lleva un `Area2D` hijo, `Dron/Contacto`, sin capa y con la máscara en **Jugador (2)**, del mismo tamaño que el dron. Su `body_entered` va a `_on_contacto_dron_body_entered`: si toca al jugador sale «Fin de partida», el jugador se pone rojo y se paran el jugador, el dron y todos los disparadores (sensor, salida, baterías) hasta pulsar R.
**Qué tiene que hacer ahora el jugador:** como el sensor está en la ruta del dron, hay que pisarlo y cruzar hacia la puerta calculando cuándo pasa el dron, sin tocarlo.
**Dónde se prueba:** en la zona azul del sensor y la línea vertical por la que patrulla el dron (x = 525).

| Caso | Cómo probarlo | Resultado |
|------|---------------|-----------|
| Activa la regla | Pulsar F5 y ponerse en la línea del dron (por ejemplo, en el centro del sensor) hasta que llegue. | ✅ «Fin de partida: te ha tocado el dron. Pulsa R para reiniciar.» El jugador y el dron se quedan quietos, la zona azul ya no abre la puerta y R reinicia la partida. |
| Resultado distinto | Pisar el borde izquierdo del sensor y quedarse quieto mientras el dron pasa al lado (a unos 7 px) sin tocarlo. | ✅ La partida sigue, la puerta se abre (contador a 1) y, cruzando cuando el dron está abajo, se llega a la salida con las dos baterías. |
