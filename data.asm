; Shared: Global variables like player_x, cam_x, score, lives

;======================
;Student 1 Section
;======================







;======================
;Student 2 Section
;======================

; --- Module 6: Camera ---
SCREEN_WIDTH        EQU 320
CAMERA_MID_X        EQU 160
LEVEL_WIDTH_TILES   EQU 60
LEVEL_WIDTH_PX      EQU (LEVEL_WIDTH_TILES * 16)        ; 960 px
MAX_CAMERA_X        EQU (LEVEL_WIDTH_PX - SCREEN_WIDTH) ; 640 px

cam_x               dw 0

; --- Module 7: Keyboard ---
KEY_ESC             EQU 01h
KEY_ENTER           EQU 1Ch
KEY_P               EQU 19h
KEY_LSHIFT          EQU 2Ah
KEY_SPACE           EQU 39h
KEY_UP              EQU 48h
KEY_LEFT            EQU 4Bh
KEY_RIGHT           EQU 4Dh
KEY_DOWN            EQU 50h

old_kbd_offset      dw 0
old_kbd_segment     dw 0
key_state           times 128 db 0

; --- Module 8: Timer & Clock ---
TICKS_PER_SECOND    EQU 18
START_GAME_TIME     EQU 300

old_timer_offset    dw 0
old_timer_segment   dw 0
timer_ticks         dw 0
last_tick           dw 0
sec_tick_accum      db 0
game_time           dw START_GAME_TIME
clock_paused        db 0

; --- Module 9: Player Physics (8.8 Fixed Point) ---
WALK_ACCEL          EQU 0020h       ;  0.125 px/frame
FRICTION            EQU 0010h       ;  0.0625 px/frame
BRAKE_DECEL         EQU 0040h       ;  0.25 px/frame
MAX_WALK_SPEED      EQU 0180h       ;  1.5 px/frame
MAX_RUN_SPEED       EQU 0280h       ;  2.5 px/frame
GRAVITY             EQU 0040h       ;  0.25 px/frame
JUMP_START_VEL      EQU 0FA80h      ; -5.5 px/frame
JUMP_CUTOFF_VEL     EQU 0FE00h      ; -2.0 px/frame
MAX_FALL_SPEED      EQU 0400h       ;  4.0 px/frame
STOMP_BOUNCE_VEL    EQU 0FD00h      ; -3.0 px/frame

FORM_SMALL          EQU 0
FORM_SUPER          EQU 1
POSE_STAND          EQU 0
POSE_RUN            EQU 1
POSE_JUMP           EQU 2
FACE_RIGHT          EQU 0
FACE_LEFT           EQU 1

player_x            dw 32           ; Whole pixels (0..960)
player_x_frac       db 0            ; 1/256th pixel fraction
player_y            dw 144          ; Whole pixels (row 9)
player_y_frac       db 0            ; 1/256th pixel fraction
player_vx           dw 0
player_vy           dw 0
player_prev_feet_y  dw 160

player_on_ground    db 1
player_form         db FORM_SMALL
player_hp           db 1
player_invuln_timer dw 0
player_stomp_chain  db 0
player_facing       db FACE_RIGHT
player_pose         db POSE_STAND
jump_key_prev       db 0

; --- Module 10: Collision ---
TILE_SKY            EQU 0
TILE_GROUND         EQU 1
TILE_BRICK          EQU 2
TILE_Q_COIN         EQU 3
TILE_Q_MUSHROOM     EQU 4
TILE_EMPTY          EQU 5
TILE_STAIR          EQU 10
TILE_COIN           EQU 11
TILE_FLAGPOLE       EQU 12

HITBOX_X_OFF        EQU 2
HITBOX_W            EQU 12
PIT_DEATH_Y         EQU 192





;======================
;Student 3 Section
;======================


