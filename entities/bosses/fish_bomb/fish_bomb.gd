extends RigidBody2D

@export var friction: float = 0.99  # Valeur de frottement (proche de 1 pour un fiable ralentissement)
@export var min_speed: float = 10.0  # Vitesse minimale avant l'arrêt

@onready var animated_sprite_2d = $AnimatedSprite2D

var is_exploding = false

# Désactiver la gravité
func _ready() -> void:
	gravity_scale = 0  # Empêche la gravité d'affecter ce RigidBody2D
	contact_monitor = true
	max_contacts_reported = 1

# Fonction appelée lors de la collision avec le joueur
func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		await get_tree().create_timer(0.8).timeout
		
		is_exploding = true
		animated_sprite_2d.play("explode")

# Appliquer des frottements pour réduire progressivement la vitesse
func _physics_process(delta: float) -> void:
	if linear_velocity.length() > min_speed:
		linear_velocity *= friction  # Réduire la vitesse avec le frottement
	else:
		linear_velocity = Vector2.ZERO  # Arrêter complètement si la vitesse est trop basse


func _on_animated_sprite_2d_animation_finished():
	get_parent().remove_child(self)
	queue_free()
