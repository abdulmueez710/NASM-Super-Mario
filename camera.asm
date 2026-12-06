; =====================================================================
; src/camera.asm
; Owner : Member 1 (Ibtasam)
; Part  : Module 6 - camera and scrolling
; (included by mario.asm; the order of the %include lines must not change)
; =====================================================================
; =====================================================================
; MODULE 6 : CAMERA AND SCROLLING
; =====================================================================
; UpdateCamera : follow after screen x 160, clamp 0..640, never scroll back, left wall
UpdateCamera:
        push ax
        push bx
        push cx
        call GetHeroX
        mov  cx,ax
        sub  cx,[cam]                   ; screen x
        cmp  cx,160
        jle  uc_wall
        mov  bx,ax
        sub  bx,160                     ; wanted camera
        cmp  bx,640
        jle  uc_max
        mov  bx,640
uc_max: cmp  bx,[cam]
        jle  uc_wall                    ; camera never decreases
        mov  [cam],bx
uc_wall:call GetHeroX
        cmp  ax,[cam]
        jge  uc_done
        mov  ax,[cam]                   ; invisible wall at the left screen edge
        push ax
        call SetHeroX
        mov  word [hvx],0
uc_done:pop  cx
        pop  bx
        pop  ax
        ret
