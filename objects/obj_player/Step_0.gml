if (disable_controls > 0) {
	disable_controls--;
	get_empty_input();
	input_buffer_jump = 0;
} else {
	get_input();
}

if !audio_is_playing(sfx_coin)
	global.coinpitch = 1;

if global.score >= (global.livescheck * 1000)
{
	global.livescheck ++
	global.lives++
	if !audio_is_playing(mus_1upjingle)
		audio_play_sound(mus_1upjingle, 1, 0, global.mus_vol, 0);
}

if !global.fly
{
	if grounded
		coyote = 6
	else if coyote
		coyote--
}
else
	coyote = 6

if (turnspeedup>0) turnspeedup--

if input_buffer_jump
	input_buffer_jump--

if key_jump2
	input_buffer_jump = 8

invince = false

if (room == titlescreen) || (room == gameover) || (room == levelselect)
{
	if audio_is_playing(walksnd)
	{
		audio_stop_sound(walksnd)
		walksnd = -4
	}
	if audio_is_playing(slidesnd)
	{
		audio_stop_sound(slidesnd)
		slidesnd = -4
	}
	grav = 0
	hsp = 0
	vsp = 0
}
else if (string_pos("Cutscene", room_get_name(room)) != 0)
{
	image_alpha = 1
	grav = 0.5
	scr_smiley_cutscene()
}
else
{
	image_alpha = 1
	grav = 0.5

	image_speed = 1/6
	if instance_exists(obj_bossdialogue) || state == states.dlg
	{
		grav = 0.6
		scr_smiley_dlg()
		state = states.dlg	
		if !instance_exists(obj_bossdialogue)
			state = states.normal
	}
	if oneup
	{
		grav = 0.6
		looksie = 0;
		state = states.oneup
		scr_smiley_1up()
	}
	else if win
	{
		grav = 0.6
		looksie = 0;
		state = states.win
		scr_smiley_win()
	}
	else if dead
	{
		grav = 0
		looksie = 0;
		state = states.dead
		scr_smiley_dead()
	}
	
	if (wall == 0) || (state == states.caramel)
	{
		walltime = 0
	
		if audio_is_playing(slidesnd)
		{
			audio_stop_sound(slidesnd)
			slidesnd = -4
		}
	}

	if !grounded || (state == states.crouch)
	{
		if audio_is_playing(walksnd)
		{
			audio_stop_sound(walksnd)
			walksnd = -4
		}
	}

	if (grounded && ((vsp >= 0 && !flip) || (vsp <= 0 && flip))) || (wall != 0)
	{
		falltime = 0;
		bouncetime = 0;
	}
	
	switch state
	{
		case states.noclip:
			move = key_right - key_left
			moveV = key_down - key_up
			hsp = move * 6
			vsp = moveV * 6
			coyote = 6
		break;
		case states.normal:
			if (wall != 0)
			{
				scr_smiley_wall()
			}
			else if grounded
			{
				scr_smiley_grounded()
			}
			else
			{
				scr_smiley_air()
			}
		break;
		case states.crouch:
			scr_smiley_crouch()	
		break;
		case states.caramel:
			scr_smiley_caramel()	
		break;
	}

	

	if (coyote || (wall != 0)) && (input_buffer_jump) && (walltime != 30) && !(state == states.dlg) && !(state == states.crouch) && !win && !oneup && !dead
	{
		sound_play_3d(sfx_jump, x, y, random_range(0.85, 1.15))
		if audio_is_playing(sfx_land)
			audio_stop_sound(sfx_land)
		coyote = 0
		input_buffer_jump = 0;
		vsp = jumpspd * (flip ? -1 : 1)
		jumpstop = 0
		sprite_index = jumpspr
		image_index = 0
		if (wall != 0)
		{
			bouncetime = 30;
			wall = 0
			hsp = xscale * walljumpspd
		}
		if state == states.noclip
			state = states.normal
	}	
}
var _g = grounded

mask_index = (state == states.crouch) ? (flip ? spr_small_mask_1 : spr_small_mask) : spr_smiley_mask
if flip
	grav *= -1
if state != states.noclip
	scr_collision()
else
{
	x += hsp
	y += vsp
}
prevGrounded = _g