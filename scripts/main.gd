extends Node2D

@onready var character: CharacterBody2D = $Character
@onready var camera: Camera2D = $Camera2D
@onready var background: Node2D = $BgAndFloor
@onready var hud: CanvasLayer = $HUD


var sapphire = preload("res://scenes/treasures/sapphire.tscn")
var ruby = preload("res://scenes/treasures/ruby.tscn")
var emerald = preload("res://scenes/treasures/emerald.tscn")
var painting1 = preload("res://scenes/treasures/painting1.tscn")
var painting2 = preload("res://scenes/treasures/painting2.tscn")
var painting3 = preload("res://scenes/treasures/painting3.tscn")
var painting4 = preload("res://scenes/treasures/painting4.tscn")
var painting5 = preload("res://scenes/treasures/painting5.tscn")
var painting6 = preload("res://scenes/treasures/painting6.tscn")
var painting7 = preload("res://scenes/treasures/painting7.tscn")
var painting8 = preload("res://scenes/treasures/painting8.tscn")
var painting9 = preload("res://scenes/treasures/painting9.tscn")

var treasure_types := [sapphire, ruby, emerald, painting1, painting2, painting3, painting4, painting5, painting6, painting7, painting8, painting9]  
var treasures: Array[Area2D]
var last_treasure

const START_POS:= Vector2i(576, 576)
const CAM_START_POS:= Vector2i(576, 1024)

var move_speed: float
const START_MOVE_SPEED: float = 15.0
const MAX_MOVE_SPEED: float = 30.0

var steal_time: float
const START_STEAL_TIME: float = 0.5
const MIN_STEAL_TIME: float = 0.5

var cluster_size: int
const MAX_CLUSTER_SIZE: int = 5

var screen_size: Vector2i

var score: int = 0


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	screen_size = get_window().size
	new_game()
	

func new_game() -> void:
	score = 0 
	cluster_size = 1
	show_score()
	
	
	move_speed = START_MOVE_SPEED
	steal_time = START_STEAL_TIME
	
	character.position = START_POS
	character.velocity = Vector2i(0,0)
	camera.global_position = CAM_START_POS
	background.position = Vector2i(0,0)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:	
	character.position.x += move_speed
	camera.position.x += move_speed
	
	show_score()
	
	generate_treasure()
	
	if camera.position.x - background.position.x > (screen_size.x) * 2.5:
		background.position.x += (2 * screen_size.x)
		
	for treasure in treasures:
		if treasure.position.x < (camera.position.x - screen_size.x):
			remove_treasure(treasure)


func show_score() ->  void:
	hud.get_node("TreasureCount").text ="Loot: " + str(score)

func generate_treasure(): 
	if treasures.is_empty() or last_treasure.position.x + screen_size.x / 2 < camera.position.x :
		
		var treasure_type = treasure_types.pick_random()
				
		for i in range(randi() % cluster_size + 1):
			var treasure = treasure_type.instantiate()
			var treasure_x: int = camera.position.x + screen_size.x + 100 + ((i-1) * 256)
			var treasure_y: int = camera.position.y / 3
			
			last_treasure = treasure
			add_treasure(treasure, treasure_x, treasure_y)
		
func outer_interact(treasure):
	var treasure_sprite: AnimatedSprite2D = treasure.get_node("AnimatedSprite2D")
	
	return func interact_treasure(body):
		if (body == character):
			var character_sprite: AnimatedSprite2D = body.get_node("AnimatedSprite2D")
			character_sprite.animation = "stealing"
			
			var current_move_speed = move_speed
			move_speed = 0
			
			await get_tree().create_timer(steal_time).timeout
			
			character_sprite.animation = "running"
			move_speed = current_move_speed
			treasure_sprite.animation = "disappear"
			score += 1
			


func add_treasure(treasure, x, y):
	treasure.position = Vector2i(x, y)
	
	var treasure_interaction = outer_interact(treasure)
	
	treasure.body_entered.connect(treasure_interaction)
	add_child(treasure)
	treasures.append(treasure)
	
func remove_treasure(treasure):
	treasure.queue_free()
	treasures.erase(treasure)

func adjust_cluster_size(level: int):
	if level <= MAX_CLUSTER_SIZE:
		cluster_size = level
	else:
		cluster_size = MAX_CLUSTER_SIZE
	
	
