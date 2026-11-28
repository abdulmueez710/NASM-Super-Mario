;Student 2: Modules 6–10 — Camera, Keyboard/Timer ISRs, Physics, Collision

;=====================================================================
;   Module 6: Camera & Scrolling
;   Module 7: Keyboard Interrupt Handler (INT 09h)
;   Module 8: Timer & Game Clock (INT 1Ch)
;   Module 9: Player Movement & Physics (8.8 Fixed Point)
;   Module 10: Collision Detection (Tiles, Pit, Flag Pole, AABB, Stomp)
; =============================================================================

; ======================================
; MODULE 6: CAMERA AND SCROLLING
; ======================================

reset_camera:
    mov     word [cam_x], 0
    ret

update_camera:
    push    ax
    push    bx

    mov     ax, [player_x]          ; AX = player world X (pixels)

    mov     bx, ax
    sub     bx, [cam_x]             ; BX = screen_x
    cmp     bx, CAMERA_MID_X
    jle     .check_left_wall

    mov     bx, ax
    sub     bx, CAMERA_MID_X        ; new_camera = world_x - 160
    cmp     bx, MAX_CAMERA_X
    jle     .check_monotonic
    mov     bx, MAX_CAMERA_X

.check_monotonic:
    cmp     bx, [cam_x]             ; Never scroll left
    jle     .check_left_wall
    mov     [cam_x], bx

.check_left_wall:
    cmp     ax, [cam_x]             ; Invisible wall at left edge
    jge     .done
    mov     ax, [cam_x]
    mov     [player_x], ax
    mov     byte [player_x_frac], 0
    mov     word [player_vx], 0

.done:
    pop     bx
    pop     ax
    ret

world_to_screen_x:
    push    bp
    mov     bp, sp
    mov     ax, [bp+4]
    sub     ax, [cam_x]
    pop     bp
    ret     2

is_on_screen_x:
    push    bp
    mov     bp, sp
    mov     ax, [bp+4]
    cmp     ax, -16
    jle     .off
    cmp     ax, SCREEN_WIDTH
    jge     .off
    mov     ax, 1
    jmp     .done
.off:
    xor     ax, ax
.done:
    pop     bp
    ret     2

get_camera_tile_start:
    mov     ax, [cam_x]
    mov     bx, ax
    shr     ax, 4
    and     bx, 0Fh
    ret