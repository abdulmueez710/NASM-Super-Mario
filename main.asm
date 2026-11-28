[org 0x0100]
jmp start

%include "data.asm"
%include "m1_gfx.asm"
%include "m2_ctrl.asm"
%include "m3_logic.asm"

start:
    call init_video      ; From m1_gfx.asm
    call hook_keyboard   ; From m2_ctrl.asm
    call hook_timer      ; From m2_ctrl.asm

game_loop:
    ; Call each member's update/draw routines here
    jmp game_loop

exit_game:
    mov ax, 0x4C00
    int 0x21