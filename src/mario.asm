; =====================================================================
;  MARIO.ASM  -  Super Mario Engine  (EL2003 COAL Semester Project)
;  NASM, 16-bit real mode, .COM file, run in DOSBox
;  Build : nasm mario.asm -f bin -o mario.com
;  Only db / dw / dd data directives, no local (dot) labels, no EQU,
;  no instructions beyond the course book (chapters 1 to 10).
; =====================================================================
[org 0x0100]
        jmp  start

; ---- data (same order as in the original single file) ----
%include "src/defs.asm"
%include "src/data.asm"
%include "src/art.asm"
%include "src/level.asm"
%include "src/enmydata.asm"

; =====================================================================
; MODULE 1 : PROGRAM SKELETON AND MAIN LOOP
; =====================================================================
start:
        call InitFont
        call InitGraphicsData
        mov  ax,cs
        add  ax,0x1000                  ; frame buffer = free segment 64 KB above our own
        mov  [bufseg],ax
        call SetVideoMode13
        call SetPalette
        call HookInterrupts
        call NewGame
        xor  ax,ax
        mov  [state],ax                 ; start on the TITLE screen
mainloop:
        mov  ax,[ticks]
ml_wait:cmp  ax,[ticks]                 ; wait until the timer tick changes
        je   ml_wait
        mov  bx,[state]
        shl  bx,1
        call word [bx+state_table]      ; run the handler of the current state
        cmp  word [state],1
        je   ml_next
        mov  word [secs],0              ; the game clock only runs while PLAYING
ml_next:jmp  mainloop

; ---------------------------------------------------------------------
; InitFont : ask the BIOS where the 8x8 ROM font is (INT 10h, AX=1130h)
; In: none   Out: font_seg, font_off   Regs: none changed
InitFont:
        push ax
        push bx
        push cx
        push dx
        push es
        push bp
        mov  ax,0x1130
        mov  bh,3                       ; 8x8 ROM font, characters 0..127
        int  0x10                       ; returns ES:BP
        mov  [font_seg],es
        mov  [font_off],bp
        pop  bp
        pop  es
        pop  dx
        pop  cx
        pop  bx
        pop  ax
        ret

; ---------------------------------------------------------------------
; InitGraphicsData : turn the letters of every sprite/tile into palette numbers
; In: none   Out: sprite data converted in place   Regs: none changed
InitGraphicsData:
        push ax
        push cx
        push dx
        push si
        push di
        push es
        push ds
        pop  es                         ; ES = DS for SCASB
        cld
        mov  si,gfx_start
        mov  dx,gfx_end - gfx_start     ; number of bytes to convert
igd_loop:
        mov  al,[si]
        mov  di,char_map
        mov  cx,17
        repne scasb                     ; look for the letter in char_map
        jne  igd_none
        mov  al,[di+16]                 ; colour_map is the 17 bytes after char_map
        jmp  igd_store
igd_none:
        xor  al,al                      ; unknown letter = transparent
igd_store:
        mov  [si],al
        inc  si
        dec  dx
        jnz  igd_loop
        pop  es
        pop  di
        pop  si
        pop  dx
        pop  cx
        pop  ax
        ret

; ---------------------------------------------------------------------
; st_exit : EXIT state - restore everything and return to DOS (only exit path)
st_exit:
        call UnhookInterrupts           ; keyboard + timer vectors and timer rate
        mov  ax,0x0003
        int  0x10                       ; back to text mode
        mov  ax,0x4c00
        int  0x21

; ---- code, one file per part (same order as in the original single file) ----
%include "src/video.asm"
%include "src/framebuf.asm"
%include "src/sprites.asm"
%include "src/map.asm"
%include "src/keyboard.asm"
%include "src/timer.asm"
%include "src/player.asm"
%include "src/cllion.asm" ; collision.asm
%include "src/camera.asm"
%include "src/blocks.asm"
%include "src/score.asm"
%include "src/enemies.asm"
%include "src/hud.asm"
%include "src/draworld.asm" ; drawworld.asm
%include "src/states.asm"
%include "src/reset.asm"
