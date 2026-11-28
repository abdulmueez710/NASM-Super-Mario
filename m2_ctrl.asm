;Student 2: Modules 6–10 — Camera, Keyboard/Timer ISRs, Physics, Collision

;=============================================
; MODULE 6: CAMERA AND SCROLLING (camera.asm)
;=============================================

; --- Constants ---
SCREEN_WIDTH        EQU 320
CAMERA_MID_X        EQU 160
LEVEL_WIDTH_TILES   EQU 60
LEVEL_WIDTH_PX      EQU (LEVEL_WIDTH_TILES * 16)    ; 960 pixels
MAX_CAMERA_X        EQU (LEVEL_WIDTH_PX - SCREEN_WIDTH) ; 640 pixels

; --- Data ---
camera_x            dw 0        ; World X of the left edge of the screen (pixels)

; Procedure: ResetCamera
; Purpose:   Resets camera_x to 0 on new game or new life.
; Inputs:    None
; Outputs:   camera_x = 0
; Registers: None changed
ResetCamera:
    mov     word [camera_x], 0
    ret

; Procedure: UpdateCamera
; Purpose:   Updates camera_x after Mario moves (Section 5.3 rules).
;            Scrolls right if Mario's screen_x > 160, clamps to MAX_CAMERA_X,
;            never scrolls left, and blocks Mario at the left screen edge.
; Inputs:    None (reads/clamps mario_x and mario_vx from Module 9)
; Outputs:   Updates camera_x; clamps mario_x and mario_vx if at left edge
; Registers: None changed
UpdateCamera:
    push    ax
    push    bx

    ; Extract whole-pixel part of Mario's 8.8 fixed-point world X
    mov     ax, [mario_x]
    sar     ax, 8                   ; AX = mario_world_x (pixels)

    ; 1. Compute screen_x = mario_world_x - camera_x
    mov     bx, ax
    sub     bx, [camera_x]          ; BX = screen_x

    ; 2. If screen_x > 160, new_camera = mario_world_x - 160
    cmp     bx, CAMERA_MID_X
    jle     .check_left_wall

    mov     bx, ax
    sub     bx, CAMERA_MID_X        ; BX = new_camera

    ; 3. Clamp new_camera to MAX_CAMERA_X
    cmp     bx, MAX_CAMERA_X
    jle     .check_monotonic
    mov     bx, MAX_CAMERA_X

.check_monotonic:
    ; 4. Never decrease camera_x: camera_x = max(camera_x, new_camera)
    cmp     bx, [camera_x]
    jle     .check_left_wall
    mov     [camera_x], bx

.check_left_wall:
    ; 5. Left wall: if mario_world_x < camera_x, clamp to camera_x and vx = 0
    cmp     ax, [camera_x]
    jge     .done

    mov     ax, [camera_x]
    shl     ax, 8                   ; Convert back to 8.8 fixed point
    mov     [mario_x], ax
    mov     word [mario_vx], 0

.done:
    pop     bx
    pop     ax
    ret

; Procedure: WorldToScreenX
; Purpose:   Converts a world X pixel coordinate to a screen X coordinate.
; Inputs:    [bp+4] = world_x (word, pixels)
; Outputs:   AX = screen_x (signed word)
; Registers: AX
WorldToScreenX:
    push    bp
    mov     bp, sp

    mov     ax, [bp+4]
    sub     ax, [camera_x]

    pop     bp
    ret     2

; Procedure: IsOnScreenX
; Purpose:   Checks if an object's screen_x is visible (-16 < screen_x < 320).
; Inputs:    [bp+4] = screen_x (signed word)
; Outputs:   AX = 1 if visible, 0 if off-screen
; Registers: AX
IsOnScreenX:
    push    bp
    mov     bp, sp

    mov     ax, [bp+4]
    cmp     ax, -16
    jle     .off_screen
    cmp     ax, SCREEN_WIDTH
    jge     .off_screen

    mov     ax, 1
    jmp     .done

.off_screen:
    xor     ax, ax

.done:
    pop     bp
    ret     2

; Procedure: GetCameraTileStart
; Purpose:   Returns the first visible tile column and sub-tile pixel offset.
;            Used by Student 1's DrawMap for smooth 1-pixel scrolling.
; Inputs:    None
; Outputs:   AX = first_col (camera_x / 16)
;            BX = pixel_offset (camera_x mod 16)
; Registers: AX, BX
GetCameraTileStart:
    mov     ax, [camera_x]
    mov     bx, ax
    shr     ax, 4                   ; AX = camera_x >> 4
    and     bx, 0Fh                 ; BX = camera_x & 15
    ret