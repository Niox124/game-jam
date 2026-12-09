extends Area2D

var Attacking = false 


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	if Attacking == true: 
		
		if get_overlapping_bodies() : 
			for i  in  get_overlapping_bodies() :
				if i == $".." : return
				
				
				if i.has_method("take_damage"):
					i.take_damage()
				Attacking = false
		else: 
			if get_overlapping_areas():
			
				for i  in  get_overlapping_areas():
					print(i)
					if i.Attacking == true :
						
						
						
						Attacking = false
