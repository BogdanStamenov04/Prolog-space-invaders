?-
  G_X := 600,
  G_Y := 600,
  G_DirX := 0,
  G_DirY := 0,
  G_speedEnemies := 8,
  G_speedPlayer := -10,
  G_Enemies := [],
  G_DroppingEnemies := [],  % New: List of enemies currently dropping [CurrentX, CurrentY, TargetX, TargetY]
  G_EnemiesShooted := [],
  G_PlayerShooted := [],
  G_Lives := 10,
  G_Time := 0, 
  G_EnemyCount := 0,  % Counter for enemies
  G_DropSpeed := 15,  % Speed at which enemies drop down
  G_EnemyShootChance := 50,  % 1 in 50 chance per frame for each enemy to shoot
  window(title("SpaceMan"), size(1200, 1000)).

win_func(init) :-
  G_Timer := set_timer(_, 0.016, time_func).

win_func(paint) :-
  pen(3, rgb(0, 100, 0)),
  draw_ship,
  draw_shooted,
  pen(3, rgb(100, 0, 0)),
  draw_Enemies,
  pen(3, rgb(150, 50, 50)).
  
win_func(key_down(38, Rep)) :- % Up
  G_DirY:= -10.  % Reduced for smoother movement

win_func(key_down(40, Rep)) :- % Down
  G_DirY := 10.  % Reduced for smoother movement

win_func(key_down(37, Rep)) :- % Left
  G_DirX := -10.  % Reduced for smoother movement

win_func(key_down(39, Rep)) :- % Right
  G_DirX := 10.  % Reduced for smoother movement

win_func(mouse_click(_,_)) :- % shoot
  append(G_PlayerShooted, [[G_X, G_Y]], Result),
  G_PlayerShooted := Result,
  write( G_PlayerShooted). 

draw_ship :-
    % Main body (central ellipse)
  ellipse(G_X + 40, G_Y + 25, G_X - 40, G_Y - 25),
    
    % Cockpit (smaller ellipse at front)
  ellipse(G_X + 20, G_Y + 50, G_X - 20, G_Y + 30),
    
    % Left wing (ellipse)
  ellipse(G_X - 60, G_Y + 10, G_X - 30, G_Y - 10),
    
    % Right wing (ellipse)
  ellipse(G_X + 60, G_Y + 10, G_X + 30, G_Y - 10),
    
      % Cockpit window (small ellipse)
  ellipse(G_X + 12, G_Y + 45, G_X - 12, G_Y + 35),
    
    % Left wing detail (small ellipse)
  ellipse(G_X - 45, G_Y + 5, G_X - 55, G_Y - 5),
    
    % Right wing detail (small ellipse)
  ellipse(G_X + 55, G_Y + 5, G_X + 45, G_Y - 5),
    
    % Rear body section (ellipse)
  ellipse(G_X + 15, G_Y - 20, G_X - 15, G_Y - 40).

draw_enemy([X, Y]):-
 % Main body (central ellipse)
  ellipse(X + 40, Y + 25, X - 40, Y - 25),
    
    % Cockpit (smaller ellipse at front)
  ellipse(X + 20, Y - 30, X - 20, Y - 50),
    
    % Left wing (ellipse)
  ellipse(X - 60, Y + 10, X - 30, Y - 10),
    
    % Right wing (ellipse)
  ellipse(X + 60, Y + 10, X + 30, Y - 10),
    
      % Cockpit window (small ellipse)
  ellipse(X + 12, Y - 35, X - 12, Y - 45),
    
    % Left wing detail (small ellipse)
  ellipse(X - 45, Y + 5, X - 55, Y - 5),
    
    % Right wing detail (small ellipse)
  ellipse(X + 55, Y + 5, X + 45, Y - 5),
    
    % Rear body section (ellipse)
  ellipse(X + 15, Y + 40, X - 15, Y + 20).

draw_EnemiesHelper([]).
draw_EnemiesHelper([H | T]):-
  draw_enemy(H),
  draw_EnemiesHelper(T).

draw_Enemies:- 
  draw_EnemiesHelper(G_Enemies).

% New: Draw dropping enemies
draw_DroppingEnemiesHelper([]).
draw_DroppingEnemiesHelper([[CurrentX, CurrentY, _, _] | T]):-
  draw_enemy([CurrentX, CurrentY]),
  draw_DroppingEnemiesHelper(T).

draw_DroppingEnemies:- 
  draw_DroppingEnemiesHelper(G_DroppingEnemies).

draw_listBullets([]).
draw_listBullets([[X,Y] | H]):-
  ellipse(X + 3, Y + 3, X - 3, Y - 3),
  draw_listBullets(H).

draw_shooted:-
  pen(3, rgb(0, 255, 0)),
  draw_listBullets(G_PlayerShooted),
  pen(3, rgb(255, 0, 0)),
  draw_listBullets(G_EnemiesShooted).

move_bullet([X, Y], [X, NewY],Speed) :-
  NewY is Y + Speed.

move_all_bullets([], [],_). 
move_all_bullets([Bullet | RestOfOldBullets], [MovedBullet | RestOfNewBullets], Speed) :-
  move_bullet(Bullet, MovedBullet,Speed), 
  move_all_bullets(RestOfOldBullets, RestOfNewBullets, Speed).

% Filter bullets that are out of bounds
filter_bullets_in_bounds([], []).
filter_bullets_in_bounds([[X, Y] | RestBullets], FilteredBullets) :-
  (Y < -10 ; Y > 1010) ->
    filter_bullets_in_bounds(RestBullets, FilteredBullets)
  ;
    FilteredBullets = [[X, Y] | RestFiltered],
    filter_bullets_in_bounds(RestBullets, RestFiltered).

move_shooted :-
  G_PlayerShooted = OldPlayerShooted,
  move_all_bullets(OldPlayerShooted, NewPlayerShooted, G_speedPlayer),
  filter_bullets_in_bounds(NewPlayerShooted, FilteredPlayerShooted),
  G_PlayerShooted := FilteredPlayerShooted,
  
  G_EnemiesShooted = OldEnemyShooted,
  move_all_bullets(OldEnemyShooted, NewEnemyShooted, G_speedEnemies),
  filter_bullets_in_bounds(NewEnemyShooted, FilteredEnemyShooted),
  G_EnemiesShooted := FilteredEnemyShooted.

% Enemy shooting logic
enemy_shoot_helper([]).
enemy_shoot_helper([[X, Y] | RestEnemies]) :-
  % Random chance for enemy to shoot
  Random is random(G_EnemyShootChance),
  (Random =:= 0 ->
    append(G_EnemiesShooted, [[X, Y]], NewEnemyBullets),
    G_EnemiesShooted := NewEnemyBullets
  ; 
    true
  ),
  enemy_shoot_helper(RestEnemies).

enemy_shoot :-
  enemy_shoot_helper(G_Enemies).

% Calculate hitbox for an enemy ship at position [X,Y]
% Based on the draw_enemy function, the hitbox spans:
% X-axis: from X-60 to X+60 (left wing to right wing)
% Y-axis: from Y-50 to Y+40 (cockpit front to rear body)
get_enemy_hitbox([X, Y], [MinX, MinY, MaxX, MaxY]) :-
  MinX is X - 60,
  MaxX is X + 60,
  MinY is Y - 50,
  MaxY is Y + 40.

% Calculate hitbox for player ship
get_player_hitbox([MinX, MinY, MaxX, MaxY]) :-
  MinX is G_X - 60,
  MaxX is G_X + 60,
  MinY is G_Y - 40,
  MaxY is G_Y + 50.

% Calculate bullet hitbox
get_bullet_hitbox([X, Y], [MinX, MinY, MaxX, MaxY]) :-
  MinX is X - 3,
  MaxX is X + 3,
  MinY is Y - 3,
  MaxY is Y + 3.

% Check if two hitboxes intersect
hitboxes_intersect([MinX1, MinY1, MaxX1, MaxY1], [MinX2, MinY2, MaxX2, MaxY2]) :-
  MinX1 =< MaxX2,
  MaxX1 >= MinX2,
  MinY1 =< MaxY2,
  MaxY1 >= MinY2.

% Check collision between bullet and enemy
bullet_hits_enemy(Bullet, Enemy) :-
  get_bullet_hitbox(Bullet, BulletHitbox),
  get_enemy_hitbox(Enemy, EnemyHitbox),
  hitboxes_intersect(BulletHitbox, EnemyHitbox).

% Check collision between bullet and player
bullet_hits_player(Bullet) :-
  get_bullet_hitbox(Bullet, BulletHitbox),
  get_player_hitbox(PlayerHitbox),
  hitboxes_intersect(BulletHitbox, PlayerHitbox).

% Remove bullets that hit enemies and remove hit enemies
process_player_bullet_collisions([], [], Enemies, Enemies).
process_player_bullet_collisions([Bullet | RestBullets], FilteredBullets, Enemies, NewEnemies) :-
  (bullet_hits_any_enemy(Bullet, Enemies, HitEnemy) ->
    % Bullet hit an enemy - remove both bullet and enemy
    remove_enemy(HitEnemy, Enemies, EnemiesAfterHit),
    G_EnemyCount := G_EnemyCount - 1,
    write('Enemy destroyed! Remaining: '), write(G_EnemyCount), nl,
    process_player_bullet_collisions(RestBullets, FilteredBullets, EnemiesAfterHit, NewEnemies)
  ;
    % Bullet didn't hit - keep it
    FilteredBullets = [Bullet | RestFiltered],
    process_player_bullet_collisions(RestBullets, RestFiltered, Enemies, NewEnemies)
  ).

% Check if bullet hits any enemy in the list
bullet_hits_any_enemy(_, [], _) :- fail.
bullet_hits_any_enemy(Bullet, [Enemy | _], Enemy) :-
  bullet_hits_enemy(Bullet, Enemy).
bullet_hits_any_enemy(Bullet, [_ | RestEnemies], HitEnemy) :-
  bullet_hits_any_enemy(Bullet, RestEnemies, HitEnemy).

% Remove specific enemy from list
remove_enemy(_, [], []).
remove_enemy(TargetEnemy, [TargetEnemy | RestEnemies], RestEnemies).
remove_enemy(TargetEnemy, [Enemy | RestEnemies], [Enemy | FilteredRest]) :-
  Enemy \= TargetEnemy,
  remove_enemy(TargetEnemy, RestEnemies, FilteredRest).

% Process enemy bullet collisions with player
process_enemy_bullet_collisions([], []).
process_enemy_bullet_collisions([Bullet | RestBullets], FilteredBullets) :-
  (bullet_hits_player(Bullet) ->
    % Bullet hit player - remove bullet and reduce lives
    G_Lives := G_Lives - 1,
    write('Player hit! Lives remaining: '), write(G_Lives), nl,
    process_enemy_bullet_collisions(RestBullets, FilteredBullets)
  ;
    % Bullet didn't hit - keep it
    FilteredBullets = [Bullet | RestFiltered],
    process_enemy_bullet_collisions(RestBullets, RestFiltered)
  ).

% Main collision detection
handle_collisions :-
  % Handle player bullets hitting enemies
  process_player_bullet_collisions(G_PlayerShooted, NewPlayerBullets, G_Enemies, NewEnemies),
  G_PlayerShooted := NewPlayerBullets,
  G_Enemies := NewEnemies,
  
  % Handle enemy bullets hitting player
  process_enemy_bullet_collisions(G_EnemiesShooted, NewEnemyBullets),
  G_EnemiesShooted := NewEnemyBullets.

% Check if a new enemy position intersects with any existing enemy
position_intersects_with_enemies(_, []) :- fail.
position_intersects_with_enemies(NewPos, [ExistingEnemy | RestEnemies]) :-
  get_enemy_hitbox(NewPos, NewHitbox),
  get_enemy_hitbox(ExistingEnemy, ExistingHitbox),
  (hitboxes_intersect(NewHitbox, ExistingHitbox) ->
    true
  ;
    position_intersects_with_enemies(NewPos, RestEnemies)
  ).

% Check if position intersects with dropping enemies (considering their target positions)
position_intersects_with_dropping_enemies(_, []) :- fail.
position_intersects_with_dropping_enemies(NewPos, [[_, _, TargetX, TargetY] | RestDropping]) :-
  get_enemy_hitbox(NewPos, NewHitbox),
  get_enemy_hitbox([TargetX, TargetY], TargetHitbox),
  (hitboxes_intersect(NewHitbox, TargetHitbox) ->
    true
  ;
    position_intersects_with_dropping_enemies(NewPos, RestDropping)
  ).

% Check if position is safe (doesn't intersect with any enemies)
position_is_safe(NewPos, ExistingEnemies) :-
  % Check against stationary enemies
  (position_intersects_with_enemies(NewPos, ExistingEnemies) ->
    fail
  ;
    % Check against dropping enemies' target positions
    (position_intersects_with_dropping_enemies(NewPos, G_DroppingEnemies) ->
      fail
    ;
      true
    )
  ).

% Updated safe_position function
safe_position(NewPos, ExistingEnemies) :-
  NewPos = [X, Y],
  % Check boundaries
  X >= 60,
  X =< 1115,
  Y >= 60,
  Y =< 240,
  % Check if position doesn't intersect with existing enemies or dropping enemies
  position_is_safe(NewPos, ExistingEnemies).

% Try to find a safe position (with limited attempts)
find_safe_position(SafePos, Attempts) :-
  Attempts > 0,
  X is random(1055) + 60,
  Y is random(200) + 60,
  TempPos = [X, Y],
  (safe_position(TempPos, G_Enemies) ->
    SafePos = TempPos
  ;
    NewAttempts is Attempts - 1,
    find_safe_position(SafePos, NewAttempts)
  ).

% Modified spawn_enemies to create dropping animation
spawn_enemies :-
  % Check if we haven't reached the limit of 15 enemies
  G_EnemyCount < 15,
  % Try to find a safe position (max 20 attempts)
  find_safe_position([TargetX, TargetY], 20),
  % Start the enemy above the screen at the target X position
  StartY is -100,  % Start above the visible area
  % Add to dropping enemies list: [CurrentX, CurrentY, TargetX, TargetY]
  append(G_DroppingEnemies, [[TargetX, StartY, TargetX, TargetY]], Result),
  G_DroppingEnemies := Result,
  G_EnemyCount := G_EnemyCount + 1,
  write('Enemy dropping to: '), write([TargetX, TargetY]), write(' Total enemies: '), write(G_EnemyCount), nl.

% Alternative spawn_enemies that fails silently if no safe position found
spawn_enemies :-
  G_EnemyCount < 15,
  (find_safe_position(_, 20) ->
    fail  % This means we already spawned in the first clause
  ;
    (write('Could not find safe position for enemy spawn'), nl)
  ).

% If we've reached the limit, don't spawn
spawn_enemies :-
  G_EnemyCount >= 15,
  write('Maximum enemies reached (15)'), nl.

% New: Update dropping enemies animation
update_dropping_enemies_helper([], [], []).
update_dropping_enemies_helper([[CurrentX, CurrentY, TargetX, TargetY] | RestDropping], 
                              [NewDropping | RestNewDropping], 
                              [NewEnemy | RestNewEnemies]) :-
  NewCurrentY is CurrentY + G_DropSpeed,
  (NewCurrentY >= TargetY ->
    % Enemy has reached target position - move to main enemies list
    NewDropping = [],  % This dropping enemy is done
    NewEnemy = [TargetX, TargetY],
    write('Enemy landed at: '), write([TargetX, TargetY]), nl
  ;
    % Enemy still dropping
    NewDropping = [CurrentX, NewCurrentY, TargetX, TargetY],
    NewEnemy = []
  ),
  update_dropping_enemies_helper(RestDropping, RestNewDropping, RestNewEnemies).

% Filter out empty elements from lists
filter_empty([], []).
filter_empty([[] | T], FilteredT) :-
  filter_empty(T, FilteredT).
filter_empty([H | T], [H | FilteredT]) :-
  H \= [],
  filter_empty(T, FilteredT).

update_dropping_enemies :-
  G_DroppingEnemies = OldDropping,
  update_dropping_enemies_helper(OldDropping, NewDropping, NewEnemies),
  % Filter out completed dropping enemies
  filter_empty(NewDropping, FilteredDropping),
  G_DroppingEnemies := FilteredDropping,
  % Add completed enemies to main list
  filter_empty(NewEnemies, FilteredNewEnemies),
  append(G_Enemies, FilteredNewEnemies, UpdatedEnemies),
  G_Enemies := UpdatedEnemies.

changeCordinates:- 
  (G_X + G_DirX < 60 ->
    G_X := 60,
    G_DirX := 0
  ),
  (G_X + G_DirX > 1115 ->
    G_X := 1115,
    G_DirX := 0
  ),
  (G_Y + G_DirY > 700 ->
    G_Y := 700,
    G_DirY := 0
  ),
  (G_Y + G_DirY < 500 ->
    G_Y := 500,
    G_DirY := 0
  ),  
  G_X := G_X + G_DirX,
  G_DirX := 0,
  G_Y := G_Y + G_DirY,
  G_DirY := 0.

% Game over check
check_game_over :-
  (G_Lives =< 0 ->
    write('GAME OVER!'), nl,
    % Reset game
    G_Lives := 5,
    G_Enemies := [],
    G_DroppingEnemies := [],
    G_EnemiesShooted := [],
    G_PlayerShooted := [],
    G_EnemyCount := 0,
    G_Time := 0
  ;
    true
  ).

time_func(end) :-
  (G_Time mod 200 =:= 0 ->
   spawn_enemies
  ),
  changeCordinates,
  move_shooted,
  enemy_shoot,  % New: Enemies shoot
  handle_collisions,  % New: Handle all collisions
  update_dropping_enemies,
  check_game_over,  % New: Check if game is over
  G_Time := G_Time + 1,
  update_window(_).