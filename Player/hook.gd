extends Node2D

var hooking = false
var DashVelocity = 0.0
var dash : float = 166
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_area_2d_area_entered(area: Area2D) -> void:
	if hooking == false : return
	
	if area.Attacking : 
		stop_hooking(30)
		$"../Creat_sound/Counted".play()

func stop_hooking(steam):
		hooking = false
		$"..".hook = false
		$"..".CurrentHookLenght = 0 
		$".".visible = false 
		$".".global_position = $"..".global_position
		$"..".steam += steam 
		$"../Stats/CanvasLayer/TextureRect/ProgressBar".value = $"..".steam
		$"..".check_for_stuned()

func _on_area_2d_body_entered(body: Node2D) -> void:
	if hooking == false : return 
	
	
	
	
	if body is CharacterBody2D:
		var tween = create_tween()
		var target  =  $"..".global_position
		body.Stuned = true 
		
		if $"../Icon".flip_h : 
			target.x = target.x - 30
		else :
			target.x = target.x + 30
		
		tween.set_ease(Tween.EASE_OUT)
		tween.tween_property(body,"global_position",target , 0.5)
		$"../Creat_sound/Slash".play()
		
		stop_hooking(0)
		
		await  get_tree().create_timer(2)
		body.Stuned = false
		
