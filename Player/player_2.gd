extends CharacterBody2D

# guys why is every one buging me about "ressources" what the hell even is that 
var attacking = false 
var CanAttack = true
var CanDash = true 
var speed = 100.0
const JUMP_VELOCITY = -200.0
var  gravity : float = 4
const  MAX_GRAVITY : float = 7
var dead : bool = false
var dash : float = 166
var tween 
var DashVelocity = 0.0  
var ReadToLower = false
var Stuned = false 
var dashing = false



@export var DashCharge : int  = 2 


@onready var progress_bar: ProgressBar = $Stats/CanvasLayer/ProgressBar
@onready var jump_buffer_timer: Timer = $JumpBufferTimer
@onready var GearParent: HBoxContainer = $Stats/Health/HBoxContainer
@onready var lowering_steam: Timer = $LoweringSteam
@onready var betwen_attack_cooldown: Timer = $AttackingCooldown/BetwenAttackCooldown



@export var steam = 0 
var GearList : Array[TextureRect]
@export var health = 5 


func _ready() -> void: 
	for child in GearParent.get_children():
		GearList.append(child)

func take_damage(): 
	if health > 0: 
		health -= 1 
		update_gear_list()
	if health == 0 or health < 0 : 
		death()

func death():
	dead = true 
	print("im dead")

func update_gear_list(): 
	for i in  range(GearList.size()): 
		GearList[i].visible = i < health


func dash_function(): 
	
	if CanDash == false : return
	
	
	if DashCharge > 0 : 
		steam += 5
		progress_bar.value = steam
		
		DashCharge -= 1
		start_steam_colwdown()
		$DashRecharg.start()
		
		if tween : 
			tween.stop()
	
		DashVelocity = dash
		tween = create_tween()
		tween.tween_property(self,"DashVelocity",0,0.2).set_ease(Tween.EASE_OUT)




func _physics_process(delta: float) -> void:
	if dead : return 
	
	if Stuned == true : 
		
		# if stunedd it just make the gravity works 
		if is_on_floor():
			gravity = lerp(gravity,12.0 , 12.0 * delta)
		else: 
			gravity = lerp(gravity, MAX_GRAVITY,12.0 * delta) 
		
		velocity.y += gravity
		move_and_slide()
		return
	
	
	
	if steam > 0 and ReadToLower == true : 
		steam -=  0.1
		progress_bar.value = steam
	
	
	if Input.is_action_just_pressed("F2") :
		attack()
	
	
	if Input.is_action_just_pressed("G2"):
		dash_function()
	
	
	#calculate gravity 
	if is_on_floor():
		gravity = lerp(gravity,12.0 , 12.0 * delta)
	else: 
		gravity = lerp(gravity, MAX_GRAVITY,12.0 * delta) 
	
	# Handle jump.
	if Input.is_action_just_pressed("z2") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	elif Input.is_action_just_pressed("z2"):
		$JumpBufferTimer.start()
	
	# add the jump when using the jump buffer also turn the player around 
	if is_on_floor() and jump_buffer_timer.time_left > 0 : 
		velocity.y = JUMP_VELOCITY
	if Input.is_action_pressed("D2"):
		velocity.x = speed 
		$Icon.flip_h = false
		$Melee.scale.x = 1
		
	elif  Input.is_action_pressed("Q2"):
		velocity.x = -speed 
		$Icon.flip_h = true
		$Melee.scale.x = -1
		
		DashVelocity = -DashVelocity
	else  : 
		velocity.x = 0 
	
	velocity.y += gravity
	# im pretty sure i shoud add a variable to do that but oh well it works 
	if $Icon.flip_h == true : 
		velocity.x -= DashVelocity
	else :
		velocity.x += DashVelocity
	
	move_and_slide()


func _on_dash_recharg_timeout() -> void:
	DashCharge += 1 
	if DashCharge < 2: 
		$DashRecharg.start()


func _on_progress_bar_value_changed(value: float) -> void:
	if value > 0 : 
		$LoweringSteam.start()


func start_steam_colwdown():
	$LoweringSteam.start()
	ReadToLower = false


func _on_lowering_steam_timeout() -> void:
	ReadToLower = true



func attack():
	if CanAttack == false : return
	
	if attacking == false:
		attacking = true

		
		CanDash = false
		speed = speed /2 
		$AttackingCooldown.start()
		await $AttackingCooldown.timeout
		$Melee.Attacking = true 
		# me when magic numbers :
		await  get_tree().create_timer(0.25).timeout
		
		speed = speed * 2 
		attacking = false
		$Melee.Attacking = false  
		
		CanAttack = false
		CanDash = true
		betwen_attack_cooldown.start()
		await betwen_attack_cooldown.timeout
		CanAttack = true
		
		
