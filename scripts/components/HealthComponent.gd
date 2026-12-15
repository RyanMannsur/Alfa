class_name HealthComponent
extends Node
## Componente reutilizável de vida, dano e invulnerabilidade temporária.

signal health_changed(current: int, max_health: int)
signal damaged(amount: int)
signal died

@export var max_health: int = 3
@export var invulnerability_time: float = 0.6
@export var infinite_health: bool = false

var current_health: int
var _invulnerable: bool = false
var _invuln_timer: float = 0.0


func _ready() -> void:
	current_health = max_health
	health_changed.emit(current_health, max_health)


func _process(delta: float) -> void:
	if _invulnerable:
		_invuln_timer -= delta
		if _invuln_timer <= 0.0:
			_invulnerable = false


func is_dead() -> bool:
	return current_health <= 0


func is_invulnerable() -> bool:
	return _invulnerable


func take_damage(amount: int, ignore_invulnerability: bool = false) -> bool:
	## Aplica dano se a entidade estiver viva e vulnerável. Retorna true se aplicou dano.
	if amount <= 0 or is_dead():
		return false
	if _invulnerable and not ignore_invulnerability:
		return false

	if infinite_health:
		if invulnerability_time > 0.0:
			_invulnerable = true
			_invuln_timer = invulnerability_time
		damaged.emit(0)
		return true

	current_health = maxi(0, current_health - amount)
	if invulnerability_time > 0.0 and current_health > 0:
		_invulnerable = true
		_invuln_timer = invulnerability_time

	damaged.emit(amount)
	health_changed.emit(current_health, max_health)

	if current_health == 0:
		died.emit()

	return true


func heal(amount: int) -> void:
	## Recupera vida até o máximo. Não faz nada se a entidade já estiver morta ou cheia.
	if amount <= 0 or is_dead():
		return
	var next_health: int = mini(max_health, current_health + amount)
	if next_health == current_health:
		return
	current_health = next_health
	health_changed.emit(current_health, max_health)


func kill() -> void:
	## Mata a entidade imediatamente (ex.: queda em abismo).
	if is_dead():
		return
	current_health = 0
	_invulnerable = false
	health_changed.emit(current_health, max_health)
	died.emit()


func reset_health() -> void:
	current_health = max_health
	_invulnerable = false
	_invuln_timer = 0.0
	health_changed.emit(current_health, max_health)
