extends CharacterBody2D

# call me rat shot the way i be using state machine 
const BASESPEED = 100.0
const BASEJUMP = -200.0

var attacking = false 
var CanAttack = true
var CanDash = true 
var speed = 100.0
var JUMP_VELOCITY = -200.0
var  gravity : float = 4
const  MAX_GRAVITY : float = 7
var dead : bool = false
var dash : float = 166
var tween 
var DashVelocity = 0.0  
var ReadToLower = false
var Stuned = false 
var hook = false
var MaxHookLenght : float = 200 
var CurrentHookLenght: float = 0 
var dashing = false
var dash_time = 0.2
var mutl = 1 

@export var DashCharge : int  = 2 


@onready var progress_bar: TextureProgressBar = $Stats/CanvasLayer/TextureRect/ProgressBar
@onready var jump_buffer_timer: Timer = $JumpBufferTimer
@onready var GearParent: HBoxContainer = $Stats/Health/HBoxContainer
@onready var lowering_steam: Timer = $LoweringSteam
@onready var betwen_attack_cooldown: Timer = $AttackingCooldown/BetwenAttackCooldown



@export var steam = 0 
var GearList : Array[TextureRect]
@export var health = 5 


func _ready() -> void: 
	$Icon.play("default")
	for child in GearParent.get_children():
		GearList.append(child)

func take_damage(): 
	if health > 0: 
		health -= 1 
		update_gear_list()
	if health == 0 or health < 0 : 
		death()
		await  get_tree().create_timer(2).timeout
		get_tree().change_scene_to_file("res://GameManager/main_menu.tscn")
		

func death():
	dead = true 

func update_gear_list(): 
	for i in  range(GearList.size()): 
		GearList[i].visible = i < health


func dash_function(): 
	
	if CanDash == false : return
	
	
	if DashCharge > 0 : 
		steam += 5
		progress_bar.value = steam
		check_for_stuned()
		
		$Creat_sound/Dash.play()
		
		DashCharge -= 1
		start_steam_colwdown()
		$DashRecharg.start()
		
		if tween : 
			tween.stop()
	
		DashVelocity = dash
		tween = create_tween()
		tween.tween_property(self,"DashVelocity",0,dash_time).set_ease(Tween.EASE_OUT)

func check_timer():
	if $StunTimer.time_left > 0 :
		return true 


func _physics_process(delta: float) -> void:
	if dead : return 
	
	
	
	if is_on_floor():
		gravity = lerp(gravity,12.0 , 12.0 * delta)
	else: 
		gravity = lerp(gravity, MAX_GRAVITY,12.0 * delta) 
	
	if Stuned == true : 
		velocity.y += gravity
		velocity.x = 0 
		move_and_slide()
		
		if check_timer() == true :
			$StunTimer.start()
		
		return
	
	
	
	if steam > 0 and ReadToLower == true : 
		steam -=  0.1
		progress_bar.value = steam
		speed = BASESPEED
		JUMP_VELOCITY = BASEJUMP
		mutl = 1 
	
	
	
	
	if Input.is_action_just_pressed("A1"):
		double_attacks()
	
	
	
	if Input.is_action_just_pressed("Hook1"):
		use_hook()
	
	
	if Input.is_action_just_pressed("F1") :
		attack()
	
	
	if Input.is_action_just_pressed("G1"):
		dash_function()
	
	
	
	if hook == true:
		if $Icon.flip_h == false : 
			$Hook.global_position.x += 3
			CurrentHookLenght += 3 
			$Hook/Sprite.flip_v = true 
		else :
			$Hook/Sprite.flip_v = false
			$Hook.global_position.x -= 3
			CurrentHookLenght += 3 
		$Hook.hooking = true
		if Input.is_action_pressed("Down1"):
			$Hook.global_position.y += 0.3
		
		if Input.is_action_pressed("z1"):
			$Hook.global_position.y -= 0.3
		
		if  CurrentHookLenght > MaxHookLenght:
			hook = false
			$Hook.global_position = $".".global_position
			$Hook.visible = false
			CurrentHookLenght = 0 
			$Hook.hooking = false
			$Creat_sound/Bonk.play()
		
		
		return
	
	
	
	#calculate gravity 
	if is_on_floor():
		gravity = lerp(gravity,12.0 , 12.0 * delta)
	else: 
		gravity = lerp(gravity, MAX_GRAVITY,12.0 * delta) 
	
	# Handle jump.
	if Input.is_action_just_pressed("z1") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	elif Input.is_action_just_pressed("z1"):
		$JumpBufferTimer.start()
	
	
	
	# add the jump when using the jump buffer also turn the player around 
	if is_on_floor() and jump_buffer_timer.time_left > 0 : 
		velocity.y = JUMP_VELOCITY
	if Input.is_action_pressed("D1"):
		velocity.x = speed 
		$Icon.flip_h = false
		$Melee.scale.x = 1
		$sword.flip_h = false
		$sword.position.x = 50 
		
	elif  Input.is_action_pressed("Q1"):
		velocity.x = -speed 
		$Melee.scale.x = -1
		
		if  $Icon.flip_h == false:
			$Icon.flip_h = true
			$sword.flip_h = true
			$sword.position.x = -50 
			
		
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

# no longer double 
func double_attacks():
	if dashing == true: return
	steam += 50
	progress_bar.value = steam
	check_for_stuned()
	
	dashing = true
	var OldSpeed = speed
	speed = 0 
	dash = 1000
	dash_time = 1
	CanDash = true
	$Creat_sound/Charge.play()
	
	await get_tree().create_timer(1.5).timeout
	if Stuned == false:
		dash_function()
		$Melee.Attacking = true
		speed = OldSpeed
		dash = 166 
		dash_time = 0.2
		dashing = false
	else: 
		speed = OldSpeed
		dash = 166 
		dash_time = 0.2
	await  get_tree().create_timer(5).timeout
	if dashing == true :
		dashing = false
		$Melee.Attacking = false
	



func _on_dash_recharg_timeout() -> void:
	DashCharge += 1 
	if DashCharge < 2: 
		$DashRecharg.start()


func _on_progress_bar_value_changed(value: float) -> void:
	check_for_stuned()
	if value > 0 : 
		$LoweringSteam.start()



func start_steam_colwdown():
	$LoweringSteam.start()
	ReadToLower = false


func _on_lowering_steam_timeout() -> void:
	ReadToLower = true
	speed = BASESPEED
	JUMP_VELOCITY = BASEJUMP
	

func use_hook():
	if hook == false :
		
		steam += 30 
		progress_bar.value = steam
		hook = true 
		$Hook.visible = true 


func check_for_stuned():
	if steam > 150 : 
		
		Stuned = true
		await  get_tree().create_timer(5).timeout
		Stuned = false
	
	if steam > 100 : 
		speed = speed * (steam * 0.01)
		JUMP_VELOCITY = JUMP_VELOCITY - (steam * 0.1)
		mutl += (steam * 0.01)


func attack():
	if CanAttack == false : return
	
	if attacking == false:
		attacking = true
		
		
		
		
		CanDash = false
		speed = speed /2 
		
		$sword.play("default")
		$Creat_sound/BasicAttackmp3.play()
		$AttackingCooldown.start()
		await $AttackingCooldown.timeout
		$Melee.Attacking = true 
		
		await  get_tree().create_timer(0.1).timeout
		
		speed = speed * 2 
		attacking = false
		$Melee.Attacking = false  
		
		CanAttack = false
		CanDash = true
		betwen_attack_cooldown.start()
		await betwen_attack_cooldown.timeout
		CanAttack = true
		$sword.play("new_animation")


func _on_stun_timer_timeout() -> void:
	if steam >= 150:
		Stuned = false 
