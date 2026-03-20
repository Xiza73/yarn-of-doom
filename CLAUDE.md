# Yarn of Doom — Guía del Proyecto para Claude

## Descripción General
Yarn of Doom es un roguelike bullet-heaven (estilo Vampire Survivors) con temática de gatos.
El jugador controla un gato que sobrevive oleadas de enemigos usando armas automáticas que se
mejoran al subir de nivel. Perspectiva top-down 2D con pixel art retro.

## Stack Tecnológico
- **Motor:** Godot 4.6
- **Lenguaje:** GDScript (NO usar C# ni .NET)
- **Rendering:** Mobile renderer (ya configurado)
- **Resolución base:** 640x360 (escalado a cualquier resolución con `canvas_items`)
- **Tamaño de tile/sprite:** 32x32 píxeles para personajes, 16x16 para tiles

## Estructura del Proyecto

```
res://
├── CLAUDE.md
├── project.godot
├── scenes/              # Escenas (.tscn)
│   ├── player/          # Player, cámara
│   ├── enemies/         # Cada tipo de enemigo
│   ├── weapons/         # Cada arma como escena independiente
│   ├── pickups/         # Gemas XP, items de curación
│   ├── ui/              # HUD, menús, pantallas
│   └── maps/            # Mapas/niveles
├── scripts/             # Scripts (.gd) que no van en scenes/
│   ├── components/      # Scripts reutilizables (hitbox, hurtbox, etc.)
│   ├── resources/       # Custom Resource scripts
│   └── utils/           # Helpers y utilidades
├── resources/           # Archivos .tres (datos, configs)
│   ├── weapon_data/     # Stats de cada arma por nivel
│   ├── enemy_data/      # Stats de cada enemigo
│   └── player_data/     # Stats de cada personaje
├── art/                 # Assets visuales
│   ├── characters/      # Sprites de gatos jugables
│   ├── enemies/         # Sprites de enemigos
│   ├── weapons/         # Sprites/efectos de armas
│   ├── effects/         # Partículas, VFX
│   ├── ui/              # Elementos de interfaz
│   └── tilemap/         # Tiles del mapa
├── audio/
│   ├── sfx/
│   └── music/
└── autoload/            # Singletons (GameManager, etc.)
```

## Convenciones de Código GDScript

### Nomenclatura
- **Archivos/escenas:** `snake_case.gd`, `snake_case.tscn` (ej: `mouse_basic.gd`)
- **Clases:** `PascalCase` con `class_name` (ej: `class_name MouseBasic`)
- **Variables:** `snake_case` (ej: `max_health`, `move_speed`)
- **Constantes:** `UPPER_SNAKE_CASE` (ej: `MAX_LEVEL = 8`)
- **Señales:** `snake_case` en pasado (ej: `signal health_changed`, `signal died`)
- **Funciones:** `snake_case` (ej: `take_damage()`, `apply_knockback()`)
- **Variables privadas:** Prefijo `_` (ej: `var _current_weapon`)
- **Nodos referenciados:** Prefijo descriptivo (ej: `@onready var sprite = $Sprite2D`)

### Estructura de un script típico

```gdscript
class_name EnemyBase
extends CharacterBody2D
## Descripción breve de la clase.

# --- Signals ---
signal died
signal health_changed(new_health: int)

# --- Constants ---
const FLASH_DURATION := 0.1

# --- Exports ---
@export var max_health := 20
@export var move_speed := 80.0
@export var damage := 5

# --- Onready ---
@onready var sprite: Sprite2D = $Sprite2D
@onready var hitbox: Area2D = $Hitbox

# --- Variables ---
var health: int
var _target: Node2D

# --- Godot Callbacks ---
func _ready() -> void:
    health = max_health

func _physics_process(delta: float) -> void:
    _move_toward_target(delta)

# --- Public Methods ---
func take_damage(amount: int) -> void:
    health -= amount
    health_changed.emit(health)
    if health <= 0:
        _die()

# --- Private Methods ---
func _move_toward_target(delta: float) -> void:
    if _target:
        var direction = global_position.direction_to(_target.global_position)
        velocity = direction * move_speed
        move_and_slide()

func _die() -> void:
    died.emit()
    queue_free()
```

### Reglas importantes
1. **Siempre usar type hints** donde sea posible (`var speed: float = 200.0`)
2. **No usar `$` para nodos profundos** — mejor `@onready var` al inicio del script
3. **Signals sobre llamadas directas** — los componentes se comunican vía signals
4. **Un script por responsabilidad** — no poner lógica de UI en scripts de gameplay
5. **Resources para datos** — stats, configuraciones y datos van en `.tres`, no hardcodeados
6. **Grupos para categorías** — usar groups de Godot (ej: grupo "enemies", grupo "pickups")

## Patrones de Diseño del Proyecto

### Componentes reutilizables
Crear scripts genéricos que se adjuntan como nodos hijo:
- `HitboxComponent` — Area2D que da daño
- `HurtboxComponent` — Area2D que recibe daño
- `HealthComponent` — maneja HP, signals de daño/muerte
- `XPPickupComponent` — maneja la atracción magnética de gemas

### Autoloads (Singletons)
- `GameManager` — estado global del juego (tiempo, pausa, puntuación)
- `EventBus` — señales globales para comunicación desacoplada
- `PlayerStats` — stats actuales del jugador (se resetean cada partida)

### Armas como escenas modulares
Cada arma es una escena independiente con su propio script que hereda de `WeaponBase`:
```gdscript
class_name WeaponBase
extends Node2D

@export var weapon_data: WeaponData  # Resource con stats por nivel
var level := 1

func _ready() -> void:
    _start_attack_timer()

func attack() -> void:
    pass  # Override en cada arma

func level_up() -> void:
    level = mini(level + 1, weapon_data.max_level)
```

## Instrucciones para Claude

### Al escribir código
- Escribir GDScript idiomático (no traducir patrones de otros lenguajes)
- Incluir comentarios `##` para docstrings de clase y funciones públicas
- Siempre conectar signals en `_ready()` o via el editor, no en `_process()`
- Preferir `move_and_slide()` sobre manipulación manual de posición para CharacterBody2D
- Usar `delta` siempre para movimiento frame-independent

### Al crear escenas
- Describir la estructura del árbol de nodos como comentario al inicio
- Especificar qué exports se deben configurar en el inspector
- Indicar qué signals se deben conectar manualmente en el editor

### Al resolver problemas
- Consultar la documentación de Godot 4.6 (no mezclar con Godot 3.x)
- Recordar que el usuario es principiante en Godot, explicar conceptos nuevos
- Priorizar soluciones simples y legibles sobre optimizaciones prematuras

## Estado Actual del Proyecto
- **Fase:** 0 (Preparación)
- **Próximo paso:** Crear estructura de carpetas y comenzar Fase 1 (Player)
- **Documentos de referencia:** `docs/plan.md`, `docs/gdd.md`, `docs/art_guide.md`
