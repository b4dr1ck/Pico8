pico-8 cartridge // http://www.pico-8.com
version 43
__lua__

function _init()
 init_player()
 init_fish()
	init_particles()
 init_map()
 init_rod()
 init_hud()
end

function _update60()
 update_map()
 update_fish()
 update_hud()
 update_player()
 update_rod()
 update_particles()
end

function _draw()
 cls()
 draw_map()
 draw_particles()
 draw_fish()
 draw_player()
 draw_rod()
 draw_particles_foreground()
 drap_map_foreground()
 draw_hud()
end

-->8
-- player

function init_player()
 mapw=256
 maph=128
 day=1
 player={
  img=2,
  flipimg=false,
  x=64,
  y=64,
  oldx=0,
  oldy=0,
  w=8,
  h=8,
  charging=false,
  chargepower=0,
  chargespeed=0.01,
  state="idle",
  speed=1,
  fishfight=false,
 }
 
 items={
  money=100,
  bait={
	  {img=48,name="worms",cost=1,cat="bait",amount=1},
  },
  hook={
	  {img=32,name="small",cost=1,cat="hook"},
  },
  rod={
   {img=16,name="woody ralph",min_dist=12,max_dist=32,spd=0.1,col=4,cost=1,cat="rod"},
  },
  shop={
	  {img=32,name="small",cost=1,cat="hook"},
	  {img=33,name="medium",cost=1,cat="hook"},
	  {img=34,name="large",cost=1,cat="hook"},
   {img=16,name="woody ralph",min_dist=12,max_dist=32,spd=0.1,col=4,cost=1,cat="rod"},
   {img=17,name="carbon guy",min_dist=14,max_dist=48,spd=0.25,col=13,cost=1,cat="rod"},
   {img=18,name="red stiff",min_dist=16,max_dist=64,spd=0.5,col=8,cost=1,cat="rod"},
   {img=19,name="special one",min_dist=18,max_dist=96,spd=1,col=3,cost=1,cat="rod"},
	  {img=48,name="worms",cost=0,cat="bait",amount=1},
	  {img=49,name="maggots",cost=1,cat="bait",amount=1},
	  {img=50,name="bread",cost=1,cat="bait",amount=1},
	  {img=51,name="corn",cost=1,cat="bait",amount=1},
	  {img=52,name="locust",cost=1,cat="bait",amount=1},
	  {img=53,name="beetle",cost=1,cat="bait",amount=1},
	  {img=24,name="sonar",cost=1,cat="tool"},
	  {img=25,name="catcher",cost=1,cat="tool"},
	  {img=26,name="bigger bucket",cost=1,cat="tool"},
	  {img=27,name="lobster trap",cost=1,cat="tool"},
	  {img=28,name="beeper",cost=1,cat="tool"},
  },
  tool={},
  active_bait=1,
  active_hook=1,
  active_rod=1,
  active_tool=1,
  active_fish=1,
  active_shop=1,
  fish={},
  fish_max=5,--depends on bucket
 }
 
 boat={
  active=true,
  flipimg=false,
  img=6,
 } 
end

function update_player()
 --* player movement
 
 --** capture input
 local dx, dy = 0, 0
 if btn(⬅️) then dx -= 1 end
 if btn(➡️) then dx += 1 end
 if btn(⬆️) then dy -= 1 end
 if btn(⬇️) then dy += 1 end

 --** move on x/y-axis
 if not aim_cursor.active and
    not bobber.active and
    not player.charging and
    not fishing_options.active
 then
  player.state="move"
  if dx != 0 then
    player.oldx = player.x
  	 player.x += dx * player.speed
  	 player.x = mid(0,player.x,248)
  	 if tile_collision(player.x,player.y,0,0) then
					player.x=player.oldx  	 
  	 end
		elseif dy != 0 then
		  player.oldy = player.y
 		 player.y += dy * player.speed
  	 player.y = mid(0,player.y,120)
  	 if tile_collision(player.x,player.y,0,0) then
					player.y=player.oldy  	 
  	 end
		end
 end
 
 --** idle state
 if dx == 0 and dy == 0 then
  player.state="idle"
 end
 
 --** player animations
 if not aim_cursor.active and
			 not fishing_options.active and
			 not bobber.active and
			 not player.charging
 then
  set_player_direction(dx,dy)
 end
 
 --** move aim cursor
 if aim_cursor.active then
  aim_cursor.x += dx * aim_cursor.speed
	 aim_cursor.y += dy * aim_cursor.speed

  --*** player looks to the cursor
  local aim_dx = aim_cursor.x - player.x
  local aim_dy = aim_cursor.y - player.y
  if abs(aim_dx) > abs(aim_dy) then
   set_player_direction(sgn(aim_dx),0)
  elseif aim_dy != 0 then
   set_player_direction(0,sgn(aim_dy))
  elseif aim_dx != 0 then
   set_player_direction(sgn(aim_dx),0)
  end
 end
 
 --* charging 
 --** activate charging on input
 if btnp(❎) and
 			aim_cursor.active and
 			not bobber.active and
 			not player.charging
 then
  aim_cursor.active = false
  player.charging = true
  player.chargepower = 0
 end
 
 --** load charging power
 if player.charging then
  --*** on button ❎ press
  if btn(❎) then
   player.chargepower = min(1,player.chargepower + player.chargespeed)
  --*** on release
  else 
   player.charging = false
     
   local angle = atan2(aim_cursor.x - player.x, aim_cursor.y - player.y)
   local dist = items.rod[items.active_rod].min_dist + ( items.rod[items.active_rod].max_dist -  items.rod[items.active_rod].min_dist) * player.chargepower
   local target_x = player.x + cos(angle) * dist     
   local target_y = player.y + sin(angle) * dist     
   
   --** set bobber
	  cast(player.x, player.y, target_x, target_y)
  end
 end
 
 --* fish handling
 --** fish bites
 if bobber.state == "idle" then
  for f in all(fishes) do
   --*** check position
   if flr(f.x/8) == flr(bobber.x/8) and
      flr(f.y/8) == flr(bobber.y/8)
   then
    --*** check bait and hook
    if #items.bait > 0 then
	    if has_value(f.baits,items.bait[items.active_bait].img) and
	       has_value(f.hooks,items.hook[items.active_hook].img) 
	    then
		    f.timetobite[1]-=1
		    if f.timetobite[1] == 0 then
		     bobber.fish = f
		     f.timetobite[1]=f.timetobite[2]
		    end
		   end
		  end
   end
  end
 end
 
 --** player reaction
 if bobber.fish and
			 not player.fishfight
 then
	 bobber.fish.moveduration[1]-=1
	 --*** reset if to slow
	 if bobber.fish.moveduration[1] == 0 then
   reset_boober(bobber.fish)
	 end
	 
	 ---*** start fight on button press
  if btnp(❎) then
   player.fishfight=true
		 bobber.fish.moveduration[1]=bobber.fish.moveduration[2]
  end
 end
 
 --** the fight
 if player.fishfight then
  local fish=bobber.fish
  local fishdx=fish.movepattern[fish.moveindex][1]
  local fishdy=fish.movepattern[fish.moveindex][2]

  --*** player looks to the fish
  local playerdx = fish.x - player.x
  local playerdy = fish.y - player.y
  if abs(playerdx) > abs(playerdy) then
   set_player_direction(sgn(playerdx),0)
  elseif playerdy != 0 then
   set_player_direction(0,sgn(playerdy))
  elseif playerdx != 0 then
   set_player_direction(sgn(playerdx),0)
  end

  --*** handle stamina and cooldown
  fish.stamina[1]-=1
  if fish.stamina[1] <= 0 then
	  fishdx=0
	  fishdy=0
	  fish.stamina[1]=0
	  fish.cooldown[1]-=1
	  
	  -- *** pull the line
			if btn(❎) then
			 local playerangle=atan2(player.x-bobber.x,player.y-bobber.y)
			 local dist=flr(sqrt((player.x-bobber.x)^2+(player.y-bobber.y)^2))
				bobber.x+=cos(playerangle)*items.rod[items.active_rod].spd
				bobber.y+=sin(playerangle)*items.rod[items.active_rod].spd
				fish.x=bobber.x
				fish.y=bobber.y
				-- **** got the fish!!!
				if (dist <= items.rod[items.active_rod].min_dist/2) then
				 add(items.fish,fish)
			  bobber.active = false
				 bobber.state=""
				 del(fishes,fish)
			  bobber.fish=nil
			  player.fishfight=false
			  items.money += fish.money
			  new_fish_menu.active=true
			  new_fish_menu.fish = fish
				end
 		end
	  
	  if fish.cooldown[1] == 0 then
	  	 fish.cooldown[1] = fish.cooldown[2]
	  	 fish.stamina[1] = fish.stamina[2]
	  	 fish.moveduration[1] = fish.moveduration[2]
	  end
  else 	  
	  --*** handle moveduration 
	  fish.moveduration[1]-=1

	  if fish.moveduration[1] == 0 then
		  reset_boober(fish)
	  end 
	  
		 --*** fish movement and fight-minigame
		 local dx, dy = 0, 0
		 if btnp(⬅️) then dx -= 1 end
		 if btnp(➡️) then dx += 1 end
		 if btnp(⬆️) then dy -= 1 end
		 if btnp(⬇️) then dy += 1 end
		 
		 if dx != 0 or dy != 0 then
		  if dx == fishdx and
		     dy == fishdy
		  then
			  fish.moveindex+=1
			  fish.moveduration[1]=fish.moveduration[2]
			 else
			  reset_boober(fish)
		  end
		 end
		 
		 --*** update fish and bobber position
		 fish.x+=fishdx*fish.spd
		 fish.y+=fishdy*fish.spd
		 bobber.x+=fishdx*fish.spd
		 bobber.y+=fishdy*fish.spd
  end
  
  --*** restart movementpattern
  if fish.moveindex > #fish.movepattern then
	  fish.moveindex=1
  end
 
 end
end


function draw_player()
	--* player
	local sine_y=player.y + sin(time()*1.0) * 2 
	
	--** shadow
	--*** boat and player
	local sprboatx,sprboaty = get_spr_ind(boat.img)
	local sprplayerx,sprplayery = get_spr_ind(player.img)
	pal(color_new(1))
 sspr(sprboatx,sprboaty,8,8,player.x,sine_y+4,8,8,player.flipimg,false)
 sspr(sprplayerx,sprplayery,8,8,player.x,sine_y+8,8,8,player.flipimg,true)
 pal()
 --*** rod
 if aim_cursor.active or bobber.active then
	 line(player.x+rod.xoffset,sine_y+4,player.x+rod.xoffset,sine_y+18,1)
 end
  
	--** boat sprite
	spr(boat.img,player.x,sine_y+2,1,1,boat.flipimg)
	
	--** player sprite
	spr(player.img,player.x,sine_y,1,1,player.flipimg)

 --** rod sprite
 if aim_cursor.active or 
 			bobber.active or
 			player.charging
 then
  local rodcol=items.rod[items.active_rod].col
  if player.charging then
	  line(player.x+rod.xoffset+rod.chargexoffset,sine_y-4+rod.chargeyoffset,player.x+rod.xoffset,sine_y+4,rodcol)	
  else
	  line(player.x+rod.xoffset,sine_y-4,player.x+rod.xoffset,sine_y+4,rodcol)
  end 
 end

	--* charging bar
	if player.charging then
	 local bar_w = 14
  local bx = player.x+4 - bar_w / 2
  local by = player.y - 11
  local col = 11
  
  if player.chargepower > 0.85 then
   col = 8
  elseif player.chargepower > 0.5 then
   col = 10
  end
  
  rectfill(bx - 1, by - 1, bx + bar_w + 1, by + 3, 0)
  rectfill(bx, by, bx + bar_w, by + 2, 1)
  rectfill(bx, by, bx + bar_w * player.chargepower, by + 2, col)
	end
end

----------------------------------

--* set player direction
function set_player_direction(dx,dy)
 if dx > 0 then
  player.img=4
  boat.img=5
  player.flipimg=false
  boat.flipimg=false
  rod.xoffset=7
  rod.chargexoffset=-4
  rod.chargeyoffset=0
 elseif dx < 0 then
  player.img=4
  boat.img=5
  player.flipimg=true
  boat.flipimg=true
  rod.xoffset=0
  rod.chargexoffset=4
  rod.chargeyoffset=0
 elseif dy > 0 then
  player.img=2
  boat.img=6
  player.flipimg=false
  boat.flipimg=false
  rod.xoffset=0
  rod.chargexoffset=0
  rod.chargeyoffset=4
 elseif dy < 0 then
  player.img=3
  boat.img=7
  player.flipimg=false
  boat.flipimg=false
  rod.xoffset=7
  rod.chargexoffset=0
  rod.chargeyoffset=4
 end
end

--* reset bobber
function reset_boober(fish)
	bobber.active = false
	bobber.state=""
	bobber.fish=nil
	player.fishfight=false
	
	if fish then
		fish.moveduration[1]=fish.moveduration[2]
	 --*** lose your bait
	 local bait=items.bait[items.active_bait]
	 bait.amount-=1
	 if bait.amount <= 0 then
	  del(items.bait,bait)
	 end
	 
	 info_box.title="fish gone!"
	 info_box.text1="you've lost the fish"
	 info_box.text2="and your bait too..."
	 info_box.active=true
	end
end

--* cast
--** set the bobber for the casting
function cast(x1, y1, x2, y2)
 bobber.active = true
 bobber.timer = 0
 bobber.x1 = x1
 bobber.y1 = y1
 bobber.x2 = x2
 bobber.y2 = y2

 local dx = x2 - x1
 local dy = y2 - y1
 local dist = sqrt(dx * dx + dy * dy)
 
 bobber.height = mid(8, dist * 0.45, 35)
end

-->8
-- fishing rod

function init_rod()
 rod={
  xoffset=0,
  chargexoffset=0,
  chargeyoffset=0,
 }
 
 bobber={
  col=8,
  active=false,
  x=0,y=0,z=0,x1=0,y1=0,x2=0,y2=0,
	 timer=0,
	 state="",
	 speed=0.025,
	 height=20,
	 fish=nil,
  blinktimer=0,
	}
	-- flags
	spawn_waterring=true
end

function update_rod()
 --* bobber
 if bobber.active then
  bobber.timer += bobber.speed
  if bobber.timer >= 1 then
   bobber.timer = 1
  end
  
  bobber.state="throw"
  
  if not player.fishfight then
	  --** set x/y/z coordinates
	  bobber.x = bobber.x1 + (bobber.x2 - bobber.x1) * bobber.timer
	  bobber.y = bobber.y1 + (bobber.y2 - bobber.y1) * bobber.timer
	  bobber.z = -sin(bobber.timer * 0.5) * bobber.height
  end
  
  --** reaches end
  if bobber.x == bobber.x2 and
     bobber.y == bobber.y2 
  then
	  --*** reset on collision
	  if tile_collision(bobber.x,bobber.y,0,0) then
		  bobber.active = false
			 bobber.state=""   
	  else
	   bobber.state="idle"
	   if spawn_waterring then
		   add(water_rings,new_ring(bobber.x,bobber.y,2,0.1,120))
		   spawn_waterring=false
		  end
		 end
  end 
 end
   
 --** reset bobber
 if btnp(🅾️) and 
 			bobber.active and
 			not player.fishfight
 then
		reset_boober()
	 spawn_waterring=true
 end
end


function draw_rod()
 --* bobber
 if bobber.active then
  local h_factor = -sin(bobber.timer * 0.5)
  local bobber_r = 2 + h_factor * 2
  
  --** shadow
  local shadow_r = max(0.5, 2.5 - h_factor * 2)
  if bobber.state == "throw" then	  
	  circfill(bobber.x, bobber.y, shadow_r, 1)
  end
  
  --** fishing line
  local sag = 0
 	local player_sine_y=player.y + sin(time()*1.0) * 2 
  if bobber.state == "idle" then
   sag = 8 + sin(time() * 0.5) * 1
  end
  --*** when fish bites - line tension
  if bobber.fish then
   sag=0
  end
  
  --*** shadow
  draw_fishing_line(player.x+rod.xoffset,player_sine_y+18, bobber.x, bobber.y - bobber.z, sag, 1)
  --*** line
  draw_fishing_line(player.x+rod.xoffset,player_sine_y-4, bobber.x, bobber.y - bobber.z, sag, 7)
  
  --** boober ball
  local bobber_y=bobber.y - bobber.z
  if bobber.state == "idle" then
   bobber_y=bobber.y2 + sin(time() * 0.5) * 1
  end
  
  --*** when fish bites 
  if bobber.fish and
     not player.fishfight
  then
   bobber_y=bobber.y
   
   --**** if has beeper
   if has_item(28,"tool") then
	   if flr(time()*2) % 2 == 0 then
		   bobber.col=9
		  else
	    bobber.col=8
		  end
		 end
  end
  
  circfill(bobber.x, bobber_y, bobber_r, bobber.col)
  pset(bobber.x - bobber_r * 0.3, bobber_y -1, 7)
 end
end


-------------------------------
--* draw_fishing_line
--** draw fishing line with larp
function draw_fishing_line(x1, y1, x2, y2, sag, col)
 if sag <= 0 then
  line(x1, y1, x2, y2, col)
  return
 end

 local cx = (x1 + x2) / 2
 local cy = (y1 + y2) / 2 + sag

 local steps = 8
 local prev_x, prev_y = x1, y1

 for i = 1, steps do
  local t = i / steps
  local inv_t = 1 - t
  
  local nx = inv_t * inv_t * x1 + 2 * inv_t * t * cx + t * t * x2
  local ny = inv_t * inv_t * y1 + 2 * inv_t * t * cy + t * t * y2
  
  line(prev_x, prev_y, nx, ny, col)
  prev_x, prev_y = nx, ny
 end
end

-->8
-- particles

function init_particles()
 water_rings={}
 rain={}
 snow={}
 fog_clouds = {}
 glitter={}
 glittertimer=0
 
 --* init glitter
 for i = 1, 25 do
  add(glitter,{basex=rnd(mapw-56),basey=rnd(128),offsetx=0,offsety=0,x=0,y=0})
 end

 --* init fog clouds
 for i = 1, 25 do
   add(fog_clouds, {
     x = rnd(148) - 10,
     y = rnd(maph),
     r = 8 + rnd(18),
     spd = 0.1 + rnd(0.25),
     pat = (i % 2 == 0) and 0b0101101001011010.1 or 0b1010010110100101.1,
     col = (i % 3 == 0) and 7 or 6 -- white (7) and light gray (6)
   })
 end
end

function update_particles()
 --* water rings
 for wr in all(water_rings) do
 	wr.r+=wr.speed
  wr.timer+=1
  if wr.timer > wr.ttl then
   del(water_rings,wr)
  end
 end
 
	--* fog
	if fog then
		for f in all(fog_clouds) do
		  f.x += f.spd
		  -- wrap smoothly off-screen
		  if f.x - f.r > mapw then
		    f.x = -f.r
		    f.y = rnd(mapw)
		 end
		end
	end
	
 --* rain drops
 for r in all(rain) do
  r.y+=r.speed
  if r.y > maph then
   del(rain,r)
  end
 end
 
 --* snow
 for s in all(snow) do
   s.y += s.speed
   s.x = s.x + sin(time()*0.5)*s.ampl
  if s.y > maph then
   del(snow,s)
  end
 end

 --* glitter
 glittertimer+=1
 if glittertimer > 100 then
	 glittertimer=0
 end
 
 for g in all(glitter) do
  if glittertimer % 6 == 0 then
   offsetx=rnd(5)
   offsety=rnd(5)
		 g.x = g.basex+offsetx
		 g.y = g.basey+offsety
	 end
 end
 
end

function draw_particles_foreground()
 --* rain drops
 for r in all(rain) do
  line(r.x,r.y,r.x,r.y+4,r.col)
 end
 
 --* snow flakes
 for s in all(snow) do
  circfill(s.x,s.y,s.size,s.col)
 end

 --* fog
 if fog then
	 for f in all(fog_clouds) do
	   fillp(f.pat)
	   circfill(f.x, f.y, f.r, f.col)
	 end
	 fillp()
	end
	
	--* dark
	if dark then
  pal(12,140,1)
		poke(0x5f34, 0x2)
		fillp(0b1010010110100101.1)
		circfill(player.x+4, player.y+4, 48, 0 | 0x1800)
		fillp()
		circfill(player.x+4, player.y+4, 72, 0 | 0x1800)
	end
end

function draw_particles()
 --* glitter
 for g in all(glitter) do
  circfill(g.x,g.y,0,7)
 end
 
 --* water rings
 local col=7
 for wr in all(water_rings) do
  if wr.r > 10 then
   col=13
  end
	 circ(wr.x,wr.y,wr.r,col)
 end
end

----------------------------
--* create new ring object
function new_ring(x,y,r,spd,ttl)
  return {
	  x=x,
	  y=y,
	  r=r,
	  timer=0,
	  speed=spd,
	  ttl=ttl,
  }
end

--* new rain drop
function new_rain(x,y) 
 return {
  x=x,
  y=y,
  speed=rnd(2)+1,
  col=randbi(6,7),
 }
end

--* new snowflake
function new_snow(x,y) 
 return {
  x=x,
  y=y,
  speed=rnd(1)+0.25,
  ampl=rnd(1),
  size=1,
  col=7,
 }
end
-->8
-- fish

function init_fish()
 fishes={}
 duck={
 	x=48,
 	y=48,
 	angle=0,
 	oldx=0,
 	oldy=0,
 	spd=0.25,
 	w=8,
 	flipimg=false,
 	img=96,
 	h=8
 }
 
 --* create random fish objects on the map
 local all_fishdata=split(fishdata,"\n")
 local spawnchance=3
 for y=1,maph/8 do
  for x=1,mapw/8 do
   if flr(rnd(spawnchance)) == 0 then
			 add(fishes,new_fish(8*(x-1),8*(y-1),all_fishdata[randbi(1,#all_fishdata)]))
			end
  end
 end
 
end

function update_fish()
 --* fish movement


 --* duck movement
		duck.angle += (rnd(0.04) - 0.02)
	 local dir=duck.angle%1
	 if dir<0 then dir+=1 end
	 -- ** img depends on angle
	 if dir < 0.125 or dir >= 0.875 then
	  duck.img=96
	  duck.flipimg=false
	 elseif dir < 0.375 then
	  duck.img=97
	  duck.flipimg=false
	 elseif dir < 0.625 then
	  duck.img=96
	  duck.flipimg=true
	 else
	  duck.img=98
	  duck.flipimg=false
	 end
	 
		duck.x += cos(duck.angle) * duck.spd	
		duck.y += sin(duck.angle) * duck.spd	
		
		if duck.x < 0 or duck.x > mapw-56 then duck.angle = 0.5 - duck.angle end
		if duck.y < 0 or duck.y > maph-28 then duck.angle = -duck.angle end	 
		
end

function draw_fish()
 -- * fishes (just for debug)
-- for f in all(fishes) do
--  circ(f.x+4,f.y+4,0,8)
-- end
 
 --* the duck
	local duckx,ducky = get_spr_ind(duck.img)
	pal(color_new(1))
 sspr(duckx,ducky,8,8,duck.x,duck.y+6,8,8,duck.flipimg,true)
 pal()
 spr(duck.img,duck.x,duck.y,1,1,duck.flipimg)
end

-----------------------------
--* data for all fishes
fishdata=[[128;lemonnose;10;50;8;8;0.25;48,49,50,51,52,53;32;500;1,0,0,1,-1,0;120;300;200;fish
129;crimson sailor;10;50;8;8;0.25;48,49,50,51,52,53;32;500;1,0,0,1,-1,0;120;300;200;fish]]


--* create new fish object function
function new_fish(x,y,data)
 local _data=split(data,";")
 
 local mptable=split(_data[11],",")
 local mp={}
 for i=2,#mptable,2 do 
 	add(mp,{mptable[i-1],mptable[i]})
 end

 local img=_data[1]
 local name=_data[2]
 local size=_data[3] + randbi(0,_data[3]*20/100)
 local weight=_data[4] + randbi(0,_data[4]*20/100)
 local spd=_data[7]
 local baits=split(_data[8],",")
 local hooks=split(_data[9],",")
 local stamina=_data[10]
 local movepattern=mp
	local moveduration=_data[12]
 local timetobite=_data[13]
 local cooldown=_data[14]
 local money=flr((size+weight)*1/100)
 local type=_data[15]
 
 return {
  x=x,
  y=y,
  img=img,
  name=name,
  weight=weight,
  size=size,
  w=_data[5],
  h=_data[6],
  spd=spd,
  baits=baits,
  hooks=hooks,
  stamina={stamina,stamina},
  movepattern=movepattern,
  moveindex=1,
  moveduration={moveduration,moveduration},
  timetobite={timetobite,timetobite},
  cooldown={cooldown,cooldown},
  money=money,
  type=type,
  anim=1,
 }
 
end


-->8
-- map

function init_map()
 camx=0
 camy=0
 maptimer=0
 --* 0=sun,1=rain,2=fog,3=dark,4=snow
 weather=0
end

function update_map()
 --* common timer
	maptimer+=1
	if maptimer > 1000 then
		maptimer=0
	end

	fog=false
	dark=false
	
	--* create rain
	if weather == 1 then
		if	maptimer % 20 == 0 then
			for i=1,75 do
			 local x=randbi(0,mapw)
	   local y=randbi(camy-8,camy)
		 	add(rain,new_rain(x,y))
		 end
		end
		--** waterrings 
	 if maptimer % 30 == 0 then 
		 for i=1,10 do
			 local x=randbi(0,mapw)
	   local y=randbi(0,maph)
			 add(water_rings,new_ring(x,y,0,0.1,60))
		 end
		end
 end
 
 --* set fog
	if weather == 2 then
	 fog=true
	end
	
	--* set darkness
	if weather == 3 then
	 dark=true
	end
	
 --* snow
	if weather == 4 then
		if	maptimer % 20 == 0 then
			for i=1,50 do
			 local x=randbi(0,mapw)
	   local y=randbi(camy-8,camy)
		 	add(snow,new_snow(x,y))
		 end
		end
	end
	
	--* random waterrings
	if maptimer % flr(randbi(100,200)) == 0 then
	 local x=randbi(0,mapw-56)
  local y=randbi(0,maph)
	 add(water_rings,new_ring(x,y,0,0.1,120))
	end
 
	
 --* camera
 camx = mid(0, player.x - 64, mapw-128) 
 camy = mid(0, player.y - 64, maph-128)
end

function drap_map_foreground()
end

function draw_map()
 map(0,0)
 camera(camx,camy)
 
end
-->8
-- hud
function init_hud()
 help=false
 function toggle_help()
  help = not help
 end
 menuitem(1,"toggle help",toggle_help)
 
 aim_cursor={
  active=false,
  x=player.x,
  y=player.y+8,
  img=1,
  speed=1,
 }

 fishing_options={
  active=false,
  layer="menu",
  menucat={"rod","hook","bait","tool","shop","fish"},
  menucatindex=1,
  errormsg="",
 }
 
 new_fish_menu={
  active=false,
  col=0,
  fish={},
 }
 
 info_box={
  active=false,
  col=0,
  title="",
  text1="",
  text2="",
 }
 
end

function update_hud()
 --* aim cursor
 --* toggle aim cursor
 if btnp(🅾️) and 
 			not bobber.active and
 			not fishing_options.active and
 			not new_fish_menu.active and
 			not info_box.active
 then
 	aim_cursor.active = not aim_cursor.active
 	aim_cursor.x=player.x
 	aim_cursor.y=player.y+8
 end
 
 --* info_box menu
 --** close the info_box
 if btnp(🅾️) and
			 info_box.active
 then
 	info_box.active=false
 end
 
  --* new fish menu
 --** close the new_fish_menu
 if btnp(🅾️) and
			 new_fish_menu.active
 then
 	new_fish_menu.active=false
 end
 
 --* fishing options
 --** quit menu
  if btnp(🅾️) and
			 not bobber.active and
    not player.charging and
			 not aim_cursor.active and
			 not player.fishfight and
			 not new_fish_menu.active and
			 not info_box.active and
			 fishing_options.active and
			 fishing_options.layer=="menu"
	then
		fishing_options.active=false
	end
 
 --** menu navigation
 if fishing_options.active then
 
  --*** back to menu
	 if btnp(🅾️) then
    fishing_options.layer="menu"
		  fishing_options.errormsg=""
	 end
	 --*** menu navigation
  if fishing_options.layer=="menu" then
   --**** up/down
	  if btnp(⬇️) then
	   fishing_options.menucatindex+=1
		  fishing_options.errormsg=""
	  end
	  if btnp(⬆️) then
	   fishing_options.menucatindex-=1
		  fishing_options.errormsg=""
	  end
	  
	  if fishing_options.menucatindex > #fishing_options.menucat then
		  fishing_options.menucatindex=1
	  end
	  
	  if fishing_options.menucatindex < 1 then
		  fishing_options.menucatindex=#fishing_options.menucat
	  end

	  --**** enter menu
	  if btnp(❎) then
	   if #items[fishing_options.menucat[fishing_options.menucatindex]] > 0 then
     fishing_options.layer=fishing_options.menucat[fishing_options.menucatindex]	    
 		  fishing_options.errormsg=""
 		 else
 		  fishing_options.errormsg="no items available"
	   end
	  end
	  
	 else
 	 --**** right/left
	  if btnp(➡️) then
	   items["active_"..fishing_options.layer]+=1
		  fishing_options.errormsg=""
	  end
	  if btnp(⬅️) then
	   items["active_"..fishing_options.layer]-=1
		  fishing_options.errormsg=""
	  end
	  
	  --*** shop  
	  if btnp(❎) then
		  fishing_options.errormsg=""
	   if fishing_options.layer == "shop" then
	    local item=items.shop[items["active_"..fishing_options.layer]]
	    --**** check the money/cost
     if item.cost <= items.money then
     
      --**** check if you have it
      local have_item=false

      for i in all(items[item.cat]) do
       if item.img == i.img then
        have_item=true
        if i.amount != nil then
        	i.amount+=1
 		      items.money -= item.cost
        else
	  		    fishing_options.errormsg="have you already!"
	  		   end
       end
      end
      
      if not have_item then
	      items.money -= item.cost
	      add(items[item.cat],item)
	     end
	    else
		    fishing_options.errormsg="too expensive!"
     end
	   end 
	  end
	  
	  if items["active_"..fishing_options.layer] > #items[fishing_options.layer] then
		  items["active_"..fishing_options.layer]=1
	  end
	  
	  if items["active_"..fishing_options.layer] < 1 then
		  items["active_"..fishing_options.layer]=#items[fishing_options.layer]
	  end
	  
	 end
 end
 
 --** open fishing menu
 if btnp(❎) and
			 not bobber.active and
    not player.charging and
			 not aim_cursor.active and
			 not player.fishfight and
			 not new_fish_menu.active and
			 not info_box.active
	then
		fishing_options.active=true
 end
end


function draw_hud()
 --* aim cursor
 if aim_cursor.active then
  spr(aim_cursor.img,aim_cursor.x,aim_cursor.y)
 end
 
 --* days
 print("\^o5ff\f7day "..day,2+camx,2+camy,7)

 --* weather
 spr(weather+8,camx+30,camy+1)
 
 --* sonar map
 if has_item(24,"tool") then
	 rect(camx+89,camy+1,camx+123,camy+19,7)
	 for i,f in pairs(fishes) do
	  rect(camx+90+f.x/8,
	  				 camy+2+f.y/8,
	  				 camx+90+f.x/8,
	  				 camy+2+f.y/8,
	  				 8)
	 end
  rect(camx+90+player.x/8,
  				 camy+2+player.y/8,
  				 camx+90+player.x/8,
  				 camy+2+player.y/8,
  				 11)
 end
 
 --* info box
 if info_box.active then
	 rectfill(camx+0,camy+42,camx+127,camy+86,info_box.col)
	 local text1_x=64 - (#info_box.text1*2)
	 local text2_x=64 - (#info_box.text2*2)
  local title_x=64 - (#info_box.title*2)
	 print("\^o7ff\f8"..info_box.title,camx+title_x,camy+46,7)
	 print(info_box.text1,camx+text1_x,camy+64,7)
	 print(info_box.text2,camx+text2_x,camy+72,7)
 end
 
 --* new fish menu
 if new_fish_menu.active then
  local fish=new_fish_menu.fish
  rectfill(camx+0,camy+42,camx+127,camy+86,new_fish_menu.col)
  print("\^o1ff\fbyou caught a fish!",camx+28,camy+46,7)
  print("name: "..fish.name,camx+28,camy+58,7)
  print("weight: "..fish.weight,camx+28,camy+68,7)
  print("size: "..fish.size,camx+28,camy+78,7)
  local sx,sy=get_spr_ind(fish.img)
  local sine_w=(fish.w*2)*sin(time()*0.5)*1
  local sine_y=fish.h*sin(time()*1)*0.5
  if fish.anim==1 then
	  sspr(sx,sy,fish.w,fish.h,camx+100,camy+58+sine_y,sine_w,fish.h*2)
	 elseif fish.anim==2 then
	  sspr(sx,sy,fish.w,fish.h,camx+90,camy+58+sine_y,fish.w*2,fish.h*2)
  else
   sspr(sx,sy,fish.w,fish.h,camx+90,camy+58,fish.w*2,fish.h*2)
  end
 end
 
	--* fishing options
	if fishing_options.active then
	 --** background
	 rectfill(camx,camy,128+camx,128+camy,5)
	 rectfill(camx+36,camy+10,128+camx,128+camy,6)
	 rect(camx,camy,128+camx,128+camy,6)
		print("\^o1ff\f7options menu",camx+2,camy+2,7)
		
	 --** menu categories
	 for index,menu in pairs(fishing_options.menucat) do
  	rect(camx+2,camy+(index*8)+(index*2),camx+34,camy+(index*8)+8+(index*2),0)
  	print(menu,camx+3,camy+(index*8)+(index*2)+2,7)	
	 end
	 
	 --** player money
	 rectfill(camx+2,camy+119,camx+34,camy+127,3)
	 print(items.money.."g",camx+3,camy+121,7)
		
		--** items
		if fishing_options.layer != "menu" then
		 local allitems=items[fishing_options.layer]
		 
		 for index,item in pairs(allitems) do
		  --*** show item-boxes
		  local index=index-1
	   local _x=index-(8*flr(index/8))
		  local x=camx+(_x*8)+(_x*3)+40
		  local y=camy+12+(flr(index/8)*11)+1
		  rectfill(x-1,y-1,x+8,y+8,0)
    spr(item.img,x,y)	
    
    --*** selection box - items
    local active_index=items["active_"..fishing_options.layer]-1
	   local _x=active_index-(8*flr(active_index/8))
		  local x=camx+(_x*8)+(_x*3)+40
		  local y=camy+12+(flr(active_index/8)*11)+1
		  rect(x-2,y-2,x+9,y+9,8)
		  
		  --**** show item name
		  if index==active_index then
		   if item.amount != nil then
						print("\^o1ff\f7 ( "..item.amount.." )",camx+64,camy+120,1)		   
		   end
				 print("\^o1ff\f7"..item.name,camx+40,camy+120,1)
				 if fishing_options.layer == "shop" then
 				 print("\^o1ff\f7( "..item.cost.."g )",camx+100,camy+120,1)
				 end
		  end
		 end
		end
		
	 --** selection box - menucat
  local index=fishing_options.menucatindex
  rect(camx+2,camy+(index*8)+(index*2),camx+34,camy+(index*8)+8+(index*2),11)
  
  --** error message
  if fishing_options.errormsg != "" then
	  local yoffset=110
   if fishing_options.layer=="menu" then
    yoffset=118
   end
   print(fishing_options.errormsg,camx+40,camy+yoffset,8)
  end
	end

 --* help
 if help then
	 if not aim_cursor.active and 
	 			not player.charging and
	 			not bobber.active and
	 			not fishing_options.active and
	 			not new_fish_menu.active and
	 			not info_box.active
	 then
		 print("\f0⬅️➡️⬆️⬇️\f1 TO MOVE\n"..
		 						"\f0❎\f1 FISHING OPTIONS\n"..
		 						"\f0🅾️\f1 START FISHING",
		 						2+camx,108+camy,1)
	 elseif aim_cursor.active and 
	 							not player.charging and
	 							not bobber.active
	 then
		 print("\f0⬅️➡️⬆️⬇️\f1 MOVE CURSOR\n"..
		 					"\f0🅾️\f1 TO CANCEL\n"..
	 	      "\f0❎\f1 TO CAST",
	 	      2+camx,108+camy,1)
		elseif player.charging then
	 	print("HOLD \f0❎\f1",2+camx,120+camy,1)
	 elseif bobber.active and bobber.state == "idle" then
	 	print("\f0🅾️\f1 TO CANCEL FISHING\n"..
	 							"\f0❎\f1 WHEN FISH BITES",2+camx,114+camy,1)
	 elseif fishing_options.active then 	
	  print("\f0⬆️⬇️\f1 SELECT CATEGORY\n"..
							  "\f0⬅️➡️\f1 SELECT ITEM\n"..
							  "\f0❎\f1 BUY ITEM/ENTER CATEGORY\n"..
							  "\f0🅾️\f1 GO BACK",
						   2+camx,96+camy,1)
		elseif player.fishfight then 	
	 	print("\f0⬅️➡️⬆️⬇️\f1 TO FOLLOW FISH\n"..
	 						 "\f0❎\f1 TO PULL THE LINE",2+camx,114+camy,1)
		
	 elseif new_fish_menu.active or 
	        info_box.active
	 then
	 	print("\f0🅾️\f1 TO CLOSE MENU",2+camx,120+camy,1)
		end
	end
end
-->8
-- utils

--* sprite index
function get_spr_ind(sp)
 return (sp % 16) * 8, (sp \ 16) * 8
end

--* recolor all colors
function color_new(col)
 return {
  [0]=col, [1]=col, [2]=col, [3]=col,
  [4]=col, [5]=col, [6]=col, [7]=col,
  [8]=col, [9]=col, [10]=col, [11]=col,
  [12]=col, [13]=col, [14]=col, [15]=col
	}
end

--* check if table has value
function has_value(tbl, val)
 for v in all(tbl) do
  if v == val then
   return true
  end
 end
 return false
end

--* check if player has item
function has_item(img,category) 
 for i in all(items[category]) do
  if i.img == img then
   return true
  end 
 end
 return false
end

-- * tile/sprite has flag
function has_flag(x,y,flag) 
	if fget(mget(flr(x/8),flr(y/8)),flag) then
		return true
	end
	
	return false
end

--* random integer
function randbi(f,t) 
	return flr(rnd(t+1-f))+f
end

--* tile collisison
function tile_collision(x,y,offset,flag,size) 
 if not size then
  size=7
 end
 if has_flag(x+offset,y+offset,flag) or
    has_flag(x+size-offset,y+offset,flag) or
    has_flag(x+offset,y+size-offset,flag) or
    has_flag(x+size-offset,y+size-offset,flag) 
 then	
  return true
 end
 return false
end
__gfx__
000000000000000000f7ff0000f7ff0000f7ff00000000004999999449999994a000a00a0007700000077000009999a000077000000000000000000000000000
00000000008888000f1ff1f00ffffff00ffff1f0000000004222222442222224090090900076667000766670099a000000766670000000000000000000000000
00700700820000280effffe00ffffff00fffffff000000004111111441111114000aa000076777670767776799a0090007677767000000000000000000000000
00077000800220080f9999f00ffffff00ffff99049999994424444244244442400a77a9a666667666666676699009a9066666766000000000000000000000000
00077000800220080f9119f00ffeeff00fff9110411111144244442442444424a9a77a00dd6666d0dd6666d099000900dd6666d0000000000000000000000000
0070070082000028899999988effffe8088f9990999999994111111441111114000aa000000000000000000099a0000000070007000000000000000000000000
0000000000888800ff8888ff88888888088888ff44444444499999944999999409090090606070706d06d0d6099a000007000700000000000000000000000000
0000000000000000ff2222fff222222f028888ff222222200244442044444444a00a000a70706060066d0d60009999a000070007000000000000000000000000
00640000006d000000680000006300000000000000000000000000000000000000000000000008200555555002dddd2000500500000000000000000000000000
00640000006d0000006800000063000000000000000000000000000000000000555555550000b300511111152405054200d00d00000000000000000000000000
007040000070d00000708000007030000000000000000000000000000000000058c8cc56000b3000510000152465654201d55d10000000000000000000000000
006048650060d1650060826500603965000000000000000000000000000000005cc8c8513baab300d555555d540606450d5565d0000000000000000000000000
006048800060d11000608220006039900000000000000000000000000000000058cccc56b0d0db006ddddd560449944005856950000000000000000000000000
00702000007020000070200000702000000000000000000000000000000000005ccc8c51b6060b00666776d54060606405156150000000000000000000000000
006002000060020000600200006002000000000000000000000000000000000055555556b060db00d667766d4656565401556510000000000000000000000000
0070020000700200007002000070020000000000000000000000000000000000111111113baab3000dddddd0444444440111d110000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000050000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000600000005000000060000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000600000006000000060000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00060500000006000000060000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00005100006005000600050000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000551000500010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000056500000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000010001000000000000000000000000000000000000000000000000000000000000000000000000000000000
0e0000000007f00000000000000aa000000030000001010000000000000000000000000000000000000000000000000000000000000000000000000000000000
0200000000f99f000004a900009a7a00000303000005500000000000000000000000000000000000000000000000000000000000000000000000000000000000
0072e0000097f90000499a00009aaa00bbaaab311128821100000000000000000000000000000000000000000000000000000000000000000000000000000000
0000022e00f99f00024a99000099aa00113111330088780000000000000000000000000000000000000000000000000000000000000000000000000000000000
00072e000097f9000244440000999900003003000188781100000000000000000000000000000000000000000000000000000000000000000000000000000000
02e002e0000990000000000000000000030030001028820000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000028820000000000000000000000000000000000000000000000000000000000000000000000000000000000
ccccccccccc5d6ccccccccccc5d6cccccccccccccccc4cc4c4c4ccc4c4cc4cc4cccccc4cccccccc3ccccc33cccccccccc1c1cc1cb333333333b3333333333333
cccccccccc5667cccccc5dcc5dd76c5ccd1dcccc4c4cbcbbc4cbc4cbc3ccbccbcc4ccc4cc3cccccccccc3333cbccccccc1c1cc1c433b33b333b333b33b333b33
ccccccccc55d665cccc5d6cc5d5d5c1ccccccddcbcbc3c3bcbc3cbc3cbc43bc3cc3cccbccc3333ccc3cccbbccccccbcccc1cc1cc24333333333333b33b333b33
ccccccccc5ddddd5cc5d775c15551ccccccdcccc3cbc33cbb3c3c3c3cbc433c3cc3ccc3c33333333ccc3ccccccc3cccccccccccc1244433b3333333333333333
ccccccccc155dd55c5d666dcc115dcccdcccccdc3c3bc3cbb3c3c3c3c3c3b3bccccbcc3c33333333cc333c3cccccccccccccccccc1222433b3b33b3333b3b3b3
cccccccccc111111c55ddd5ccc5d76cccc1ccd1dc333c3c3b3b3b3bcbcb3c3bcbcc3cccbba3333abcccbcccccccccccccccccccccc111243b33b3b3333b3b33b
cccccccccc11111cc111111cccc55dccccdcccccc333b33333b333bcc33bc3b3bcccbcc311baab113ccccc3cc3cccc3cccccccccccccc1223333333bb3333333
ccccccccccc111cccc1111ccccc111ccccccdccccb3333333b33333bc33333333ccc3cc33c1111cccccccccccccccccccccccccccccccc11333333b33b333333
33b333b344244244c3b333b33c333333cccccccc3bcccccccccccccc000000000000000000000000000000000000000000000000000000000000000000000000
33b3333b44244244c333333b3333c333c33ccc3ccccc3cc39ccccccc000000000000000000000000000000000000000000000000000000000000000000000000
b3333b3344244244c4333b333c33b3c3cc3c3b3cc33bcbcc42cc9ccc000000000000000000000000000000000000000000000000000000000000000000000000
3b333b3399299299c2233333333c33333cc3ccc3c3c3c3ccc4cc4ccc000000000000000000000000000000000000000000000000000000000000000000000000
3333333322122122c1133333c3b33ccc3ccc3c3ccccc333c44424ccc000000000000000000000000000000000000000000000000000000000000000000000000
333333b314211111cc3333b333333333cc33b3ccccc3b333cc222424000000000000000000000000000000000000000000000000000000000000000000000000
333b33b314211111c33333b333cb3c3cc33c3c333bcc3c3cc1111111000000000000000000000000000000000000000000000000000000000000000000000000
33b33333c11ccccc3333333333333c33cc3ccc3bc3cccccc1ccccccc000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000770000770000007700000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000799000770000009900000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
06777700006776000067760000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
7777677006d77d600677776000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
676dd76006d66d600677776000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000000000000600000000000006565000000000000000000000006dd00d00000e820200082000028a900009a028888000eeef00000000080a994222000c7cd00
00060000000650000000000005d5d00600065650000000000005655000d20000080202002020020290900909080000002666ef0000000800994444020c0000c0
00055500008888000607070508888060005555000005500003b33305055e882000820208208fe80290a77a090188888067766ee000008220444200900d0000d0
00bb3b3602288886771616d58a98886011c1c1c001a7aa00313baaad000002e288f8f8f228e88e829a7aa7a90eefefe871776ed5928e28000092904001c6cd10
0a13b33002a28dd0606d6dd0299222d0181d1d1d09955995333bbbb51800028228e8e8e2088888800aaaaaa00020208e67766d252222e22000429040161d1d1c
033b3b35022dd225665616d528822250011d1d1d0099990033353b05228ee820008202081288882149aaaa9400202088666dd2200100180004204004d0c0c076
0050050000222200750707050222200500560050000550000505000002222220080202000122221004999940020008e02ddd2200002002000920040060707070
00000000000606000000000005005d00000000000000000000000000000d5d00e820200010100101404004040000088002222000002000800402040000606060
0000000ab30aa03b0000000000000000044944a40200402000000000000000000000000000000000000000000049400000d00000000000000000000000000000
0aaa0aa9303bb303000000660d5d5500002249490044940000005d00000d660000000000000770060005d0000433349000d5500d000700000008000000aa0000
9999999013baab310ded06561111c1c0000004a92449494400e2e00555555006007700d700effe05045425d031bbbb390cccccd5000770070008800000aaa000
a1add90000bbbb00d1ddd550181c611a00009a99049199400a2e2ee125c5d5d6885555700ceffed14199422d3ba444b3717777710c11116000a77a080879790a
99955900b03aa30b2d2d25501111cc190aa94a4024499f40a122ee10025d5d50cc67767022fe5f5129aa944531a344bbc6c6c6c1028888d0091aaa8081989890
aaa999a03b3333b30222015111c611c99919a4900df4ffd499222055555d5d56005050d702ee5e054199422d33bbb3390cccccd500066006099aa98088898980
0999599a33300333000000110d11c15000949900f0dffd00900010000010010600000000002ee201045425d00433349000d5500d000700000089990808989802
050500093100001300000000005d5d009999400000f40f00000000000500500000000000000220000005d0000049400000d00000000000000008900000000000
00000000000000000000000000090000003300000000000700020000000000000d1d1d1000000000090f90f005001050000000000030b0000490a0000d110000
000000d1000000000666d00000020000003b00000050005000020002004040405d5d5d5d005d0000f01f1f0900101500000820000b00b000422a000011110000
0000001000ddea00667776d0004400000003220005505700002d2de0042424245656565d0565d1100f95519050dd51000802200833030000000940000001d000
00d66d100ee7900a6177766406244200000033430757500022ded0009a929292165656550677d1100551f5ff05dd5550220020823000b30000249a0000dd1100
019d1110d0ee9aa966777664000404290000002361565000002d2000492242421d6565d10676d110ff5f1510015551050288222003b00033004940000011d00d
011110d0ddee990a566666d060644449000244bd6656500000d02e00042424200dd5d5d006765100015559f01015501000228200003bbb0000249a0400dd1d01
000100110020200004d6d40044449429033b3bd00550560002e002d0000000000151d1500565510000ff1f0f050155000000820000000330000940090001100d
0000000000000000004440000422920031666d0000500056020000020000000000111100005510000f0f0f00500050500000220000000030000029200000d1d0
00000000006000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000aaa00005500060000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
07a799050c77c0d500d1d10000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
a19779a9c8dddc505935345d00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
97977959d1111d506677676100000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
07977905011110d50534350d00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
009900000500500d0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00244424424222000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
244924499424444d0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
41444944449492250000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
44494449942222d60000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
9442222222d666000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
0900dd666d0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00994000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
__gff__
0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000010101000000000000000000010101010001000000010000000000000000000000000000000000000000000000000000000000000000000000000000000000
0000000000000000010101010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
__map__
464648484040404040404040404040404040404040404b40404040404d4e504f000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
4746454c404040404040404040404040404040405640404040404040404d4e4e000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
46464c48404440404040404040404040404040404040404040404a404b40524e000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
45474a4c404b4040404040404940404040404040404040404040404040514f50000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
4c4848404a40434b404040404040404040404040404040404040404040404d50000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
404c4c404040404b40474040404040404040404040404040404040404040404d000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
404040404040404b404c40404040404040404040404040404041404040494040000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
4040404040404040404040404040404048404040404040404040404040404040000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
404040404040404040404040404040404c40404040404b404a40404b40404040000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
404040404040404040404040404040444040404040404a40404b404040404043000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
4040404040404040404040404040404040404040404040404040404040404a40000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
40404b4040404140404040404040404040544040404040404040494044484048000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
404b404040404040404a404040545455545354404040404042404040404c4845000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
404049404040404040404840404055535353544a405540404048404045454747000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
4a4b40404b40404040404c40405453535354405540404049404c404546464747000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
404a40444044404040404a484055405554405540554040404040454546474745000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
