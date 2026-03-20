# 🐱 Yarn of Doom — Plan de Trabajo (MVP)

## Resumen del Proyecto

**Género:** Roguelike / Bullet Heaven (estilo Vampire Survivors)
**Tema:** Gatos con poderes que sobreviven oleadas de enemigos
**Motor:** Godot 4.6 (GDScript)
**Perspectiva:** Top-down 2D
**Estilo visual:** Pixel art retro (16-bit/32-bit)
**Plataforma objetivo:** PC primero, luego Android / iOS
**Alcance MVP:** 1 gato jugable, 3-4 armas, 1 mapa, enemigos básicos, XP y level-up
**Tiempo estimado MVP:** 1-2 semanas

---

## Fase 0: Preparación (1 día) ✅ EN PROGRESO

### 0.1 — Herramientas
- [x] Instalar Godot 4.6
- [x] Crear proyecto base
- [ ] Instalar Aseprite (o alternativa) para retocar pixel art
- [ ] Configurar Git + repositorio remoto

### 0.2 — Documentación
- [ ] Crear CLAUDE.md (convenciones del proyecto)
- [ ] Crear GDD resumido
- [ ] Crear guía de arte con specs de sprites

### 0.3 — Estructura de carpetas
- [ ] Crear toda la estructura de directorios del proyecto

---

## Fase 1: Movimiento y Cámara (2-3 días)

### 1.1 — Player (Michi Naranja)
- **Nodo:** `CharacterBody2D` > `Sprite2D` + `CollisionShape2D` + `AnimationPlayer`
- **Movimiento:** WASD / flechas para PC (joystick virtual se agrega después)
- **Stats base:** HP=100, velocidad=200, daño base=10
- **Placeholder:** Cuadrado naranja 32x32 con ojos (o sprite si ya está listo)
- **Entregable:** El gato se mueve fluidamente en 4/8 direcciones

### 1.2 — Cámara
- `Camera2D` siguiendo al jugador con smoothing
- Límites del mapa configurados
- **Entregable:** Cámara suave que sigue al gato

### 1.3 — Mapa básico
- `TileMapLayer` con tiles de pasto/suelo placeholder (16x16 o 32x32)
- Mapa suficientemente grande para 10 minutos de juego
- Sistema simple de chunks o mapa grande estático para el MVP
- **Entregable:** Área jugable donde moverse

---

## Fase 2: Enemigos y Combate (3-4 días)

### 2.1 — Enemigos básicos
- **Nodo:** `CharacterBody2D` (o `Area2D` si rendimiento es problema)
- **Tipos para MVP:**
  - **Ratón básico:** Lento (80 vel), HP bajo (20), daño 5
  - **Ratón rápido:** Rápido (150 vel), HP muy bajo (10), daño 3, aparece en grupos
  - **Perro callejero:** Tanque lento (50 vel), HP alto (80), daño 15
- **Comportamiento:** Perseguir al jugador (`velocity = position.direction_to(player.position) * speed`)
- **Entregable:** Enemigos que persiguen y dañan al gato

### 2.2 — Spawner de enemigos
- Genera enemigos en los bordes de la pantalla
- Incrementa dificultad con el tiempo (más enemigos, más HP)
- Timer configurable para frecuencia de spawn
- **Entregable:** Enemigos aparecen progresivamente

### 2.3 — Sistema de daño
- Hitbox (Area2D) para dar daño
- Hurtbox (Area2D) para recibir daño
- I-frames al recibir daño (0.5s) con parpadeo visual
- Números de daño flotantes (DamageNumber)
- **Entregable:** Se puede dar y recibir daño con feedback visual

### 2.4 — Muerte de enemigos
- Animación/efecto al morir (flash + desaparecer)
- Drop de gema de XP al morir
- **Entregable:** Enemigos mueren y sueltan XP

---

## Fase 3: Armas Automáticas (3-4 días)

### 3.1 — Sistema base de armas
- Las armas disparan automáticamente (core del género)
- Cada arma es una escena independiente (`Node2D` hijo del jugador)
- Propiedades comunes: daño, cooldown, área, nivel (1-8)
- **Entregable:** Framework de armas reutilizable

### 3.2 — Armas del MVP (3-4)

| Arma | Tipo | Mecánica |
|---|---|---|
| **Zarpazo** | Melee circular | Area2D circular que se activa cada X segundos |
| **Bola de pelo** | Proyectil | Dispara hacia el enemigo más cercano |
| **Ronroneo sónico** | AOE expansiva | Onda circular que crece y daña |
| **Ovillo destructor** | Orbital | Ovillos que orbitan al gato |

- Cada arma tiene 4 niveles de mejora en el MVP (se expande a 8 después)
- **Entregable:** 3-4 armas funcionales y divertidas

---

## Fase 4: XP, Level-Up y UI (2-3 días)

### 4.1 — Sistema de experiencia
- Gemas de XP que los enemigos sueltan (atraídas al gato con imán)
- Barra de XP en la parte superior de la pantalla
- Curva de XP: cada nivel requiere más XP
- **Entregable:** Recoger gemas, ver barra llenarse

### 4.2 — Pantalla de level-up
- Al subir de nivel: pausa el juego, muestra 3 opciones aleatorias
- Opciones: nueva arma O mejora de arma existente
- UI con iconos, nombre y descripción breve
- **Entregable:** Selección de mejoras funcional

### 4.3 — HUD
- Barra de HP (forma de pescado si hay arte, rectangular si no)
- Barra de XP
- Timer (cuenta regresiva o progresiva)
- Nivel actual del jugador
- Iconos de armas equipadas
- **Entregable:** HUD mínimo pero funcional

### 4.4 — Pantallas básicas
- Menú principal (Jugar / Salir)
- Pantalla de Game Over (tiempo sobrevivido, enemigos eliminados, botón reintentar)
- Pantalla de pausa
- **Entregable:** Flujo completo de juego

---

## Fase 5: Polish del MVP (1-2 días)

### 5.1 — Reemplazar placeholders con pixel art
- Sprites del gato (idle + walk 4 direcciones)
- Sprites de enemigos (al menos idle + walk)
- Sprites de armas/efectos
- Tiles del mapa
- Elementos de UI

### 5.2 — Efectos de juiciness
- Screen shake al recibir daño
- Flash blanco en enemigos al ser golpeados
- Partículas básicas (muerte, level-up, recoger gemas)
- Sonidos placeholder (se pueden buscar gratis en freesound.org)

### 5.3 — Balance básico
- Testear que una partida dure ~10 minutos
- Ajustar curvas de dificultad y XP
- Verificar que todas las armas se sientan útiles

---

## Cronograma MVP

| Fase | Duración | Acumulado |
|---|---|---|
| Fase 0: Preparación | 1 día | 1 día |
| Fase 1: Movimiento y cámara | 2-3 días | ~4 días |
| Fase 2: Enemigos y combate | 3-4 días | ~8 días |
| Fase 3: Armas automáticas | 3-4 días | ~11 días |
| Fase 4: XP, Level-Up y UI | 2-3 días | ~14 días |
| Fase 5: Polish MVP | 1-2 días | ~16 días |

**Tiempo total MVP: ~2 semanas** de trabajo enfocado.

---

## Post-MVP (Roadmap futuro)

Estas fases se abordan una vez que el MVP sea divertido y estable:

1. **Más contenido:** 2 gatos adicionales, 2-3 armas más, más tipos de enemigos
2. **Evolución de armas:** Sistema de evolución al nivel máximo + item pasivo
3. **Items pasivos:** Cascabel, Collar, Hierba gatera, etc.
4. **Segundo mapa:** Casa abandonada
5. **Meta-progresión:** Monedas persistentes, tienda de mejoras permanentes
6. **Jefes:** Perro Alfa (min 5), El Veterinario (min 20)
7. **Controles mobile:** Joystick virtual, optimización táctil
8. **Optimización:** Object pooling, límite de enemigos, profiling
9. **Audio completo:** Música por mapa, SFX temáticos
10. **Publicación:** Google Play, App Store, itch.io
