# 🐱 Yarn of Doom — Game Design Document (MVP)

## Concepto

**Elevator pitch:** Eres un gato callejero que debe sobrevivir oleadas interminables de
ratones, perros y otros peligros usando armas automáticas que se vuelven más poderosas
con cada nivel. Estilo Vampire Survivors, pero con gatos.

**Loop de juego:**
1. El jugador mueve al gato por el mapa
2. Las armas atacan automáticamente a los enemigos cercanos
3. Los enemigos muertos sueltan gemas de XP
4. Al llenar la barra de XP, el jugador sube de nivel y elige una mejora
5. La dificultad escala con el tiempo hasta que el jugador muere o sobrevive el tiempo límite

**Duración de partida MVP:** ~10 minutos

---

## Personaje Jugable (MVP)

### Michi Naranja
- **Descripción:** Gato atigrado naranja, el clásico gato callejero. Gordito y valiente.
- **Arma inicial:** Zarpazo
- **Stats base:**

| Stat | Valor | Descripción |
|---|---|---|
| HP | 100 | Puntos de vida |
| Velocidad | 200 | Píxeles por segundo |
| Recuperación | 0 | HP regenerado por segundo |
| Daño base | 100% | Multiplicador de daño |
| Área | 100% | Multiplicador de área de efecto |
| Velocidad de ataque | 100% | Multiplicador de cooldown |
| Suerte | 0% | Probabilidad de bonus en level-up |

---

## Armas

### Zarpazo (arma inicial)
- **Tipo:** Melee circular
- **Mecánica:** Ataque en área alrededor del gato
- **Cooldown base:** 1.5s
- **Daño base:** 10

| Nivel | Efecto |
|---|---|
| 1 | Daño base, 1 golpe |
| 2 | +30% daño |
| 3 | +1 golpe adicional (2 total) |
| 4 | +30% área |

### Bola de Pelo
- **Tipo:** Proyectil dirigido
- **Mecánica:** Dispara hacia el enemigo más cercano
- **Cooldown base:** 1.2s
- **Daño base:** 12

| Nivel | Efecto |
|---|---|
| 1 | 1 proyectil |
| 2 | +30% daño |
| 3 | +1 proyectil (2 total) |
| 4 | +30% velocidad de proyectil, +1 proyectil |

### Ronroneo Sónico
- **Tipo:** AOE expansiva
- **Mecánica:** Onda circular que crece desde el gato
- **Cooldown base:** 3.0s
- **Daño base:** 8 (golpea múltiples veces mientras expande)

| Nivel | Efecto |
|---|---|
| 1 | Radio pequeño |
| 2 | +40% radio |
| 3 | +25% daño, empuja enemigos |
| 4 | +40% radio, reduce cooldown 20% |

### Ovillo Destructor
- **Tipo:** Orbital
- **Mecánica:** Ovillos de lana que orbitan al gato
- **Velocidad orbital:** 1 vuelta cada 2s
- **Daño base:** 8 por golpe

| Nivel | Efecto |
|---|---|
| 1 | 1 ovillo |
| 2 | +1 ovillo (2 total) |
| 3 | +30% daño, +20% radio orbital |
| 4 | +1 ovillo (3 total), +20% velocidad |

---

## Enemigos

### Ratón Básico
- **HP:** 20
- **Velocidad:** 80
- **Daño:** 5 (contacto)
- **XP drop:** 1 gema pequeña (1 XP)
- **Aparece desde:** Minuto 0
- **Comportamiento:** Persigue al jugador en línea recta

### Ratón Rápido
- **HP:** 10
- **Velocidad:** 150
- **Daño:** 3 (contacto)
- **XP drop:** 1 gema pequeña (1 XP)
- **Aparece desde:** Minuto 1
- **Comportamiento:** Persigue al jugador, aparece en grupos de 3-5

### Perro Callejero
- **HP:** 80
- **Velocidad:** 50
- **Daño:** 15 (contacto)
- **XP drop:** 1 gema mediana (5 XP)
- **Aparece desde:** Minuto 3
- **Comportamiento:** Persigue lento, tanque

### Tabla de escalado de dificultad (MVP, partida de 10 min)

| Minuto | Enemigos/spawn | Tipos disponibles | HP multiplier |
|---|---|---|---|
| 0-1 | 3-5 | Ratón básico | x1.0 |
| 1-2 | 5-8 | + Ratón rápido | x1.0 |
| 2-3 | 8-12 | Mismos | x1.2 |
| 3-4 | 10-15 | + Perro callejero | x1.3 |
| 4-6 | 15-20 | Todos | x1.5 |
| 6-8 | 20-30 | Todos | x2.0 |
| 8-10 | 30-50 | Todos | x3.0 |

---

## Sistema de XP y Level-Up

### Gemas de experiencia
- **Gema pequeña:** 1 XP (drop de ratones)
- **Gema mediana:** 5 XP (drop de perros y enemigos fuertes)
- **Imán:** Las gemas se atraen al gato cuando está a <64px de distancia

### Curva de XP

| Nivel | XP requerida | XP acumulada |
|---|---|---|
| 2 | 5 | 5 |
| 3 | 10 | 15 |
| 4 | 15 | 30 |
| 5 | 25 | 55 |
| 6 | 35 | 90 |
| 7 | 50 | 140 |
| 8 | 65 | 205 |
| 9 | 85 | 290 |
| 10 | 100 | 390 |
| 11+ | +20 por nivel | ... |

### Pantalla de Level-Up
Al subir de nivel, se pausa el juego y se muestran 3 opciones aleatorias:
- Si no tienes todas las armas: puede aparecer una arma nueva
- Si ya tienes un arma: puede aparecer mejora de esa arma (si no está al máximo)
- Peso aleatorio: armas nuevas tienen menos probabilidad que mejoras

---

## Mapa: Callejón Urbano

- **Tamaño:** 4096x4096 píxeles (128x128 tiles de 32x32)
- **Tema:** Callejón nocturno de ciudad
- **Tiles:** Asfalto, charcos, alcantarillas, paredes de ladrillo
- **Objetos decorativos:** Botes de basura, cajas de cartón, farolas, grafitis
- **Bordes:** Paredes que limitan el mapa (el jugador no puede salir)
- **Iluminación:** Tono azul oscuro, farolas con luz cálida puntual (post-MVP)

---

## UI / HUD

### En partida (HUD)
- **Barra de HP:** Arriba-izquierda, color rojo, con número
- **Barra de XP:** Toda la parte superior, delgada, color azul/verde
- **Timer:** Arriba-centro, cuenta progresiva (MM:SS)
- **Nivel:** Junto al timer
- **Armas equipadas:** Iconos pequeños abajo-izquierda con indicador de nivel

### Menú principal
- Título "Yarn of Doom" con sprite del Michi Naranja
- Botón "Jugar"
- Botón "Salir"
- (Post-MVP: Selección de personaje, Tienda)

### Game Over
- "¡Has caído!" / "¡Sobreviviste!"
- Tiempo sobrevivido
- Enemigos eliminados
- Nivel alcanzado
- Botón "Reintentar" / "Menú principal"

---

## Controles (MVP — PC)

| Acción | Input |
|---|---|
| Mover | WASD / Flechas |
| Pausa | ESC / P |

Las armas disparan automáticamente — no hay botón de ataque.
El joystick virtual para mobile se implementa post-MVP.

---

## Audio (MVP)

Para el MVP se usan sonidos placeholder gratuitos:
- **SFX sugeridos:** maullido (ataque), siseo (daño), tintineo (recoger gema), fanfarria (level-up)
- **Música:** Loop simple ambiental (se busca en OpenGameArt o Freesound)
- **Fuentes:** freesound.org, opengameart.org, kenney.nl
