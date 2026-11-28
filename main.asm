[org 0x0100]
jmp start

%include "data.asm"
%include "m1_gfx.asm"
%include "m2_ctrl.asm"
%include "m3_logic.asm"

start:
    call init_video             ; Member 1
    call hook_keyboard          ; Member 2 (Module 7)
    call hook_timer             ; Member 2 (Module 8)
    call reset_camera           ; Member 2 (Module 6)
    call reset_game_clock       ; Member 2 (Module 8)
    call reset_player           ; Member 2 (Module 9)

game_loop:
    call wait_next_tick         ; Member 2 (Module 8)
    cmp  byte [key_state + KEY_ESC], 1
    je   exit_game

    call update_player_physics  ; Member 2 (Module 9)
    call move_and_collide_player; Member 2 (Module 10)
    call update_camera          ; Member 2 (Module 6)
    call update_game_clock      ; Member 2 (Module 8)

    ; Member 3 update calls & Member 1 draw calls go here
    jmp  game_loop

exit_game:
    call unhook_timer           ; Member 2 (Module 8)
    call unhook_keyboard        ; Member 2 (Module 7)
    ; call restore_video        ; Member 1 (Text mode 03h)
    mov  ax, 0x4C00
    int  0x21