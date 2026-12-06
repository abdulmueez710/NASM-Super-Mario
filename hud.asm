; =====================================================================
; src/hud.asm
; Owner : Member 1 (Ibtasam)
; Part  : Module 13 - text, numbers, HUD
; (included by mario.asm; the order of the %include lines must not change)
; =====================================================================
; =====================================================================
; MODULE 13 : TEXT, NUMBERS, HUD
; =====================================================================
; DrawChar(x, y, ch, colour, scale) : 8x8 ROM font, each lit pixel = scale x scale block
DrawChar:
        push bp
        mov  bp,sp
        push ax
        push bx
        push cx
        push dx
        push si
        push di
        push es
        mov  es,[font_seg]
        mov  si,[bp+8]
        mov  cl,3
        shl  si,cl
        add  si,[font_off]              ; si = glyph (8 bytes)
        cmp  word [bp+4],1
        jne  dc_gen
        mov  ax,[bufseg]                ; fast path for scale 1: write pixels directly
        push ds
        mov  ds,ax
        mov  di,[bp+10]
        mov  cl,8
        shl  di,cl
        mov  ax,[bp+10]
        mov  cl,6
        shl  ax,cl
        add  di,ax
        add  di,[bp+12]                 ; di = y * 320 + x
        mov  al,[bp+6]                  ; colour
        mov  dx,8
dcf_row:mov  bl,[es:si]
        inc  si
        mov  cx,8
        push di
dcf_bit:test bl,0x80
        jz   dcf_skip
        mov  [di],al
dcf_skip:
        shl  bl,1
        inc  di
        loop dcf_bit
        pop  di
        add  di,320
        dec  dx
        jnz  dcf_row
        pop  ds
        jmp  dc_exit
dc_gen: xor  dx,dx                      ; general path: glyph row
dc_row: mov  bl,[es:si]
        inc  si
        xor  cx,cx                      ; glyph column
dc_col: test bl,0x80
        jz   dc_next
        mov  al,cl
        mul  byte [bp+4]
        add  ax,[bp+12]
        push ax                         ; x
        mov  al,dl
        mul  byte [bp+4]
        add  ax,[bp+10]
        push ax                         ; y
        push word [bp+4]
        push word [bp+4]
        push word [bp+6]
        call FillRect
dc_next:shl  bl,1
        inc  cx
        cmp  cx,8
        jb   dc_col
        inc  dx
        cmp  dx,8
        jb   dc_row
dc_exit:pop  es
        pop  di
        pop  si
        pop  dx
        pop  cx
        pop  bx
        pop  ax
        pop  bp
        ret  10

; DrawString(x, y, str, colour, scale) : zero-terminated string
DrawString:
        push bp
        mov  bp,sp
        push ax
        push bx
        push cx
        push si
        mov  si,[bp+8]
        mov  bx,[bp+12]
ds_next:mov  al,[si]
        cmp  al,0
        je   ds_end
        xor  ah,ah
        push bx
        push word [bp+10]
        push ax
        push word [bp+6]
        push word [bp+4]
        call DrawChar
        mov  ax,[bp+4]
        mov  cl,3
        shl  ax,cl
        add  bx,ax                      ; x += 8 * scale
        inc  si
        jmp  ds_next
ds_end: pop  si
        pop  cx
        pop  bx
        pop  ax
        pop  bp
        ret  10

; DrawTextList(ptr) : records x,y,str,colour,scale until x = 0
DrawTextList:
        push bp
        mov  bp,sp
        push si
        mov  si,[bp+4]
dtl_loop:
        cmp  word [si],0
        je   dtl_done
        push word [si]
        push word [si+2]
        push word [si+4]
        push word [si+6]
        push word [si+8]
        call DrawString
        add  si,10
        jmp  dtl_loop
dtl_done:
        pop  si
        pop  bp
        ret  2

; DrawNumber(x, y, lo, hi, digits, colour) : 32-bit number, zero padded.
; Repeated division by 10, remainders pushed on the stack, popped in reverse.
DrawNumber:
        push bp
        mov  bp,sp
        push ax
        push bx
        push cx
        push dx
        push si
        push di
        mov  si,[bp+8]                  ; hi word
        mov  di,[bp+10]                 ; lo word
        mov  cx,[bp+6]                  ; digit count
        mov  bx,10
dn_div: mov  ax,si
        xor  dx,dx
        div  bx                         ; high word / 10
        mov  si,ax
        mov  ax,di
        div  bx                         ; (remainder:low) / 10
        mov  di,ax
        push dx                         ; digit
        loop dn_div
        mov  cx,[bp+6]
        mov  bx,[bp+14]                 ; x
dn_draw:pop  ax
        add  ax,'0'
        push bx
        push word [bp+12]
        push ax
        push word [bp+4]
        mov  ax,1
        push ax
        call DrawChar
        add  bx,8
        loop dn_draw
        pop  di
        pop  si
        pop  dx
        pop  cx
        pop  bx
        pop  ax
        pop  bp
        ret  12

; Num(x, y, value, digits) : DrawNumber for a 16-bit value in white
Num:    push bp
        mov  bp,sp
        push ax
        push word [bp+10]
        push word [bp+8]
        push word [bp+6]
        xor  ax,ax
        push ax
        push word [bp+4]
        mov  ax,15
        push ax
        call DrawNumber
        pop  ax
        pop  bp
        ret  8

; DrawHUD : score, coins, world, time, lives, hearts (top 16 pixel strip)
DrawHUD:
        push ax
        mov  ax,hud_labels
        push ax
        call DrawTextList
        mov  ax,4                       ; score, 6 digits (32 bit)
        push ax
        mov  ax,8
        push ax
        push word [score_lo]
        push word [score_hi]
        mov  ax,6
        push ax
        mov  ax,15
        push ax
        call DrawNumber
        mov  ax,72                      ; coins
        push ax
        mov  ax,8
        push ax
        push word [coins]
        mov  ax,2
        push ax
        call Num
        mov  ax,160                     ; time
        push ax
        mov  ax,8
        push ax
        push word [timeleft]
        mov  ax,3
        push ax
        call Num
        mov  ax,212                     ; lives
        push ax
        mov  ax,8
        push ax
        push word [lives]
        mov  ax,2
        push ax
        call Num
        mov  ax,268                     ; heart 1 is always full
        push ax
        xor  ax,ax
        push ax
        mov  ax,spr_heart_full
        push ax
        xor  ax,ax
        push ax
        mov  ax,16
        push ax
        call DrawSprite
        mov  ax,288                     ; heart 2 depends on HP
        push ax
        xor  ax,ax
        push ax
        mov  ax,spr_heart_empty
        cmp  word [h_hp],2
        jne  hud_h2
        mov  ax,spr_heart_full
hud_h2: push ax
        xor  ax,ax
        push ax
        mov  ax,16
        push ax
        call DrawSprite
        pop  ax
        ret
