
SetVideoMode13:
        push ax
        mov  ax,0x0013
        int  0x10
        pop  ax
        ret

; SetPalette : load the 16 custom colours (indexes 16..31) into the VGA DAC
SetPalette:
        push ax
        push cx
        push dx
        push si
        mov  si,pal_table
        mov  cx,16
spal_loop:
        mov  dx,0x3C8
        mov  al,[si]
        out  dx,al                      ; colour number
        inc  dx
        mov  al,[si+1]
        out  dx,al                      ; red
        mov  al,[si+2]
        out  dx,al                      ; green
        mov  al,[si+3]
        out  dx,al                      ; blue
        add  si,4
        loop spal_loop
        pop  si
        pop  dx
        pop  cx
        pop  ax
        ret

; PutPixel(x, y, colour) : one pixel into the frame buffer, clipped
; In: push x ; push y ; push colour      Out: none      Regs: none changed
PutPixel:
        push bp
        mov  bp,sp
        push ax
        push bx
        push cx
        push di
        push es
        mov  ax,[bp+8]                  ; x
        cmp  ax,320
        jae  pp_done                    ; unsigned compare also rejects negatives
        mov  bx,[bp+6]                  ; y
        cmp  bx,200
        jae  pp_done
        mov  es,[bufseg]
        mov  di,bx
        mov  cl,8
        shl  di,cl                      ; y * 256
        mov  cl,6
        shl  bx,cl                      ; y * 64
        add  di,bx                      ; y * 320
        add  di,ax                      ; + x
        mov  al,[bp+4]
        mov  [es:di],al
pp_done:pop  es
        pop  di
        pop  cx
        pop  bx
        pop  ax
        pop  bp
        ret  6

; FillRect(x, y, w, h, colour) : filled rectangle, clipped to the screen
; In: push x ; y ; w ; h ; colour        Out: none      Regs: none changed
FillRect:
        push bp
        mov  bp,sp
        push ax
        push bx
        push cx
        push dx
        push si
        push di
        push es
        mov  es,[bufseg]
        mov  ax,[bp+12]                 ; x
        mov  dx,ax
        add  dx,[bp+8]                  ; right edge (exclusive)
        cmp  ax,0
        jge  fr_xok
        xor  ax,ax                      ; clip left edge
fr_xok: cmp  dx,320
        jle  fr_rok
        mov  dx,320                     ; clip right edge
fr_rok: sub  dx,ax                      ; visible width
        jle  fr_done
        mov  si,dx                      ; si = width
        mov  bx,[bp+10]                 ; bx = current y
        mov  dx,[bp+6]                  ; dx = rows left
        cld
fr_row: cmp  dx,0
        jle  fr_done
        cmp  bx,0
        jl   fr_next
        cmp  bx,200
        jge  fr_done
        mov  di,bx
        mov  cl,8
        shl  di,cl                      ; y * 256
        push bx
        mov  cl,6
        shl  bx,cl                      ; y * 64
        add  di,bx
        pop  bx
        add  di,ax                      ; + x
        push ax
        mov  al,[bp+4]
        mov  cx,si
        rep  stosb                      ; one row
        pop  ax
fr_next:inc  bx
        dec  dx
        jmp  fr_row
fr_done:pop  es
        pop  di
        pop  si
        pop  dx
        pop  cx
        pop  bx
        pop  ax
        pop  bp
        ret  10

; DrawRectList(ptr) : draw records x,y,w,h,colour until w = 0
DrawRectList:
        push bp
        mov  bp,sp
        push ax
        push si
        mov  si,[bp+4]
drl_loop:
        cmp  word [si+4],0
        je   drl_done
        push word [si]
        push word [si+2]
        push word [si+4]
        push word [si+6]
        push word [si+8]
        call FillRect
        add  si,10
        jmp  drl_loop
drl_done:
        pop  si
        pop  ax
        pop  bp
        ret  2
