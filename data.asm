state_table: dw st_title, st_playing, st_paused, st_dying, st_lifelost, st_win, st_complete, st_gameover, st_exit
state:      dw 0
menu_sel:   dw 0               ; 0 = START GAME, 1 = EXIT
phase_timer: dw 0              ; frame counter for dying / life lost / win screens
win_phase:  dw 0
bonus_done: dw 0

; ---- system ----
ticks:      dw 0               ; timer ticks (written by timer ISR)
subsec:     dw 0               ; ticks inside the current second
secs:       dw 0               ; whole seconds not yet consumed by the game clock
oldkb:      dd 0               ; saved INT 09h vector
oldtimer:   dd 0               ; saved INT 08h vector
bufseg:     dw 0               ; segment of the off-screen frame buffer
font_seg:   dw 0               ; ROM 8x8 font location
font_off:   dw 0

; ---- hero (positions are 16.8 fixed point: lo word = fraction + low pixel byte, hi word = rest) ----
hx_lo:      dw 0x2000          ; world x of sprite left edge (start x = 32)
hx_hi:      dw 0
hy_lo:      dw 0xA000          ; y of the FEET line (start 160)
hy_hi:      dw 0
hvx:        dw 0               ; horizontal speed 8.8 signed
hvy:        dw 0               ; vertical speed 8.8 signed
h_ground:   dw 0               ; on_ground
h_hp:       dw 1               ; health 1 = Small, 2 = Super
h_inv:      dw 0               ; invulnerability frames
h_chain:    dw 0               ; stomp chain counter
h_face:     dw 0               ; 0 right, 1 left
h_prevfeet: dw 160             ; feet y of the previous frame
h_hidden:   dw 0
anim:       dw 0               ; animation frame counter
die_flag:   dw 0
die_pit:    dw 0
flag_hit:   dw 0
stomped:    dw 0               ; set when Mario stomped something this frame
pop_timer:  dw 0               ; coin popping out of a block
pop_x:      dw 0
pop_y:      dw 0
cam:        dw 0               ; camera_x

; ---- score / coins / lives / clock ----
score_lo:   dw 0
score_hi:   dw 0
coins:      dw 0
lives:      dw 3
timeleft:   dw 300

; ---- temporaries ----
box_l:      dw 0
box_t:      dw 0
box_r:      dw 0
box_b:      dw 0
lim_p:      dw 0
lim_n:      dw 0
t_col:      dw 0
t_row:      dw 0
t_x:        dw 0
ent_x:      dw 0
ent_y:      dw 0

; ---- keyboard tables (128 scan codes) ----
keys:                           ; 1 = key currently held
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
hit:                            ; 1 = key newly pressed (cleared when read)
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0

; ---- tables ----
tile_solid: db 0,1,1,1,1,1,1,1,1,1,1,0,0,1,0       ; 1 = solid, index = tile code
tile_art:   dw 0, art_ground, art_brick, art_qblock, art_qblock, art_empty
            dw art_pipe_tl, art_pipe_tr, art_pipe_bl, art_pipe_br, art_stair
            dw 0, art_pole, 0, art_pole_top
hero_sprites: dw spr_small_stand, spr_small_run, spr_small_jump
              dw spr_super_stand, spr_super_run, spr_super_jump
ent_sprite: dw 0, spr_goomba, spr_goomba_flat, spr_koopa, spr_shell, spr_shell, spr_mush
chain_pts:  dw 100,200,400,500,800,1000,2000,4000,5000,8000
flag_pts:   dw 5000,5000,5000,5000,2000,800,400,400,100,100,100,100   ; by map row of Mario's feet

; ---- palette: index, red, green, blue (6-bit values) ----
pal_table:  db 16,23,37,63      ; sky
            db 17,62,45,30      ; skin
            db 18,52,24,4       ; brick orange
            db 19,24,10,2       ; dark brown
            db 20,58,6,6        ; red
            db 21,6,10,52       ; blue
            db 22,63,52,8       ; gold
            db 23,6,50,10       ; pipe green
            db 24,0,24,2        ; dark green
            db 25,40,22,8       ; goomba brown
            db 26,12,52,14      ; koopa green
            db 27,63,63,40      ; cream
            db 28,58,44,26      ; tan
            db 29,36,34,34      ; grey
            db 30,34,63,34      ; light green
            db 31,2,2,3         ; near black
; letters used in the art -> palette numbers
char_map:   db ".KWRBSNYGDPOLTUEH"
color_map:  db 0,31,15,20,21,17,25,22,26,24,23,18,19,28,16,29,30

; ---- strings (0 terminated) ----
s_score:    db "SCORE",0
s_coins:    db "COINS",0
s_world:    db "WORLD",0
s_time:     db "TIME",0
s_lives:    db "LIVES",0
s_w11:      db "1-1",0
s_x:        db "x",0
s_title1:   db "SUPER MARIO",0
s_title2:   db "ENGINE",0
s_start:    db "START GAME",0
s_exit:     db "EXIT",0
s_arrow:    db ">",0
s_hint1:    db "ARROWS MOVE  SHIFT RUN",0
s_hint2:    db "SPACE JUMP  P PAUSE",0
s_team:     db "BY: Mueez, Mujeeb & Irhma",0
s_paused:   db "PAUSED",0
s_world2:   db "WORLD 1-1",0
s_gameover: db "GAME OVER",0
s_final:    db "FINAL SCORE",0
s_enter:    db "PRESS ENTER",0
s_complete: db "LEVEL COMPLETE",0
s_timeleft: db "TIME LEFT",0
s_x50:      db "X 50",0

; ---- data-driven screens: rectangles x,y,w,h,colour (w = 0 ends) ----
title_rects: dw 24,24,272,152,0
             dw 28,28,264,144,14
             dw 31,31,258,138,21
             dw 0,0,0,0,0
; text records x,y,string,colour,scale (x = 0 ends)
title_texts: dw 72,40,s_title1,14,2
             dw 112,60,s_title2,14,2
             dw 76,84,s_hint1,15,1
             dw 88,96,s_hint2,15,1
             dw 88,110,s_start,15,2
             dw 88,132,s_exit,15,2
             dw 64,154,s_team,28,1
             dw 0,0,0,0,0
hud_labels:  dw 4,0,s_score,15,1
             dw 64,0,s_coins,15,1
             dw 112,0,s_world,15,1
             dw 160,0,s_time,15,1
             dw 204,0,s_lives,15,1
             dw 112,8,s_w11,14,1
             dw 64,8,s_x,14,1
             dw 204,8,s_x,14,1
             dw 0,0,0,0,0
lost_texts:  dw 88,50,s_world2,15,2
             dw 156,100,s_x,15,2
             dw 0,0,0,0,0
over_texts:  dw 52,50,s_gameover,12,3
             dw 116,100,s_final,15,1
             dw 116,150,s_enter,14,1
             dw 0,0,0,0,0
done_texts:  dw 48,30,s_complete,14,2
             dw 96,90,s_score,15,1
             dw 96,106,s_coins,15,1
             dw 96,122,s_timeleft,15,1
             dw 208,122,s_x50,15,1
             dw 116,160,s_enter,14,1
             dw 0,0,0,0,0
