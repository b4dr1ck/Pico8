pico-8 cartridge // http://www.pico-8.com
version 43
__lua__
-- just fishing
-- BY BADRICK

function _init()
 init_player()
 init_fish()
	init_particles()
 init_map()
 init_rod()
 init_hud()
end

function _update60()
 update_fish()
 update_hud()
 update_player()
 update_map()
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
 cartdata("justfishing_by_badrick")
 mapw=256
 maph=128
 weather=0 --* 0=sun,1=rain,2=fog,3=dark,4=snow
 day=1
 ondock=false
 
 sounds={
  pullline=false,
  beeper=false,
  fishfight=false,
  cooldown=false,
 }
 
 player={
  img=2,
  flipimg=false,
  x=216,
  y=24,
  oldx=0,
  oldy=0,
  w=8,
  h=8,
  charging=false,
  chargepower=0,
  chargespeed=0.01,
  state="idle",
  speed=0.5,
  fishfight=false,
  inputtimer=0,
  inputdx=0,
  inputdy=0,
  clothes=-1,
  clothesoffset=0,
 }

shopitems=[[img=32,name=silver s,cost=0,cat=hook
img=33,name=silver m,cost=20,cat=hook
img=34,name=silver l,cost=40,cat=hook
img=35,name=red s,cost=10,cat=hook
img=36,name=red m,cost=30,cat=hook
img=37,name=red l,cost=50,cat=hook
img=38,name=gold s,cost=20,cat=hook
img=39,name=gold m,cost=50,cat=hook
img=40,name=gold l,cost=80,cat=hook
img=16,name=woody ralph,desc=di:12-32 sp:0.1 li:70,min_dist=12,max_dist=32,line_max=70,spd=0.1,col=4,cost=0,cat=rod
img=17,name=carbon guy,desc=di:14-48 sp:0.25 li:90,min_dist=14,max_dist=48,line_max=90,spd=0.25,col=13,cost=100,cat=rod
img=18,name=red stiff,desc=di:16-64 sp:0.5 li:100,min_dist=16,max_dist=64,line_max=100,spd=0.5,col=8,cost=200,cat=rod
img=19,name=special one,desc=di:18-96 sp:1 li:128,min_dist=18,max_dist=96,line_max=128,spd=1,col=3,cost=300,cat=rod
img=20,name=pink lady,desc=di:18-48 sp:0.5 li:90,min_dist=18,max_dist=48,line_max=90,spd=0.5,col=14,cost=250,cat=rod
img=21,name=citrin rod,desc=di:18-80 sp:0.75 li:80,min_dist=18,max_dist=80,line_max=80,spd=0.75,col=9,cost=280,cat=rod
img=48,name=worms,cost=0,cat=bait,amount=1
img=49,name=maggots,cost=3,cat=bait,amount=1
img=50,name=bread,cost=5,cat=bait,amount=1
img=51,name=corn,cost=5,cat=bait,amount=1
img=52,name=locust,cost=10,cat=bait,amount=1
img=53,name=beetle,cost=15,cat=bait,amount=1
img=54,name=boilies,cost=20,cat=bait,amount=1
img=23,desc=speed up boat,name=motor,cost=800,cat=tool
img=24,desc=see the fishes,name=sonar,cost=500,cat=tool
img=25,desc=catch bigger fishes,name=catcher,cost=200,cat=tool
img=26,desc=store more fishes,name=bucket,max=14,cost=40,cat=tool,amount=1
img=27,desc=catch crustaceans too,name=lobster trap,cost=120,cat=tool
img=28,desc=alarm on bite,name=beeper,cost=100,cat=tool
img=41,offset=0,front=41,side=43,back=42,name=glasses,cost=40,cat=clothes
img=44,offset=-4,front=44,side=44,back=44,name=cowboy hat,cost=60,cat=clothes
img=47,offset=-3,front=45,side=47,back=46,name=punk hair,cost=70,cat=clothes
img=57,offset=-6,front=57,side=57,back=58,name=fish hat,cost=80,cat=clothes
img=59,offset=0,front=59,side=61,back=60,name=creepy mask,cost=100,cat=clothes
img=98,offset=-6,front=98,side=96,back=97,name=duck head,cost=150,cat=clothes
img=62,offset=0,front=62,side=63,back=-1,name=brown beard,cost=60,cat=clothes
img=29,offset=0,front=29,side=31,back=30,name=mustach,cost=100,cat=clothes]]

 items={
  money=0,
  fish={},
  fish_max=5,--depends on bucket
  bait={},
  hook={},
  rod={},
  tool={},
  shop={},
  clothes={},
  active_bait=1,
  active_hook=1,
  active_rod=1,
  active_tool=1,
  active_fish=1,
  active_clothes=1,
  active_shop=1,
 }
 
 boat={
  active=true,
  flipimg=false,
  img=6,
 } 
 
 --* create shop items
 for d in all(split(shopitems,"\n")) do
	 add(items.shop,create_item(d))
	end
	
 --* init items
 for item in all(items.shop) do
  if item.img == 26 or 
			  item.img == 16 or
			  item.img == 32 or
			  item.img == 48
		then
		 local new_item=copy_object(item)
			add(items[item.cat],new_item)
		end
 end
 
 --* load data from storage
 load_data()
 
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
 
 --** end day
 ondock=false
 if tile_collision(player.x,player.y,0,1) then
  ondock=true
 end
 
 --** dress up the clothes 
 if #items.clothes > 0 and item.cat == "clothes" then
  local active_cloth=items.clothes[items.active_clothes]
  if player.img == 2 then
	  player.clothes=active_cloth.front
	 elseif player.img == 3 then
	  player.clothes=active_cloth.back
	 else 
	  player.clothes=active_cloth.side
	 end
	 player.clothesoffset=active_cloth.offset
	end
	
	--** have motor?
	if has_item(23,"tool") then
	 player.speed=1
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
  sfx(0)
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
   sounds.beeper = false
   sfx(-1) 
   sfx(1)  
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
	       has_value(f.hooks,items.hook[items.active_hook].img) and
	       has_value(f.weather,weather)
	    then
	     if f.type == "fish" or
         f.type == "invertebrate" or
         f.type == "plant" or
	        (f.type=="crustacean" and has_item(27,"tool")) -- need lobster trap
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
 end
  
 --** player reaction
 if bobber.fish and
			 not player.fishfight
 then
	 bobber.fish.moveduration[1]-=1
	 --*** reset if to slow
	 if bobber.fish.moveduration[1] == 0 then
   reset_bobber(bobber.fish)
	 end
	 
	 ---*** start fight on button press
  if btnp(❎) then
   sfx(-1)
   player.fishfight=true
		 bobber.fish.moveduration[1]=bobber.fish.moveduration[2]
   player.inputtimer=0
   player.inputdx=0
   player.inputdy=0
  end
 end
 
 --** the fight
 if player.fishfight then
	 if not sounds.fishfight and
	    not sounds.pullline
	 then
	  sfx(-1)
	  sfx(11)
	  sounds.fishfight=true
	  sounds.cooldown=false
	 end
	 
	 bobber.col=8 -- reset color
	  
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

	  if not sounds.cooldown then
	   sfx(-1)
	   sfx(15)
	   sounds.cooldown=true
	  end
	  
	  -- *** pull the line
			if btn(❎) then
    if not sounds.pullline and
       sounds.cooldown
    then  
     sfx(-1)
     sfx(13)
     sounds.pullline=true
     sounds.fishfight=false
    end
			 local playerangle=atan2(player.x-bobber.x,player.y-bobber.y)
			 local dist=flr(sqrt((player.x-bobber.x)^2+(player.y-bobber.y)^2))
				bobber.x+=cos(playerangle)*items.rod[items.active_rod].spd
				bobber.y+=sin(playerangle)*items.rod[items.active_rod].spd
				fish.x=bobber.x
				fish.y=bobber.y
				
				-- **** got the fish!!!
				if (dist <= items.rod[items.active_rod].min_dist/2) then
			  sounds.pullline=false
			  sounds.fishfight=false
			  sounds.cooldown=false
				 if #items.fish < items.fish_max then
				  if fish.size < 150 or
				     (fish.size >= 150 and has_item(25,"tool"))
				  then
			  	 spawn_waterring=true
						 add(items.fish,fish)
						 sfx(-1)
						 sfx(12)
					  new_fish_menu.active=true
					  new_fish_menu.fish = fish
	 					del(fishes,fish)
	 				else
						 info_box.title="fish too big!"
						 info_box.text1="the fish is too big"
						 info_box.text2="you need a catcher"
						 info_box.active=true
						 sfx(-1)
						 sfx(8)
	 				end
					else
					 info_box.title="bucket full!"
					 info_box.text1="you can not keep the fish"
					 info_box.text2="your bucket is full"
					 info_box.active=true
					 sfx(-1)
 				 sfx(8)
					end

				 bobber.active = false
					bobber.state=""
				 bobber.fish=nil
				 player.fishfight=false
				end
 		end
	  
	  --**** reset stamina
	  if fish.cooldown[1] == 0 then
  	 fish.cooldown[1] = fish.cooldown[2]
  	 fish.stamina[1] = fish.stamina[2]
  	 fish.moveduration[1] = fish.moveduration[2]
  	 sounds.pullline=false
	  end
  else 	  
	  --*** handle moveduration 
	  fish.moveduration[1]-=1

	  if fish.moveduration[1] == 0 then
		  reset_bobber(fish)
	  end 
	  
		 --*** fish movement and fight-minigame
		 local dx, dy = 0, 0
		 if btnp(⬅️) then dx -= 1 end
		 if btnp(➡️) then dx += 1 end
		 if btnp(⬆️) then dy -= 1 end
		 if btnp(⬇️) then dy += 1 end
  
   --*** fish distance > line_max
   local dist=flr(sqrt((player.x-fish.x)^2+(player.y-fish.y)^2))
   local rodmaxdist=items.rod[items.active_rod].line_max

   if dist > rodmaxdist then
    reset_bobber(fish)
   end
  
   --**** diagonal move
   if fishdx != 0 and fishdy != 0 then
    local matched=false
    if player.inputtimer > 0 then
     if dx == 0 and dy == 0 then
      player.inputtimer-=1
      if player.inputtimer <= 0 then
       reset_bobber(fish)
      end
     else
      dx+=player.inputdx
      dy+=player.inputdy
      if dx == fishdx and dy == fishdy then
       matched=true
      else
       reset_bobber(fish)
      end
     end
    elseif dx != 0 and dy != 0 then
		   if dx == fishdx and dy == fishdy then
      matched=true
     else
      reset_bobber(fish)
     end
    elseif dx != 0 or dy != 0 then
     if (dx == fishdx and dy == 0) or
        (dx == 0 and dy == fishdy) then
      player.inputdx=dx
      player.inputdy=dy
      player.inputtimer=10
     else
      reset_bobber(fish)
     end
    end

    if matched then
     sfx(5)
     fish.moveindex+=1
     fish.moveduration[1]=fish.moveduration[2]
     player.inputtimer=0
     player.inputdx=0
     player.inputdy=0
    end
   --**** l/r/u/d move
   else
    player.inputtimer=0
    player.inputdx=0
    player.inputdy=0
    if dx != 0 or dy != 0 then
     if dx == fishdx and dy == fishdy then
      fish.moveindex+=1
      sfx(5)
      fish.moveduration[1]=fish.moveduration[2]
     else
      reset_bobber(fish)
     end
    end
   end
		 
		 --*** update fish and bobber position
		 local movespeed=fish.spd
		 --**** diagonal speed
		 if fishdx != 0 and fishdy != 0 then
		  movespeed*=0.707
		 end
		 
		 fish.x+=fishdx*movespeed
		 fish.y+=fishdy*movespeed
		 bobber.x+=fishdx*movespeed
		 bobber.y+=fishdy*movespeed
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
	
	--** reset sine-y on player movement
	if (btn(⬅️) or btn(➡️) or btn(⬆️) or btn(⬇️)) and
	   not aim_cursor.active and
	   not bobber.active
	then
	 sine_y=player.y
	end
	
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

 --** clothes
 if player.clothes > 0 then
	 spr(player.clothes,player.x,sine_y+player.clothesoffset,1,1,player.flipimg)
 end
 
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
function find_item(img)
 for i in all(items.shop) do
  if i.img == img then
   return i
  end
 end
end

--* load data
function load_data()
 if dget(0) != 0 then 
 	day=dget(0) 
 end
 
 if dget(1) != 0 then 
 	weather=dget(1) 
 end
 
 if dget(2) != 0 then 
 	items.money=dget(2) 
 end
 
 index=3
 --** rods
 for i=1,6 do
  if dget(index) != 0 then
   local img=dget(index)
   local item=copy_object(find_item(img))
   if not has_item(img,"rod") then
	  	add(items.rod,item)
	  end
  end
	 index+=1
 end
 
 --** hooks
  for i=1,9 do
  if dget(index) != 0 then
   local img=dget(index)
   local item=copy_object(find_item(img))
   if not has_item(img,"hook") then
	  	add(items.hook,item)
	  end
  end
	 index+=1
 end
 
 --** baits
 for i=1,7 do
  if dget(index) != 0 then
   local img=dget(index)
   local item=copy_object(find_item(img))

   if not has_item(img,"bait") then
    item.amount=dget(index+1)
	  	add(items.bait,item)
   else
	   items.bait[i].amount=dget(index+1)
   end
  end
	 index+=2
 end
 
 --** tools
 for i=1,6 do
	 if dget(index) != 0 then
   local img=dget(index)
   local item=copy_object(find_item(img))

   if not has_item(img,"tool") then
	   if i == 1 then
	    item.amount = dget(index+1)
	    index+=1
	   end
	  	add(items.tool,item)
	  else
	   if i == 1 then
	    items.tool[i].amount = dget(index+1)
	    index+=1
	   end
  	end
	 end
	 index+=1
 end
 
 --** clothes
 for i=1,8 do
  if dget(index) != 0 then
   local img=dget(index)
   local item=copy_object(find_item(img))
   if not has_item(img,"clothes") then
	  	add(items.clothes,item)
	  end
  end
	 index+=1
 end
end

--* save data
function save_data()
 --** misc
 dset(0,day)
 dset(1,weather)
 dset(2,items.money)
 
 index=3
 
 --** rods
 for i=1,6 do
  if items.rod[i] then
	  dset(index,items.rod[i].img)
	 end
	 index+=1
 end

 --** hooks
 for i=1,9 do
  if items.hook[i] then
	  dset(index,items.hook[i].img)
	 end
	 index+=1
 end
 
 --** baits
 for i=1,7 do
  if items.bait[i] then
	  dset(index,items.bait[i].img)
	  dset(index+1,items.bait[i].amount)
	 end
	 index+=2
 end
 
 --** tools
 for i=1,6 do
  if items.tool[i] then
	  dset(index,items.tool[i].img)
	  if i == 1 then
 	  dset(index+1,items.tool[i].amount)
		  index+=1
	  end
	 end
	 index+=1
 end
 
 --** clothes
 for i=1,8 do
  if items.clothes[i] then
	  dset(index,items.clothes[i].img)
	 end
	 index+=1
 end
end

--* create item out of string-data
function create_item(data) 
 item={}
 for e in all(split(data,",")) do
  local key_value=split(e,"=")
  local key=key_value[1]
  local value=key_value[2]
  item[key]=value
 end 
 return item
end

--* set player direction
function set_player_direction(dx,dy)
 local active_cloth=items.clothes[items.active_clothes]
 if dx > 0 then
  player.img=4
  boat.img=5
  if active_cloth then
	  player.clothes=active_cloth.side
	 end
  player.flipimg=false
  boat.flipimg=false
  rod.xoffset=7
  rod.chargexoffset=-4
  rod.chargeyoffset=0
 elseif dx < 0 then
  player.img=4
  boat.img=5
  if active_cloth then
	  player.clothes=active_cloth.side
	 end
  player.flipimg=true
  boat.flipimg=true
  rod.xoffset=0
  rod.chargexoffset=4
  rod.chargeyoffset=0
 elseif dy > 0 then
  player.img=2
  boat.img=6
  if active_cloth then
   player.clothes=active_cloth.front
	 end
  player.flipimg=false
  boat.flipimg=false
  rod.xoffset=0
  rod.chargexoffset=0
  rod.chargeyoffset=4
 elseif dy < 0 then
  player.img=3
  boat.img=7
  if active_cloth then
	  player.clothes=active_cloth.back
	 end
  player.flipimg=false
  boat.flipimg=false
  rod.xoffset=7
  rod.chargexoffset=0
  rod.chargeyoffset=4
 end
end

--* reset bobber
function reset_bobber(fish)
 --* reset states
	bobber.active = false
	bobber.state=""
	bobber.fish=nil
	player.fishfight=false
 player.inputtimer=0
 player.inputdx=0
 player.inputdy=0
 
 spawn_waterring=true
	
	if fish then
		fish.moveduration[1]=fish.moveduration[2]
	 --** lose your bait
	 local bait=items.bait[items.active_bait]
	 bait.amount-=1
	 if bait.amount <= 0 then
	  del(items.bait,bait)
	 end
	 
	 sfx(-1)
	 sfx(8)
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
     sfx(2) 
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
  sfx(3)
		reset_bobber()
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
    if not sounds.beeper then
     sfx(14)
     sounds.beeper = true
    end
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
 
 --* create random fish objects on the map if...
 local all_fishdata=split(fishdata,"\n")
 local fish_objects={}
 for f in all(all_fishdata) do
	 add(fish_objects,new_fish(0,0,f))
	end
	
	local avail_fishes={}
	for f in all(fish_objects) do
	 local valid=0
	 --** have bait?
		for b in all(items.bait) do
		 if has_value(f.baits,b.img) then
			 valid+=1
		 end
		end
		--** have hook?
		for h in all(items.hook) do
		 if has_value(f.hooks,h.img) then
			 valid+=1
		 end
		end
		--** have weather?
  if has_value(f.weather,weather) 
  then
  	valid+=1
  end
    
  if valid == 3 then
	  add(avail_fishes,f)
  end
	end
		
 --** spawn fishes on spawnchance
 local spawnchance=2
 for y=1,maph/8 do
  for x=1,mapw/8 do
	 if #avail_fishes > 0 and flr(rnd(spawnchance)) == 0 then
		local new_fish=copy_object(avail_fishes[randbi(1,#avail_fishes)])
    new_fish.x=8*(x-1)
    new_fish.y=8*(y-1)
			 add(fishes,new_fish)
			end
  end
 end
end

function update_fish()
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
 --* the duck
	local duckx,ducky = get_spr_ind(duck.img)
	pal(color_new(1))
 sspr(duckx,ducky,8,8,duck.x,duck.y+6,duck.w,duck.h,duck.flipimg,true)
 pal()
 spr(duck.img,duck.x,duck.y,1,1,duck.flipimg)
end

-----------------------------
--* data for all fishes
fishdata=[[128;lemonnose;15;60;8;8;0.25;48,49,50,51,52,53,54;32,35,38;500;1,0,0,1,-1,0;120;300;200;fish;0,1,2,3,4;1
129;crimson sailor;18;75;8;8;0.25;48,49,50,51,52,53,54;32,35,38;550;0,1,-1,0,1,0;100;350;250;fish;0,1,2,3,4;1
130;skelington;15;50;8;8;0.1;49,50,51,52,53,54;32,35,38;400;0,1,0,-1;150;300;200;fish;3;1
131;goggle eye;20;100;8;8;0.25;48,49,50,51,52,53,54,54;32,35,38;600;1,0,0,1,-1,0,0,-1;200;400;200;fish;0,1,2,3,4;1
132;dark stripy;25;80;8;8;0.5;49,50,52,53,54;32,35,38;500;1,0,-1,0,1,0,0,-1,-1,0;100;300;150;fish;0,1,2,4;1
133;lemona;8;30;8;8;0.5;48,49,50,54;32,35;600;0,-1,0,1,0,-1,-1,0,1,0;120;400;200;fish;0;1
134;poison fina;25;125;8;8;0.5;48,49,50,51,52,53,54;32,35,38;600;0,-1,1,0,-1,0,1,0,-1,0,-1,0;100;300;300;fish;0,1,2,4;1
135;red reed;35;300;8;8;0.25;49,51,52,53,54;32,38;300;1,0,1,0,0,1,0,1;200;400;400;fish;0,1,2,3;1
136;lobster;50;900;8;8;0.1;48,49,52,53;32,33,35,36,38,39;800;1,-1,-1,0,1,1,1,0,0,-1;400;450;200;crustacean;0,2,3;2
137;red crab;30;250;8;8;0.25;48,49,52,53;33,38;500;0,-1,0,1,0,-1,1,0;300;300;150;crustacean;0,2,3;2
138;yellow crab;40;280;8;8;0.25;48,49,52;35,38;500;0,-1,0,1,0,-1,1,1;300;300;150;crustacean;0,2,3;2
139;shrimp;20;50;8;8;0.5;49,50,51;32,35;800;0,1,0,-1,1,0,-1,0,-1,0;100;500;100;crustacean;0,1,2,3,4;2
140;ayebal;60;450;8;8;0.6;48,49,52,53,54;32,33,35,36,38,39;400;0,1,1,0;100;300;100;fish;0,1,2,3,4;1
141;ragfin;25;200;8;8;0.75;49,52,54;32,35,38;300;1,0,1,1,1,0,0,-1;200;400;150;fish;0,2,4;1
142;lil krak;30;280;8;8;0.5;48,49,51,52,53,54;32,35,38;400;1,0,0,-1,-1,0,1,1;150;350;250;invertebrate;0,1,2,3,4;2
143;jellyfish;45;300;8;8;0.25;51,52,53,54;32,35,38;500;1,1,0,1,1,0,-1,-1,1,0;200;400;200;invertebrate;0,3;2
144;sunfin;50;550;8;8;0.5;49,50,53,54;32,33,38,39;600;0,1,1,1,0,-1,0,-1,-1,0;100;350;150;fish;0,1,2,3,4;1
145;frog;25;20;8;8;1;48,49,50,51,52,53,54;32,35,38;600;1,0,0,-1,-1,0,0,1,1,1;200;400;200;fish;0,3;2
146;viobelly;15;50;8;8;0.75;50,51,53,54;32,35,38;500;1,1,0,1,-1,-1,0,-1;150;350;100;fish;0,1,2,3,4;1
147;marble bass;25;300;8;8;0.25;48,50,52,54;35,36,38,39;500;1,1,0,1,-1,0,0,1,1,1,0,1;250;400;200;fish;0,1,2,3,4;1
148;brown moray;80;800;8;8;0.5;52,53,54;32,33,35,36,38,39;800;0,1,0,-1,1,0,-1,0,0,-1;150;450;150;fish;1,3;1
149;puffer;40;350;8;8;0.25;48,49,52,53,54;35,38;400;1,1,-1,-1,0,1,1,0;200;350;150;fish;0,1,2;1
150;beakhead;70;600;8;8;0.3;51,52,54;32,33,35,36,38,39;550;0,1,1,1,-1,-1,1,0;150;400;200;fish;0,1,2,3,4;1
151;snapper;90;900;8;8;0.6;52,53,54;36,39;600;1,1,0,1,-1,-1,1,0;200;450;150;fish;1,2,4;1
152;magner;11;60;8;8;0.7;48,49,50,51,52,53;32,35,38;400;1,0,0,1,-1,0;150;350;150;fish;0,1,2,3,4;1
153;pisk;25;80;8;8;0.4;48,49,50,51,52,53;32,35,38;400;-1,0,0,-1,1,0,1,1;150;400;250;fish;0,1,2,3,4;1
154;flaty;50;500;8;8;0.1;50,51,52,53;32,35,38;400;1,0,-1,0;220;450;300;fish;0,2,4;1
155;flounder;80;700;8;8;0.2;51,52,53;32,35,38;500;1,0,-1,0,-1,-1,1,1;250;400;250;fish;1,2,3;1
156;smarlin;60;450;8;8;1;48,49,50,51,54;35,38;700;-1,-1,1,-1,-1,1,0,1;250;400;150;fish;0,1,2,3,4;1
157;flyer;40;300;8;8;0.75;49,50,51,52,53,54;32,35,38;600;1,0,0,1,-1,0;180;250;200;fish;1,2,3,4;1
158;fire bass;75;500;8;8;0.4;48,49,50,51,52,53,54;32,33,38,39;500;1,1,0,1,-1,0,-1,-1,0,1;200;150;400;fish;0,1,2,3,4;1
159;wild chesser;55;375;8;8;0.6;48,49,50,51,52,53,54;32,35,38;600;0,1,-1,-1,0,-1;150;100;300;fish;0,1,2,3,4;1
160;dark lurker;30;150;8;8;0.7;48,49,51,52,53,54;32,35,38;500;0,1,0,-1;250;150;450;fish;2,3;1
161;paradiso;65;450;8;8;0.5;48,49,50,51,52,53,54;32,35,38,39;550;1,0,-1,0,-1,1,1,1;250;200;400;fish;0,1,2,3,4;1
162;globo;80;700;8;8;0.4;48,49,50,51,52,53,54;32,35,38;400;0,1,0,-1,0,1,-1,0;300;200;300;fish;0,1,2,3,4;1
163;small angler;60;400;8;8;1;52,53,54;38;600;-1,1,1,-1,0,1,1,0;200;200;500;fish;3;1
164;greel;80;600;8;8;1;48,49,50,51,52,53,54;32,35,38;600;1,-1,0,-1,1,1,0,-1;200;150;200;fish;0,1,2,3,4;1
165;scalar;50;400;8;8;0.5;48,49,50,51,52,53,54;32,35,38;400;1,0,0,-1,-1,0,1,1;250;200;300;fish;0,1,2,3,4;1
166;seastar;40;300;8;8;0.1;50,54;32,35,38;600;1,0,-1,0;150;200;500;invertebrate;0,1,2,3,4;2
167;seacucumber;70;600;8;8;0.1;49,54;35,38;500;1,0,-1,0;180;220;500;invertebrate;0,1,2,3,4;2
168;shell;50;450;8;8;0.1;48,49,51,54;32,35,38;400;-1,0,0,-1;100;200;400;invertebrate;0,1,2,3,4;2
169;clam;40;350;8;8;0.125;52,53,54;38;500;-1,0,0,-1;150;100;300;invertebrate;1,2,3,4;2
170;urchin;25;80;8;8;0.25;50,51,52,53,54;32,35,38;400;1,1,-1,-1;100;150;300;invertebrate;0,1,3;2
171;dark urchin;35;90;8;8;0.3;50,51,52,53,54;35,38;400;-1,-1,1,1;150;250;400;invertebrate;1,3;2
172;corals;45;120;8;8;0.1;54;32,35,38;300;0,-1,-1,1,-1,0;100;150;300;plant;1,3;0
173;seagrass;30;50;8;8;0.1;49,50,51,52,53,54;32,35,38;100;0,1;200;250;150;plant;0,1,2,3,4;0
174;seahorse;30;200;8;8;1.1;50,51,52,53,54;35,38;600;1,0,0,-1,1,1,-1,0,-1,1,1,-1,-1,0;150;500;150;fish;0,1,2,3,4;1
175;dark seahorse;40;250;8;8;1.25;52,53,54;38;650;1,0,0,-1,1,1,-1,0,-1,1,1,-1,-1,0;100;500;150;fish;1,2,3,4;1
176;sunny stripper;60;850;8;8;0.5;49,52,54;35,38;500;1,1,0,1,-1,-1,0,-1;150;300;150;fish;0,2,4;1
177;sapphire bass;55;700;8;8;0.4;51,52,53,54;35,38;550;0,-1,1,0,1,1,-1,1,-1,0,0,1;125;350;150;fish;1,2,4;1
178;trout;60;750;8;8;0.6;48,49,50,51,54;32,35,38;400;1,0,0,1,-1,0,0,-1;150;300;200;fish;0,1,2,3,4;1
179;velvet discus;35;380;8;8;0.25;49,50,54;35,38;500;1,1,0,1,-1,0,-1,-1;125;350;150;fish;1,3,4;1
180;creepcrawler;65;750;8;8;0.6;50,51,52,54;32,33,35,36,38,39;550;-1,0,1,-1,0,1,-1,-1;150;450;200;fish;3;1
181;gloomeel;100;950;8;8;0.75;51,52,54;33,36,39;500;-1,0,1,1,0,-1,-1,1,0,1;125;500;150;fish;3;1
182;ruby drop;30;250;8;8;0.5;49,50,51,52,53,54;32,38;600;1,0,-1,0,1,0,-1,0,0,-1;150;300;100;fish;0,1,2,3;1
183;rusher;55;450;8;8;0.75;50,51,52,53,54;32,35,38;400;1,1,-1,0,-1,-1,1,-1;200;350;200;fish;0,1,4;1
184;langolier;50;400;8;8;1;52,53,54;38;500;0,-1,-1,0,1,1,-1,-1,0,-1;160;400;150;fish;3,4;2
185;flame snail;70;680;8;8;0.1;51,52,53,54;32,33,35,36,38,39;500;0,1,1,0,-1,0,0,-1,1,1;100;600;250;invertebrate;1,2,4;0
186;blood snail;78;700;8;8;0.2;51,52,53,54;32,33,35,36,38,39;550;0,-1,1,-1,-1,0,0,-1;120;500;200;invertebrate;1,3,4;0
187;brainbubb;50;50;8;8;0.25;54;38;350;1,0,-1,0,1,1;100;400;150;invertebrate;1,3;1
188;blooder;90;850;8;8;0.6;50,52,54;35,39;500;-1,0,-1,1,1,-1,0,1;150;500;200;fish;0,1,3;1
189;yellowsub;50;400;8;8;0.25;49,51,52,54;32,35,38;600;1,0,-1,-1,1,1,0,1;120;400;100;fish;0,1,2,4;1
190;alvis;80;950;8;8;0.75;51,53,54;33,36,39;400;1,1,0,1,1,-1,-1,0,0,-1;150;300;180;fish;0,3;1
191;durexa;15;10;8;8;0.1;48;33;150;1,0,0,-1;150;200;180;fish;3;1
192;catfish;200;15000;16;8;0.6;52,53,54;34,37,40;600;-1,0,1,1,-1,-1,0,-1,1,-1,0,1,1,0;450;150;200;fish;0,3;1
194;eerie snouter;220;20000;16;8;0.5;49,52,54;34,37,39,40;500;1,1,0,1,-1,0,1,-1,0,-1;500;200;150;fish;0,2,4;1
196;big bass;180;10000;16;8;0.75;48,49,50,51,52,53,54;33,34,36,37,39,40;550;1,1,0,1,1,0,-1,0,0,-1,0,1;450;150;120;fish;0,1,3;1
198;squid;220;15000;24;8;0.6;52,53,54;34,37,40;600;1,0,-1,0,0,1,0,-1,1,1,-1,-1;500;200;180;invertebrate;1,4;1
201;happy moji;150;8000;16;8;0.5;52,53,54;39,40;500;0,-1,-1,-1,0,1,1,1,1,0,-1,0;400;100;100;fish;0;1
203;ray;200;10500;16;8;1;53,54;34,37,40;600;1,0,-1,0,-1,-1,1,-1,0,-1;500;150;100;fish;0,3;1
205;oarfish;350;30000;16;8;0.75;52,53,54;37,40;500;0,1,1,1,0,1,0,-1,1,-1;400;200;180;fish;3;1
207;toxic blash;80;1000;8;8;1;53,54;37;400;1,-1,-1,1,1,1,-1,-1;500;150;150;fish;0,4;1
208;pale gnathic;275;20000;16;8;0.5;51,53,54;34,37,40;550;0,1,1,0,-1,0,0,-1,1,0;500;200;100;fish;0,1,2;1
210;koopator;150;20000;16;8;0.25;53,54;34,40;700;-1,-1,0,-1,1,1,1,0,0,1;450;250;180;fish;0,1;2
212;sprinkler;210;18000;16;8;0.5;53,54;33,34,39,40;500;0,1,1,0,0,-1,-1,0;400;150;150;fish;0,1,3;1
214;carp;180;20000;16;16;0.6;48,49,50,51,52,53,54;34,37,40;600;1,0,-1,0,-1,-1,0,1,1,-1;350;200;200;fish;0,1;1
216;blobfish;150;10000;16;16;0.25;54;39,40;400;-1,0,0,-1,1,0,-1,0;450;250;80;fish;3;1
218;dolphin;200;40000;16;8;1.1;53,54;37,40;600;1,0,-1,-1,-1,1,-1,0,1,-1,1,1;550;100;fish;0;1]]

--*debug
--fishdata="128;lemonnose;10;50;8;8;0.1;48,49,50,51,52,53;32,35,38;200;1,0,-1,0,0,1;120;300;200;fish;0,1,2,3,4;1"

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
 local money=ceil((size+weight)/100)
 local type=_data[15]
 local weather=split(_data[16],",")
 local anim=_data[17]
 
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
  weather=weather,
  anim=anim,
 }
 
end


-->8
-- map

function init_map()
 camx=0
 camy=0
 maptimer=0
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
  menucat={"rod","hook","bait","tool","clothes","shop","fish"},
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
 
 blackscreen={
  active=true,
  h=127,
  spd=-2,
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
  sfx(4)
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
 	
 	--** reset on new day
 	if blackscreen.active then
	 	sfx(10) 
 		day+=1 
 		blackscreen.spd=-2
	 	for f in all(items.fish) do
		 	items.money+=f.money
	 	end
	 	items.fish={}
	 	init_fish()
	  save_data()
 	else
	  sfx(7)
 	end
 end
 
 --* new fish menu
 --** close the new_fish_menu
 if btnp(🅾️) and
			 new_fish_menu.active
 then
 	new_fish_menu.active=false
  sfx(7)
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
  sfx(7)
		fishing_options.active=false
	end
 
 --** menu navigation
 if fishing_options.active then
 
  --*** back to menu
	 if btnp(🅾️) then
    fishing_options.layer="menu"
		  fishing_options.errormsg=""
    sfx(7)
	 end
	 --*** menu navigation
  if fishing_options.layer=="menu" then
   --**** up/down
	  if btnp(⬇️) then
	   sfx(16)
	   fishing_options.menucatindex+=1
		  fishing_options.errormsg=""
	  end
	  if btnp(⬆️) then
	   sfx(16)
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
    sfx(6)
	   if #items[fishing_options.menucat[fishing_options.menucatindex]] > 0 then
     fishing_options.layer=fishing_options.menucat[fishing_options.menucatindex]	    
 		  fishing_options.errormsg=""
 		 else
 		  fishing_options.errormsg="no items available"
    	sfx(3)
	   end
	  end
	  
	 else
 	 --**** right/left
	  if btnp(➡️) then
	   sfx(16)
	   items["active_"..fishing_options.layer]+=1
		  fishing_options.errormsg=""
	  end
	  if btnp(⬅️) then
	   sfx(16)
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
        
        --***** add 1 to amount if exist
        if i.amount != nil then
         if (i.max != nil and i.amount < i.max) or
            i.max == nil   
         then
          if i.amount < 99 then
           i.amount+=1
		        	sfx(5)
		 		      items.money -= item.cost
										 --***** calc fish max (bucket)
										 for i in all(items.tool) do
										 	if i.img == 26 then
										 		items.fish_max = i.amount * 5
										 	end 
										 end
										else
					     	sfx(3)
			  		    fishing_options.errormsg="maximum reached!"
										end
									else 
				     	sfx(3)
		  		    fishing_options.errormsg="maximum reached!"
									end
        else
        	sfx(3)
	  		    fishing_options.errormsg="have you already!"
	  		   end
       end
      end
      
      if not have_item then
      	sfx(5)
	      items.money -= item.cost
	      local new_item=copy_object(item)
	      add(items[item.cat],new_item)
	     end
	    else
     	sfx(3)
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
			 not ondock and
			 not info_box.active
	then
  sfx(17)
		fishing_options.active=true
 end
 
 --** end the day
 if btnp(❎) and ondock and
    not info_box.active 
 then
 	blackscreen.active=true
 	sfx(9) 
 end
 
 if blackscreen.active 
 then
		blackscreen.h+=blackscreen.spd 	 
		if blackscreen.h < 0 then
		 blackscreen.active=false
		 blackscreen.h=0
		 blackscreen.spd=2
		end
 	if blackscreen.h >= 128 then
	 	info_box.active=true
	 	blackscreen.spd=0
		 rain={}
		 snow={}
		 weather=randbi(0,4)
	 	info_box.col=5
	 	local moneytotal=0
	 	for f in all(items.fish) do
		 	moneytotal+=f.money
	 	end
	 	info_box.title="you end day "..day		
	 	info_box.text1="you caught "..#items.fish.." fishes"
	 	info_box.text2="money earned: ".. moneytotal 
 	end
 end
end


function draw_hud()
 --* aim cursor
 if aim_cursor.active then
  spr(aim_cursor.img,aim_cursor.x,aim_cursor.y)
 end
 
 --* days
 print("\^o5ff\f7day "..day,2+camx,2+camy,7)
 
 --* money
 spr(15,camx+30,camy+1)
 print("\^o7ff\f9"..items.money.."g ",camx+40,camy+2)

 --* fishes
 spr(13,camx+70,camy+1)
 print("\^o1ff\f7"..#items.fish.."/"..items.fish_max,camx+80,camy+2)
 
 local weatherx=camx+115
	local weathery=camy+1
  --* weather
 if has_item(24,"tool") then
		weatherx=camx+80
		weathery=camy+10
 end 
 spr(weather+8,weatherx,weathery)
 
 --* sonar map
 if has_item(24,"tool") then
	 rect(camx+93,camy+1,camx+126,camy+18,7)
	 for i,f in pairs(fishes) do
	  rect(camx+94+f.x/8,
	  				 camy+2+f.y/8,
	  				 camx+94+f.x/8,
	  				 camy+2+f.y/8,
	  				 8)
	 end
  rect(camx+94+player.x/8,
  				 camy+2+player.y/8,
  				 camx+94+player.x/8,
  				 camy+2+player.y/8,
  				 11)
 end
 
 --* new fish menu
 if new_fish_menu.active then
  local fish=new_fish_menu.fish
  rectfill(camx+0,camy+42,camx+127,camy+86,new_fish_menu.col)
  print("\^o1ff\fbyou caught a fish!",camx+28,camy+46,7)
  print("name: "..fish.name,camx+28,camy+58,7)
  print("weight: "..fish.weight.."G",camx+28,camy+68,7)
  print("size: "..fish.size.."CM",camx+28,camy+78,7)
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
		  
	   --**** show item names
		  if index==active_index then
		   if item.amount != nil then
						print("\^o1ff\f7 ( "..item.amount.." )",camx+64,camy+120,1)		   
		   end
		   if item.desc != nil then
 				 print(item.desc,camx+40,camy+112,1)
		   end
				 print("\^o1ff\f7"..item.name,camx+40,camy+120,1)
				 if fishing_options.layer == "shop" then
 				 print("\^o1ff\f7 "..item.cost.."g",camx+100,camy+120,1)
				 end
				 --**** show max fishes
				 if fishing_options.layer == "fish" then
 				 print(#items.fish.."/".. items.fish_max,camx+100,camy+3,7)
 				 spr(13,camx+90,camy+3)
 				 print(item.weight.."G "..item.size.."CM "..item.money.."g" ,camx+40,camy+112,1)
				 end
		  end
		 end
		end
		
	 --** selection box - menucat
  local index=fishing_options.menucatindex
  rect(camx+2,camy+(index*8)+(index*2),camx+34,camy+(index*8)+8+(index*2),11)
  
  --** error message
  if fishing_options.errormsg != "" then
	  local yoffset=112
   if fishing_options.layer=="menu" then
    yoffset=118
   end
   rectfill(camx+39,camy+yoffset-1,camx+120,camy+yoffset+5,0)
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
	 			not info_box.active and 
	 			not ondock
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
		elseif ondock then
			print("\f0❎\f1 TO END THE DAY",2+camx,120+camy,1)
		end
	end
	
	--* black screen (on end day)
 if blackscreen.active then
  rectfill(camx,camy,camx+128,camy+blackscreen.h,0)
	 spr(14,camx+2,camy+117)
 end
 
 --* info box
 if info_box.active then
	 rectfill(camx+0,camy+42,camx+127,camy+86,info_box.col)
	 rect(camx+1,camy+43,camx+126,camy+85,6)
	 local text1_x=64 - (#info_box.text1*2)
	 local text2_x=64 - (#info_box.text2*2)
  local title_x=64 - (#info_box.title*2)
	 print("\^o7ff\f8"..info_box.title,camx+title_x,camy+48,7)
	 print(info_box.text1,camx+text1_x,camy+64,7)
	 print(info_box.text2,camx+text2_x,camy+72,7)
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

--* make a copy of a table
function copy_object(value)
	if type(value) != "table" then return value end
	local copy={}
	for k,v in pairs(value) do
	 copy[k]=copy_object(v)
	end
	return copy
end
 
--* aabb collision
function aabb(obj1,obj2,offset) 
 return(
  obj1.x + offset < obj2.x + obj2.w - offset and
  obj1.x + obj1.w - offset > obj2.x + offset and
  obj1.y + offset < obj2.y + obj2.h - offset and
  obj1.y + obj1.h - offset > obj2.y	+ offset 
 )
end
__gfx__
000000000000000000f7ff0000f7ff0000f7ff000000000049999994499999949a0aa0a90007700000077000009999a000077000001110001775711000a77a00
00000000008888000f1ff1f00ffffff00ffff1f0000000004222222442222224a000000a0076667000766670099a00000076667001110000166561110a9999a0
00700700820000280edffde00ffffff00ffffdff000000004111111441111114000aa000076777670767776799a00900076777671111101111111111a944449a
00077000800220080ffffff00ffffff00ffefff0499999944244442442444424a0a77a0a666667666666676699009a9066666766101111101777777194aaaa49
00077000800220080ff11ff00ffeeff00ffff100411111144244442442444424a0a77a0add6666d0dd6666d099000900dd6666d01111111017dd6d7194999949
00700700820000288dfeefd88dffffd8088dfff0999999994111111441111114000aa000000000000000000099a0000000070007111110111766667194999949
0000000000888800ff8888ff88888888088888ff444444444999999449999994a000000a606070706d06d0d6099a0000070007000100100017dd6d7109444490
0000000000000000ff2222fff222222f028888ff2222222002444420444444449a0aa0a970706060066d0d60009999a000070007000000001777777100999900
00640000006d00000068000000630000006e000000690000000000000077700000000000000008200555555002dddd2000500500000000000000000000000000
00640000006d00000068000000630000006e0000006900000000000000676600555555550000b300511111152405054200d00d00000000000000000000000000
007040000070d00000708000007030000070e000007090000000000000dddd0058c8cc56000b3000510000152465654201d55d102e0000e220000002002e0000
006048650060d16500608265006039650060e96500609d6500000000006665005cc8c8513baab300d555555d540606450d5565d002e22e200000000000022ee0
006048800060d11000608220006039900060e99000609dd0000000000000100058cccc56b0d0db006ddddd560449944005856950000000000000000000000000
00702000007020000070200000702000007020000070200000000000000d10005ccc8c51b6060b00666776d54060606405156150000000000000000000000000
006002000060020000600200006002000060020000600200000000000005100055555556b060db00d667766d4656565401556510000000000000000000000000
0070020000700200007002000070020000700200007002000000000000060000111111113baab3000dddddd0444444440111d110000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000005dddd50000000000000006000022000000bb000000bb00000000000
0000000000000000000005000000000000000000000008000000000000000000000009005535585550000005005555500044940000033000000330000bbbbb00
00000600000005000000060000000d000000080000000d0000000a000000090000000a00055115500000000000000050424494240003300000033000b3333300
00000600000006000000060000000d0000000d0000000d0000000a0000000a0000000a00000000000000000000000000442222440000000000033000b3000000
000605000000060000000600000d080000000d0000000d00000a090000000a0000000a0000000000000000000000000099444499000000000003300030000000
0000510000600500060005000000820000d008000d0008000000940000a009000a00090000000000000000000000000000999900000000000000000000000000
00000000000551000500010000000000000882000800020000000000000994000900040000000000000000000000000000000000000000000000000000000000
0000000000000000005650000000000000000000008d80000000000000000000009a900000000000000000000000000000000000000000000000000000000000
0000000000000f00000000000000000000000000001000100000000000000000000000000050050000500500006776000067760000000d670000000000000000
0e0000000400090000000000000aa0000000300000010100004442000000000000000000005d55000055d5000d6776d00d0000d0000066110000000000000000
02000000090090000004a900009a7a000003030000055000049944400000000000000000000330000003300061166116d000000d000066110000000000000000
0072e0000400000000499a00009aaa00bbaaab311128821109aa94400000000000000000003bb300003bb30061166116d000000d000066dd0094490000009940
0000022e0002ed00024a99000099aa00113111330088780009aa9420000000000000000003bba350053abb306dd66dd6d000000d000066660040040000004000
00072e000000002002444400009999000030030001887811049944400000000000000000031bb300003bb13006611660000000000000d6610944449000049440
02e002e009f9000400000000000000000300300010288200004442000000000000000000333000300300033300d11d000000000000000dd10444444000000000
00000000000004900000000000000000000000000028820000000000000000000000000030000003300000030000000000000000000000000044440000000000
ccccccccccc5d6ccccccccccc5d6cccccccccccccccc4cc4c4c4ccc4c4cc4cc4cccccc4cccccccc3ccccc33cccccccccc1c1cc1cb333333333b3333333333333
cccccccccc5667cccccc5dcc5dd76c5ccd1dcccc4c4cbcbbc4cbc4cbc3ccbccbcc4ccc4cc3cccccccccc3333cbccccccc1c1cc1c433b33b333b333b33b333b33
ccccccccc55d665cccc5d6cc5d5d5c1ccccccddcbcbc3c3bcbc3cbc3cbc43bc3cc3cccbccc3333ccc3cccbbccccccbcccc1cc1cc24333333333333b33b333b33
ccccccccc5ddddd5cc5d775c15551ccccccdcccc3cbc33cbb3c3c3c3cbc433c3cc3ccc3c33333333ccc3ccccccc3cccccccccccc1244433b3333333333333333
ccccccccc155dd55c5d666dcc115dcccdcccccdc3c3bc3cbb3c3c3c3c3c3b3bccccbcc3c33333333cc333c3cccccccccccccccccc1222433b3b33b3333b3b3b3
cccccccccc111111c55ddd5ccc5d76cccc1ccd1dc333c3c3b3b3b3bcbcb3c3bcbcc3cccbba3333abcccbcccccccccccccccccccccc111243b33b3b3333b3b33b
cccccccccc11111cc111111cccc55dccccdcccccc333b33333b333bcc33bc3b3bcccbcc311baab113ccccc3cc3cccc3cccccccccccccc1223333333bb3333333
ccccccccccc111cccc1111ccccc111ccccccdccccb3333333b33333bc33333333ccc3cc33c1111cccccccccccccccccccccccccccccccc11333333b33b333333
33b333b344244244c3b333b33c333333cccccccc3bcccccccccccccccc3333ccb333333300000000000000000000000000000000000000000000000000000000
33b3333b44244244c333333b3333c333c33ccc3ccccc3cc39ccccccccee3ee3c3337333b00000000000000000000000000000000000000000000000000000000
b3333b3344244244c4333b333c33b3c3cc3c3b3cc33bcbcc42cc9ccc3ed2de333379733300000000000000000000000000000000000000000000000000000000
3b333b3399299299c2233333333c33333cc3ccc3c3c3c3ccc4cc4ccc332923333337333300000000000000000000000000000000000000000000000000000000
3333333322122122c1133333c3b33ccc3ccc3c3ccccc333c44424ccc3ed2de33333333ed00000000000000000000000000000000000000000000000000000000
333333b314211111cc3333b333333333cc33b3ccccc3b333cc222424bee3ee3b3c333e9d00000000000000000000000000000000000000000000000000000000
333b33b314211111c33333b333cb3c3cc33c3c333bcc3c3cc1111111133333b1c9c33dd300000000000000000000000000000000000000000000000000000000
33b33333c11ccccc3333333333333c33cc3ccc3bc3cccccc1cccccccc1baab1c3c3b333300000000000000000000000000000000000000000000000000000000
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
0000000000006000000000000065650000000000000000000000566d00d00000e820200082000028a900009a028888000eeef000000000800442000000c7cd00
00060000000650000000000005d5d00600065650000000000056555000d20000080202002020020290900909080000002666ef00000008004a9422200c0000c0
00055500008888000607070508888060006565000005500003bbbb05055e882000820208208fe80290a77a090188888067766ee000008220499499020d0700d0
00bb3b3602288886771616d58a98886011c1c1c001a7aa00313baaad000022e288f8f8f228e88e829a7aa7a90eefefe871776ed5928e28004442004101000010
0a13b33002a28dd0606d6dd0299822d0181d1d1d09955995333bbbb51800028228e8e8e2088888800aaaaaa00020208e67766d252222e22000929090161d1d1c
033b3b35022dd225665616d528822250011d1d1d0099990033353b05228ee820008202081288882149aaaa9400202088666dd2200100180000424090d1c1c176
0050050000222200750707050222200500560050000550000505000002222220080202000122221004999940020008e02ddd2200002002000421400460717170
00000000000606000000000005005d00000000000000000000000000000d5d00e820200010100101404004040000088002222000002000800902044201606060
0000000ab30aa03b0000000000000000044944a40200402000000000000566700000000000060000000000000049400000d000000000000000000000009a0000
0aaa0aa9303bb303000000660d5d5500002249490044940000005d00ddddd00600000000000670060005d0000433349000d5500d0007000000080000009aa000
9999999013baab310ded06561111c1c0000004a92449494400e2e00525c5d5d5007700d700effe05045425d031bbbb390cccccd500077007000880000879790a
a1add90000bbbb00d1ddd550181c611a00009a99049199400a2e2ee1025d5d50885555700cffffd54199422d3ba444b3717777710c11116000a77a0881989890
99955900b03aa30b2d2d25501111cc190aa94a4024499f40a122ee10555d5d55cc6776702efe5f5529aa944531a344bbc6c6c6c1028888d0091aaa8088898980
aaa999a03b3333b30222015111c611c99919a4900df4ffd49992205500110105005050d702ee2e054199422d33bbb3390cccccd500066006099aa98008989802
0999599a33300333000000110d11c15000949900f0dffd0090001000001001000000000000222201045425d00433349000d5500d000700000089990800000000
050500093100001300000000005d5d009999400000f40f00000000000000000000000000000510000005d0000049400000d00000000000000008900000000000
00000000000000000000000000090000003300000000000700020000000000000d1d1d1000000000090f90f005001050000000000030b0000490a0000d110000
000000d1000000000666d00000020000003b00000050005000020002000000005d5d5d5d005d0000f01f1f0900101500000820000b00b000422a000011110000
0000001000ddea00667776d0004400000003220005505700002d2de0004040405656565d0565d1100f95519050dd51000802200833030000000940000001d000
00d66d100ee7900a6177766406244200000033430757500022ded00004242424165656550677d1100551f5ff05dd5550220020823000b30000249a0000dd1100
019d1110d0ee9aa966777664000404290000002361565000002d20009a9292921d6565d10676d110ff5f1510015551050288222003b00033004940000011d00d
011110d0ddee990a566666d060644449000244b36656500000d02e004922424205d5d5d006765100015559f01015501000228200003bbb0000249a0400dd1d01
000100110020200004d6d40044449429033b3b3d0550560002e002d0042424200151d1500565510000ff1f0f050155000000820000000330000940090001100d
00000000000000000044400004229200316663d000500056020000020000000000111100005510000f0f0f00500050500000220000000030000029200000d1d0
00000000006000000000000000567655000822200011611000000056000d500d00000000000000000000000000c77c00000000000000000055675650000d0000
000aaa000055000600000000012dd210082200000d165d100000088100d500d00442000000000000000000000c0000c000220000000000000ddddd55006060dd
07a799050c77c0d500d1d100ddedeed50ddd10880d100000088e88250555505044442e00090000000e000000c00dd00c0888800809000000d1dee22100707100
a197a9a9c8dddc505935345dd8e7ee50ddd7d8000516161d81e882210b33b330756942e00400000001000000d027ed0d818e888000905006222222e2016007d0
97977959d11d1d5066776761deeeee505add52820000006d8ee822503abb3b300011942e99aa000088ee000010ed2e012288222000aa999506700122d0060177
07977905011110d50534350d0dedeed555551200019166152222220033333050001194221999a9009888e800c00ded0c022220020999400000662222d0017786
009900000500500d00500500002dd20001510022d111115005005000011000d06575942244499999222888880c0000c0005500000994000000552211000d0676
00000000000000000000000000005550020220005d5d5d00000000000055000544442220000000000000000000c1dc00000000000000000005500000000d0000
0000000000000000000055656500000000006565000000dd000220000000000049942220000005656500000000011000066d0000028994000000000000008000
002444244242220000022e222e2000000005d5d5d0000d500022220004d1009942044400000aaa7aa00000dd0001110077760000280000000000000000080008
244924499424444d02e2222ddd2200d50bb3423b4b00d51002449494994449440000044000aa7aa7a7aa5d500001110677760000242424240000000000228e82
4144494444949225021912d5522e2550b313ddddddb555004999aaaaaa994442022200000a919aadda7a510000d55677777000004dddcdcd2424000081828d20
44494449942222d6012122155d212500333677776635d6009499999aaa94492222022220099999d5599951000d55677777600000776ddcccdddc242022d2d280
9442222222d6660001121111111115d003343434230055d0024949449944449990044000000099999940d5d05d67777777650000161644dccccddcd220100d21
0900dd666d000000001111111111005d00051005100000550022220004d10044444004400004999994000050d677777776d55d511667766ddcdccdcd00010100
00994000000000000000110001000000000000000000000100022000000000022222000000005105100000050000000000000000000000200000000000000000
00000066666000000000028e22282000000000d5d5ddd0000000000000000000000000000000000000000006776c000000000000000000000000000000000000
000065555000000000002828888e8200000005555551000d0000009a9a0000000000000000000000000006cccc0000cc00000000000000000000000000000000
0065553355500006000228e2228222800009949a9494005500000a9a900000000000deeeeee0000000066ccccdcccdd100000000000000000000000000000000
05555335333350550aa2822882222820004429949a994550000099a9a9000000000de6eee6ee00000ccccdddddddd11000000000000000000000000000000000
5513355dd5ddd550919994949944420004142949499445d00009bbbbb990000000deeeee6776e000cc0ddd111111110000000000000000000000000000000000
55d5ddd66dd666dd9944994944949a00022424494442215d00b33b3b333b00000deeeeeee6eee700111111110000051000000000000000000000000000000000
0000267766d000060004a900000099a000222222222000000b33b3b3b3b3000ad1eeeeeeeee16ee0000000511000005500000000000000000000000000000000
0d667776dd000000000049aa0000499a0000510011550000b5333b3b3b333aa9eeeeeeee7e7e77e0000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000051524222423b3990eedeeeeeed2eeee0000000000000000000000000000000000000000000000000
0000000000000000000000000000000000000000000000005554949494444aa0ee1deeeedd1eeed0000000000000000000000000000000000000000000000000
000000000000000000000000000000000000000000000000944949494942009a222ddddddd2eed20000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000090249494929000002dd21111212ddd20000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000002222222000002221deeeed1d2200000000000000000000000000000000000000000000000000
0000000000000000000000000000000000000000000000000000022002000000002dd222ddd20000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000020000000000000000000000000000000000000000000000000000000000000000000000000
__label__
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000011100000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000177710000000000000000000000000000000000000000000110000000000000000000000000000000000000000000
00000000000000000000000000000000000177d10000000000000000000000000000000000000000001771000000000000000000000000000000000000000000
100010001000100010001000100010001001ddd11000100010001000100010001000100010001000117771001000100010001000100010001000100010001000
00000000000000000000000000000000000511150000000000000000000000000000000000000000017771000000000000000000000000000000000000000000
00100010001000100010001000100010001055500010001000100010001000100010001000100010017771100010001000100010001000100010001000100011
00000000000000000000000000000000000000000000000000000000000000000000000000000000017771000000000000000000000000000000000000000000
10101010101010101010101010101010101011101010111010101010111010101011111110101011117771111010101010101010101010101010101010101011
01000100010001000100010001000100010177710101777101000101777101001177777771100117777777777100010001000100010001000100010001000100
10101010101010101010101010101010101177711011777110101011777110117777777777711017777777777110101010101010101010101010101010101011
00010001000100010001000100010001000177710001777100010001777100177777777777771016666677677101000100010001000100010001000100010000
10101010101010101010101010101010101177711011777110101011777111777711111117777151116661111510101010101010101010101010101010101011
01010101010101010101010101010101010177710101777101010101777101777155555551777105516661555101010101010101010101010101010101010100
10101010101010101010101010101010101177711011666110101011777111677110101015111510116661101010101010101010101010101010101010101011
01010101010101010101010101010101010177710101666101010101666101666611110101555101016661010101010101010101010101010101010101010100
111011101110111011101110111011101111667111116661111011116661151dd66661111110111011d661101110111011101110111011101110111011101111
0101010101010101010101010101010101016661010166610101010166d1011ddddd66666111010101dd61010101010101010101010101010101010101010100
101110111011101110111011101110111011666110116dd110111011ddd110511dddd6666666101111ddd1111011101110111011101110111011101110111011
01010101010101010101010101010101010166610101ddd101010101ddd10105511dddddddddd10101ddd1010101010101010101010101010101010101010100
111111111111111111111111111111111111d6611111ddd111111111ddd1111115511111dddddd1111ddd1111111111111111111111111111111111111111111
010101010101010101010101010101010101d6610101ddd101010101ddd1011111055555111ddd1101ddd1010101010101010101010101010101010101010100
111111111111111111111111111111111111dd611111ddd11111111dddd111ddd1111111551ddd1111ddd1111111111111111111111111111111111111111111
c101c101c101c101c101c101c101c101c101ddd1c101dddd1101c11dddd1c1dddd11c101c11ddd11c1ddd101c101c101c101c101c101c101c101c101c101c100
111111111111111111111111111111111111ddd11111ddddd1111dddddd1151dddd111111dddd15111ddd1111111111111111111111111111111111111111111
11c111c111c111c111c111c111c111c111c1ddd111c51dddddddddd1ddd11151ddddddddddddd1c111ddddddd1c111c111c111c111c111c111c111c111c111cc
111111111111111111111111111111111111ddd1111151dddddddd11ddd111151ddddddddddd1511151dddddd111111111111111111111111111111111111111
c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1ddd1c1c1c511ddddd151ddd1c1c1511ddddddd1151c1c151ddddd1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1cc
111111111111111111111111111111111111ddd11111115511111515111511111551111111551111111511111511111111111111111111111111111111111111
c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1ddd1c1c1c1c1555551c15551c1c1c1c5555555c1c1c1c1c1555551c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1cc
1c111c111c111c111c111c111c111c111c11ddd11c111c111c111c111c111c111c111c111c111c111c111c111c111c111c111c111c111c111c111c111c111c11
c1c1c1c1c1c1c1c1c1c1111111c111c1111dddd1c1c1c1c1c1c11111c1c1c1c1c1c1c1c111c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1cc
111c111c111c111c111177777717771ddddddd15111c111c11117771111c111c111c1117771c111c111c111c111c111c111c111c111c111c111c111c111c1111
c1c1c1c1c1c1c1c1c11777777717771ddddddd11c1c1c1c1c1c17771c1c1c1c1c1c1c117dd11c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1cc
1c1c1c1c1c1c1c1c117777777717771dddddd15c1c1c1c1c1c1177711c1c1c1c1c1c1c1ddd1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c11
c1c1c1c1c1c1c1c1c177771111511151111115c1c1c1c1c1c1c17771c1c1c1c1c1c1c1511151c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1cc
1c1c1c1c1c1c1c1c117771555515551555555c1c1c1c1c1c1c1177711c1c1c1c1c1c1c15551c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c11
c1c1c1c1c1c1c1c1c17771c1c1c1c1c1c1c1c1c1c1c1c1c1c1c17771c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1cc
1c1c1c1c1c1c1c11117771111c11111c1c1c111111111c1c1c1177711c11111c1c1c1c11111c1c111c1c1111111c1c1c1c1c1c11111c1c111c1c1c1c1c1c1c11
ccc1ccc1ccc1cc177777777771177711ccc11777777711c1ccc17771117777711cc1cc177711c177711177777711ccc1ccc111777771117771c1ccc1ccc1cccc
1c1c1c1c1c1c1c16777767777117771c1c1777777777771c1c11777177777777711c1c17771c11777177777777711c1c1c11777777777177711c1c1c1c1c1c11
c1ccc1ccc1ccc116666666666116671cc177777777777771c1c1777777777777771cc117771cc17777777767777711ccc11777777777777771ccc1ccc1ccc1cc
1c1c1c1c1c1c1c51116661111516661c17776111111177661c1177777711117777711c17771c1177776611116777711c1c17777111177777711c1c1c1c1c1c11
ccccccccccccccc5516661555c16661c17761555555516661cc17777115555177771cc16661cc16666115555166771ccc16777155551777771cccccccccccccc
1c1c1c1c1c1c1c1c1166611c1c16661c16661c1c1c1c51115c117777151c1c5167711c16661c116666151c1c5166611c1166615c1c151666611c1c1c1c1c1c11
ccccccccccccccccc16661cccc16661c1d666111ccccc555ccc166615cccccc16661cc16661cc166615cccccc16661cc166615cccccc516661cccccccccccccc
1c1c1c1c1c1c1c1c1166611c1c16661c51d6666611111c1c1c1166611c1c1c1166611c166d1c1166611c1c1c1166611c16661c1c1c1c11d6611c1c1c1c1c1c11
ccccccccccccccccc16661cccc16661cc1ddd66ddddd111cccc16661ccccccc16661cc16dd1cc1dd61ccccccc166d1cc1d661cccccccc1dd61cccccccccccccc
1c1c1c1c1c1c1c1c1166611c1c16dd1c1511ddddddddd7711c1166611c1c1c11d6611c1ddd1c11ddd11c1c1c11ddd11c1dd61c1c1c1c11ddd11c1c1c1c1c1c11
ccccccccccccccccc1d661cccc1ddd1ccc5511dddddddddd1cc166d1ccccccc1dd61cc1ddd1cc1ddd1ccccccc1ddd1cc1ddd1cccccccc1ddd1cccccccccccccc
cc1ccc1ccc1ccc1cc1dd611ccc1ddd1ccc1c5511111dddddd111ddd1cc1ccc11ddd1cc1ddd1cc1ddd11ccc1cc1ddd11c1ddd1c1ccc1cc1ddd11ccc1ccc1ccc11
ccccccccccccccccc1ddd1cccc1ddd1cc111cc55555111ddd1c1ddd1ccccccc1ddd1cc1ddd1cc1ddd1ccccccc1ddd1cc1ddd1cccccccc1ddd1cccccccccccccc
1ccc1ccc1ccc1ccc11ddd1cc1c1ddd1c1ddd1ccc1cc551ddd1c1ddd11ccc1cc1ddd11c1ddd1c11ddd1cc1ccc11ddd1cc51ddd1cc1ccc1dddd1cc1ccc1ccc1ccc
ccccccccccccccccc1ddd1cccc1ddd1c1dddd1cccccc11ddd1c1ddd1ccccccc1ddd1cc1ddd1cc1ddd1ccccccc1ddd1ccc1dddd1cccc1ddddd1cccccccccccccc
ccccccccccccccccc1ddd1cccc1ddd1c51dddd111111dddd15c1ddd1ccccccc1ddd1cc1ddd1cc1ddd1ccccccc1ddd1ccc51dddd1111dddddd1cccccccccccccc
ccccccccccccccccc1ddd1cccc1ddd1cc51ddddddddddddd1cc1ddd1ccccccc1ddd1cc1ddd1cc1ddd1ccccccc1ddd1cccc1dddddddddddddd1cccccccccccccc
ccccccccccccccccc1ddd1cccc1ddd1ccc51ddddddddddd15cc1ddd1ccccccc1ddd1cc1ddd1cc1ddd1ccccccc1ddd1cccc51ddddddddd1ddd1cccccccccccccc
ccccccccccccccccc1ddd1cccc1ddd1cccc511ddddddd115ccc1ddd1ccccccc1ddd1cc1ddd1cc1ddd1ccccccc1ddd1ccccc511dddddd11ddd1cccccccccccccc
ccccccccccccccccc51115cccc51115cccc994111111155cccc51115ccccccc51115cc51115cc51115ccccccc51115ccc1115511111151ddd1cccccccccccccc
cccccccccccccccccc555cccccc555ccccc9945555555ccccccc555ccccccccc555cccc555cccc555ccccccccc555ccc1ddd1c555555c1ddd1cccccccccccccc
cccccccccccccccccccccccccccccccccc52444ccccccccccccccccccccccccccccccccccccccccccccccccccccccccc1dddd1cccccc1ddd15cccccccccccccc
cccccccccccccccccccccccccccccccccc5c2444cccccccccccccccccccccccccccccccccccccccccccccccccccccccc1ddddd111111dddd1ccccccccccccccc
cccccccccccccccccccccccccccccccccc5c2444cccccccccccccccccccccccccccccccccccccccccccccccccccccccc51ddddddddddddd153cccccccccccccc
ccccccccccccccccccccccccccccccccc5c5c2444cccccccccccccccccccccccccccccccccccccccccccccccccccccccc51ddddddddddd1533cccccccccccccc
ccccccccccccccccccccccccccccccccc5c5c2444cccccccccccccccccccccccccccccccccccc3cccccccccccccccccccc511dddddddd15c33cccccccccccccc
ccccccccccccccccccccccccccccccccc5cc5c2444cccc33ccccccccccccccccccccccccccccc3ccccccccc3ccccccccccc55111111115cc3ccccccccccccccc
ccccccccccccccccccccccccccccccc3c5ccc52444ccccc3ccccccccccccccccccffffffccccc3ccccccccc3cc3cc3ccccccc55555555cc33ccccc3ccccccccc
ccccccccccccccccccccccccccccc333c5ccc5c2444cccc33ccccc3ccccc3cccefff77fffeccc33cccccccc3cc3cc3c33cccccccccccccc33cccc3cc3ccccccc
cccccccccccccbccccccccccccccc33c5ccccc5c244ccc33bccccc3cccc3cccefff7777fffecc33cc3ccc3c3cc3cc3c33cccccccccccccb3ccccc3c3ccccc3cc
ccccccccccccc3bcccccccccccccc33c5ccc3c5c2444cc33b3ccc33ccc3cccfffff7777ffffecc3cc3cccc3c33ccc333bccc3cccccc33b33cccc33333cccc3cc
ccccccccccccc3bcccccccccccccb33c5cccbcc5c244c333b3ccc3bc33cccff11fff77fff11fec3bc33ccc33b3ccc333b3cc3ccccc333b33cc333333cccc3ccc
ccccccccccccc3bcccccccc3bcccb33cdcc3bccc5244433b3ccc33b33bccef1111ffffff1111fe3bc33cccc3b3cc333b33cc3c3cc333b33cc333b33ccccc3ccc
cccccccccc33c3bccc3bccc3bcc3b33c6c3b3ccc5c24433b33c33b333bccff1111ffffff1111ff33bc3cccc3b3c3333b33c3c33b333b333cb33b33ccccc3ccbb
cccccccccccbc33bcc3bccc3bcc3b33cdc3b3cccc532443b33c33b33b33eff1111ffffff1111efe3bc3cccc3b3c3333b33c333b333b3333b33b333ccccc3c3bb
cccccccccccb333bcc33bc33bc333b3dc33b33cccb52443b33c3b333b33ffed11dffffffd11deff3bc3bcc33b33333b333c333b333b33bb33b33b3cccc3c3b33
ccccbccccccb333bcc33bc333b333b3d33b333bccb5324433333b333b33ffeeddeffffffeddeeff3b33bcc33b33b33b333c33b333b33b333b33333cccc33b333
c3ccb3c33cc3b33bc333b3333b333b3633b333bccb352443333bb33b333fffeeeffffffffeeefff33b33bc33b33333bb33c3b333b33b33bb333bb3ccc333b3bb
c33c3bc33cc3b33bc333b3333b333b3633b333bc3b353244333bb33b333ffffffffffffffffffff33b33bc33b3333b333333b333bbb33b333bbb3cccc33b3b33
c3333b3cb3c3b33b33333b333b333b3633b33bbc33b3524433bbbbb33b3effffffffffffffffffe33b33bc33b33b3b3b333b333bb333b333b3333ccc3333b333
c33333bc3bc3b3bb33b33b3b3b33333d3b333bb333b3352443bbbbb33b33effffffffffffffffd333b33b333b33b3b3b333bbbb3333b333b33333ccb3333b333
c3b333bc3b33b3b3b3b33b3bbbb333d33b33bbb333b3353243b3b3b3b332dffffffffffffffffe3333b33b33b33bb33b33bbbb3333b333bb3333b333333b3333
cc3b333b33b33b33b3b33b33bbb3336333333b3b33b3335244333b33b3288effffed1111dfffe23333b33b33b3b3b33b333bbb333b333b33333b333b33b33333
3333b33b33b33bb3b3333b33333344633433333333b3335338433b33328882efffffed11fffe222443b33b33b3b33333333bb3333333b33333b333b33b333bbb
3333b333b33b3b333b333333344343d33343434243424335228433444888822efffeffffefe228824344233333b33334444333333433b334334333333333b333
3b333b33b33b33333b34434334424d442224311444dd44322228344428888822ddeeffffee222888221111133344434222444443333334243322244344343333
3b3333b3333333333334331133111611114411115d151185522849918888888222ddeeed22228888821111111111111111111111111111111111144333344444
33b3333342411111444114441331161113111111111155d112284499888888882222222222288888821111111111111111111111111111111111111111114444
33334444441111331111114411111d11111111111111111822844449988ee8888222222228888e88822444424111111111111111111111111111111111111144
4411111111111111111111111111d111111111111111111188f444499f88ee88888888888888ee88822222224111111111111111111111111111111111111111
11111111111111111111111111116111ccc111cc111c11114ff94449ff888eeee888888888ee882222211111441111111111111111111111cccc111111111111
11111111111111111111ccccc111611ccccc1cccc11cccc44fff9999fe228888888888888ee882222221111144c11111111c11111111111cccccccc1111111cc
ccccc1111111cccc11cccccccc11d11cccccccccccccccc44eefffffee22222888888888888822222221111124ccccc111ccc11111111ccccccccccc11cccccc
cccccccccc11ccccccccccccccc6cccccccccccccccccc4441eeeeeeedfff222288888888222288222211111144ccccccccccccccccccccccccccccccccccccc
cccccccccccccccccccccccccccdcccccccccccccccccc44211eeeeedfffff88888888888888888222211111144ccccccccccccccccccccccccccccccccccccc
cccccccccccccccccccccccccc6cccccccccccccccccc444112dddddfffffff8888888888888882222211111124ccccccccccccccccccccccccccccccccccccc
ccccccccccccccccccccccccccdcccccccccccccccccc2221122222efffffff88888888888888222221122211222cccccccccccccccccccccccccccccccccccc
cccccccccccccccccccccccccdcccccccccccccccccc44424444444effffffe28888888888822222224444444244ccccccccccccccccccccc3cccccc3cccc333
ccccccccccccccccccccccccdccccccccccccccccccc44222222222eeffffee22888888882222222212222222244ccccccccccccccccccccccc3333ccccc3333
cccccccccccccccccccccccc5cccccccccccccccccc4442444444444eeeeed222222222222222222244444444424cccccccccccccccc3ccccc333333ccc33333
cccccccccccccccccccccccdccccccccccccccccccc44244444444444deed22222222222222222224444444444244cccccccccccccccccccc33333333ccb3333
ccccccccccccccccccccccc5ccccccccccccccccccc44999999999999991122222222222222211999999999999924ccccccccccccccccccccb333333bcccb333
ccccccccd677777776dddc5cccccccccccccccccccc42112222222222211112222222222211111222222222221124ccccccccccc3ccccc3cccb3333bcccccbbb
cccdcd6dccccccccccccc5d66dccccccccccccccccc221122222222221cc1111222222221111cc122222222221122cccccccccc333cccccccccbbbbcc3cccccc
cddccccccccccccccccc5ccccc76dcccccccccccccc42112222222221cddc1111111111111cdddc12222222221124cccccccccccbcccc33ccccccccc333ccccc
cccccccccccccccccccc5ccccccccddcccccccccccc44912222222221dddc1111111111111cdddc12222222221944cccccccccccccccccccccccccccc3cccc33
cccccccccd6677766dc5ccccccccccccccccccccccc44499222222221cdc111111111111111cdc112222222299444cccccccccccccccccccccccc333ccccc333
ccccccc6dccccccccc5dccccccccccccdcccccccccc44444992222221111111111111111111111112222229944442ccccccccccccccccc3333cc33333cccb333
cccccddcccccccccc5cc6dccccccccccccdcccccccc4444444992222111111112111111111111111122229444444cccccccccccccccc33333333cbbbcccccb33
cccccccccccccccc5cccccdccccccccccccdcccccccc444444449221111111112222222211111111122994444444ccccccccccccccc3333333333cccccccccbb
cccdccccccd676ddcccccccdccccccccccccdccccccc444444444991111111112222222211111111199444444444ccccccccccccccc3333333333ccccccccccc
ccdccccccdcccc5cdcccccccccccccccccccdccccccc244444444449911111112222222211111119944444444422cccccccccccccccb33333333bccccccccccc
cdccccccdcccc5cccdcccccccdcccccccccccdcccccc42444444444449911111222222221111199444444444424cccccccccccccccccbb3333bbcc3ccc333333
cdcccccdcccc5cccccdccccccdcccccccccccdcccccc44244444444444449911222222229999944444444442244cccccccccccccccccccbbbbcccccc33333333
cdcccccdcccc1111111111111dcccccccccccdccccccc4422444444444444499999999994444444444444424442cccccccccccccccccccccccccccc333333333
cdccccccdccccccccdcccccccd1ccccccccccdccccccc444422244444444444444444444444444444444224444cccccccccccccccccc3ccccccccc3333333333
cdcccccccdccccccdccccccccdc11cccccccdcccccccc244444422444444444444444444444444444222444442cccccccccc3ccccccccccccccccc3333333333
ccdcccccccd7766dccccccccdcccc11cccccdccccccccc2444444422244444444444444444444442244444442cccccccccccccccccccccccccccccb333333333
cccdccccccccccccccccccccccccccc11ccdccccccccccc2244444444222222222444442222222244444442221cccccccccccccccccccccccccccccb33333333
ccccdcccccccccccccccccdcccccccccc1dccccccccccc111111111124444444442222244444444422211111111cccccccccccccccccccccccccccccbb333333
cccccddcccccccccccccddccccccccccdd11ccccccccc1111111111111111244444444444211111111111111111cccccccccccccccccccccccccccccccbbbbbb
dccccccddcdddddddcddccccccccccddcccc1ccccccc111111111111111111111111111111111111111111111111cccccccccccccccccccccccccccccccccccc
dcccccccccccccccccccccccccccddcccccc1ccccccc111111111111111111111111111111111111111111111111cccccccccccccccccccccccccccccccccccc
cdccccccccccccccccccccccddddccccccccc1ccccc1111111111111111111111111111111111111111111111111cccccccccccccccccccccccccccccccccccc
cccdcccccccccccccccdddddcccccccccccccc1cccc11111111111111111111111111111111111111111111111111ccccccccccccccccccccccccccccccccccc
ccccdcccddddcddddcccccccccccccccccccccc1ccc11111111111111111111111111111111111111111111111111ccccccccccccccccccccccccccccc3ccccc
ccccccccccccccccccccccccccccccccccccccc1ccc11111111111111111111111111111111111111111111111111ccccccccccccccccccccccccccccccccccc
cccccccccccccccccccccccccccccccccccccccc1cc11111111111111111111111111111111111111111111111111ccccccccccccccccccccccccccccccccccc
cccccccccccccccccccccccccccccccccccccccc1cc11111111111111111111111111111111111111111111111111ccccccccccccccccccccccccccccccccccc

__gff__
0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000010101000000000000000000000101010201000000010001000000000000000000000000000000000000000000000000000000000000000000000000000000
0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
__map__
464648484040404040404040404040404040404040404b40404040404d4e5058000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
4746454c404040404040404040404040404040405640404040404040404d4e4e000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
46464c48404440404040404040404040404040404040404040404a404b40524e000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
45474a4c404b4040404040404940404040404040404040404040404040514f50000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
4c4848404a40434b404040404040404040404040404040404040404040404d50000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
404c4c404040404b40474040404040404040404040404040404040404040404d000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
404040404040404b404c40404040404040404040404040404041404040494040000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
4040404040404040404040404040404048404040404040404040404040404040000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
404040404040404040404040404040404c40404040404b404a40404b40404040000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
404040404040404040404040404040444040404040404a40404b404057404043000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
4040404040404040404040404040404040404040404040404040404040404a40000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
40404b4040404140404040404040404040544040404040404040494044484048000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
404b404057404040404a404040545455545354404040404042404040404c4845000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
404049404040404040404840404055535353544a405540404048404045454747000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
4a4b40404b40404040404c40405453535354405540404049404c404546464747000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
404a40444044404040404a484055405554405540554040404040454546474745000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
__sfx__
001100000e0500e050170501705020050200502a0502a05033050330503f0503f0503f0503f0503f0503f05000000000000000000000000000000000000000000000000000000000000000000000000000000000
000300000d0500c0500c0500c0500c0500c0500d0500d0500e0501005011050130501505016050180501a0501c0501e050210502305026050290502b0502e050310503305035050380503b050000000000000000
0003000022750287502c75031750367503b7503e7503d750007000070000700007000070000700007000070000700007000070000700007000070000700007000070000700007000070000700007000070000700
00060000063500435003350083000c3000f300153001b30021300283002730022300193000b300053000330001300173001a30031300003002d3002c3002c300003001e3002c3000f30000300003000030000300
000400000c05008050040500000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000600002b0502f050350503a05000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000300000f75012750187500000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00030000147500d750097500000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001300001a1501a1501015010150071500715000150001502b2002720026200282002d2003520039200352002420023200262002c200322003620037200312002620024200272002f200352002b2002620025200
000500003a050370503505033050300502c0502905026050220501f0501a05017050150501305011050100500e0500d0500b05009050080500705006050050500505003050020500105001050000500005000700
000500000205003050040500505005050060500705008050090500a0500a0500b0500c0500e0500f05011050120501405015050170501a0501d0502105024050280502c0502f0503205035050370503b0503e050
000d001f20010240102b0303204037040360402e040230401f04022040270402e0503405037050330502705023050260502b0503105037040340402a0402204024040290402f0403402037020310102801020010
00100000105500e5501055016550195502255023550215502355022550295502d5502d5502d55032550335503455035550355503655035550355503455033550315502e5502b540235401f530175300f5200b500
000d001206730097300c7400b75005750077500c7500775005750097500c750067500a75008750057500775003730037200170000700007000070000700007000070000700007000070000700007000070000700
001000043f0503f050240502405000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001e00060475000000037500000001750027000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
0004000023750043000c0000e00004300043000e0000f00004300043000d0000f0000430004300180000930009300212002a2001f20016300110000c0000a00009000060000400004000040000f5001050010500
000400001d7501f75022750277502b7502f7500000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000300001a5501c5501e550205502255025550285502a5502a5500050000500005000050000500005000050000500005000050000500005000050000500005000050000500005000050000500005000050000500
001400001e5500e100027500d1001e5501f0000275022000215502355029550037500475034550375503b55036550355502f5503b5503e5503e5503b5502b55023550235501d550054001c70003750067500c750
00140000157500e100005500d100157501f00002550220001d7502075026750035500455034750377503a75034750307502e75037750397503a75035750287501f7501d75019750054001c700025500455007550
00140000065500000006750067000d0500c0500f700055500000005750000000c0500b05007500045500000004750000000b05009050137000355000000037500000009050060500000000000035500275001700
001500000212002120051200c120141201e1202312026120231201f120171200d12004120081200f120161201b1202112024120221201b1201012009120001000010000100001000010000100001000010000100
__music__
01 13544344
01 13424344
00 14424344
02 15424344

