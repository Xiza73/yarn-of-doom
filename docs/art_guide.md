# 🎨 Yarn of Doom — Guía de Arte

## Estilo Visual
**Pixel art retro** (estilo 16-bit/32-bit), colores vibrantes pero con paleta limitada.
Inspiración visual: Vampire Survivors, Stardew Valley, Catmaze.

---

## Especificaciones Técnicas

### Tamaños de sprites

| Asset | Tamaño (px) | Formato | Notas |
|---|---|---|---|
| Personaje (gato) | 32x32 | PNG | Spritesheet con animaciones |
| Enemigos pequeños | 32x32 | PNG | Ratones, etc. |
| Enemigos grandes | 48x48 o 64x64 | PNG | Perros, jefes |
| Tiles del mapa | 16x16 | PNG | Tileset en una sola imagen |
| Proyectiles | 8x8 o 16x16 | PNG | Bolas de pelo, etc. |
| Gemas de XP | 8x8 o 16x16 | PNG | Pequeña y mediana |
| Iconos de armas (UI) | 32x32 | PNG | Para HUD y menú level-up |
| Iconos de UI | 16x16 o 32x32 | PNG | Botones, indicadores |
| Efectos/partículas | 16x16 | PNG | Explosiones, flashes |

### Formato de archivo
- **PNG** con fondo transparente (alpha channel)
- **Sin compresión con pérdida** — Godot maneja la compresión internamente
- **No usar JPG** para sprites de juego

### Spritesheets
Los sprites animados deben organizarse en **spritesheets horizontales** (todos los frames en una fila):

```
[frame1][frame2][frame3][frame4]  ← una fila por animación
```

O en **grid** si hay muchas animaciones:
```
[idle_1][idle_2][idle_3][idle_4]      ← fila 1: idle
[walk_1][walk_2][walk_3][walk_4]      ← fila 2: walk
[hurt_1][hurt_2]                       ← fila 3: hurt
```

### Animaciones necesarias por personaje

| Animación | Frames | FPS | Direcciones |
|---|---|---|---|
| Idle | 2-4 | 4 | Abajo (1 dir para MVP) |
| Walk | 4-6 | 8 | 4 direcciones (abajo, arriba, izq, der) |
| Hurt | 2 | 8 | 1 dirección |
| Death | 3-4 | 6 | 1 dirección |

**Nota MVP:** Para simplificar, los sprites de izquierda se pueden obtener volteando (flip_h) los de derecha. Esto reduce el trabajo a la mitad.

### Animaciones necesarias por enemigo

| Animación | Frames | FPS |
|---|---|---|
| Walk | 2-4 | 6 |
| Hurt | 1-2 (flash blanco) | — |
| Death | 2-3 | 8 |

---

## Paleta de Colores Sugerida

Usar una paleta limitada mantiene la consistencia visual del pixel art.
Paleta recomendada: **ENDESGA 32** (32 colores, muy popular para pixel art).

Se puede descargar de: https://lospec.com/palette-list/endesga-32

### Colores clave del juego
- **Michi Naranja:** Tonos naranjas/ámbar
- **Enemigos (ratones):** Grises, marrones
- **Enemigos (perros):** Marrones oscuros
- **Gemas XP:** Azul brillante (pequeña), verde brillante (mediana)
- **Daño/HP:** Rojo
- **UI/XP bar:** Azul / cian
- **Mapa (callejón):** Grises oscuros, azules noche, amarillos de farolas

---

## Lista de Assets Necesarios (MVP)

### Prioridad ALTA (necesarios para jugar)

#### Personaje
- [ ] `michi_naranja_idle.png` — Spritesheet idle (4 frames, 32x32)
- [ ] `michi_naranja_walk_down.png` — Walk abajo (4 frames, 32x32)
- [ ] `michi_naranja_walk_up.png` — Walk arriba (4 frames, 32x32)
- [ ] `michi_naranja_walk_side.png` — Walk lateral (4 frames, 32x32, flip para la otra dir)

#### Enemigos
- [ ] `mouse_basic.png` — Ratón gris, walk (2-4 frames, 32x32)
- [ ] `mouse_fast.png` — Ratón marrón/oscuro, walk (2-4 frames, 32x32)
- [ ] `dog_basic.png` — Perro callejero, walk (2-4 frames, 48x48)

#### Armas/Efectos
- [ ] `claw_slash.png` — Efecto de zarpazo (3 frames, 32x32)
- [ ] `hairball.png` — Proyectil bola de pelo (1-2 frames, 8x8)
- [ ] `sonic_purr.png` — Onda circular (3 frames, 64x64 expandible)
- [ ] `yarn_ball.png` — Ovillo orbital (1 frame, 16x16)

#### Pickups
- [ ] `xp_gem_small.png` — Gema azul pequeña (1-2 frames, 8x8)
- [ ] `xp_gem_medium.png` — Gema verde mediana (1-2 frames, 16x16)

#### Mapa
- [ ] `tileset_alley.png` — Tileset del callejón (16x16 tiles en grid)
  - Suelo de asfalto (variaciones)
  - Pared de ladrillo
  - Alcantarilla
  - Charco de agua
  - Borde/límite

### Prioridad MEDIA (para polish)

#### UI
- [ ] `icon_zarpazo.png` — Icono arma (32x32)
- [ ] `icon_bola_pelo.png` — Icono arma (32x32)
- [ ] `icon_ronroneo.png` — Icono arma (32x32)
- [ ] `icon_ovillo.png` — Icono arma (32x32)
- [ ] `hp_bar_frame.png` — Marco de barra HP
- [ ] `xp_bar_frame.png` — Marco de barra XP
- [ ] `logo_cat_survivors.png` — Logo del juego para menú principal

#### Decoración del mapa
- [ ] `deco_trash_can.png` — Bote de basura (32x32 o 32x48)
- [ ] `deco_cardboard_box.png` — Caja de cartón (32x32)
- [ ] `deco_lamp_post.png` — Farola (16x48)

### Prioridad BAJA (se pueden usar placeholders)
- [ ] Partículas de muerte de enemigo
- [ ] Efecto de level-up
- [ ] Efecto de recoger gema
- [ ] Efecto de daño recibido

---

## Generación con IA — Guía Práctica

### Herramientas recomendadas

| Herramienta | Mejor para | Precio |
|---|---|---|
| **Stable Diffusion + LoRA pixel art** | Sprites y tilesets | Gratis (local) |
| **DALL-E 3 (ChatGPT Plus)** | Concepto rápido, luego retocar | $20/mes |
| **Midjourney** | Concepto y estilo visual | $10/mes |
| **Pixellab.ai** | Pixel art directo | Freemium |
| **Aseprite** | Retocar TODO lo generado | $20 (una vez) |
| **LibreSprite** | Alternativa gratis a Aseprite | Gratis |
| **Piskel** (web) | Pixel art rápido en navegador | Gratis |

### Flujo de trabajo recomendado

1. **Generar concepto** con DALL-E/Midjourney a alta resolución
2. **Reducir a pixel art** en Aseprite (resize + limpieza manual)
3. **Ajustar paleta** a ENDESGA 32 (o tu paleta elegida)
4. **Crear spritesheet** organizando frames en Aseprite
5. **Exportar como PNG** con fondo transparente

### Prompts sugeridos para IA

#### Gato jugable (Michi Naranja)
```
pixel art spritesheet, orange tabby cat, top-down view, 32x32 pixels,
4-frame walk cycle, cute chibi proportions, retro 16-bit game style,
transparent background, clean pixel art, ENDESGA-32 palette
```

#### Enemigo (ratón)
```
pixel art spritesheet, small gray mouse enemy, top-down view, 32x32 pixels,
2-frame walk animation, retro game asset, pixel art style,
transparent background, simple design
```

#### Enemigo (perro)
```
pixel art spritesheet, brown stray dog, top-down view, 48x48 pixels,
2-frame walk animation, menacing but cartoonish, retro game style,
transparent background, pixel art
```

#### Tileset (callejón)
```
pixel art tileset, dark urban alley, top-down perspective, 16x16 tile grid,
asphalt, brick walls, sewer grate, puddles, night time ambiance,
retro game asset, seamless tiles, ENDESGA-32 palette
```

#### Efectos de armas
```
pixel art game effects, slash effect / projectile / shockwave,
small sprite 16x16 or 32x32, 3-frame animation, transparent background,
bright colors, retro game style
```

### Tips importantes para IA

1. **La IA NO genera spritesheets correctos directamente.** Genera el concepto y luego
   tú recortas y organizas los frames en Aseprite.

2. **Genera grande, reduce después.** Pide imágenes de 512x512 o más, luego reducelas
   a 32x32 en Aseprite con el modo de interpolación "Nearest Neighbor" (para mantener
   los píxeles nítidos).

3. **Consistencia de estilo.** Usa el mismo prompt base para todos los assets del mismo
   tipo. Cambia solo el sujeto.

4. **Post-procesamiento obligatorio.** Siempre retocar en Aseprite:
   - Limpiar bordes y píxeles sueltos
   - Ajustar a la paleta de colores
   - Verificar que el fondo sea 100% transparente
   - Asegurar que el sprite encaje en el tamaño exacto (32x32, etc.)

5. **Para el MVP:** Está perfectamente bien usar cuadrados de colores como placeholders.
   El arte se puede reemplazar en cualquier momento sin tocar el código.

---

## Placeholders para Desarrollo

Mientras no haya arte final, usar estos placeholders (se crean en código):

| Asset | Placeholder |
|---|---|
| Michi Naranja | Cuadrado naranja 32x32 con 2 puntos (ojos) |
| Ratón básico | Cuadrado gris 24x24 |
| Ratón rápido | Cuadrado marrón 20x20 |
| Perro | Cuadrado marrón oscuro 40x40 |
| Zarpazo | Semicírculo rojo semi-transparente |
| Bola de pelo | Círculo gris 8x8 |
| Gema XP | Diamante azul 8x8 |
| Tiles | Cuadrados verdes/grises de 16x16 |

Estos se implementan con `ColorRect` o dibujando con `_draw()` en GDScript.
