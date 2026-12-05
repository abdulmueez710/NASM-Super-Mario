
DrawSprite:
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
        mov  si,[bp+8]                  ; si = start of current sprite row
        mov  dx,[bp+10]                 ; dx = screen y of current row
        mov  bx,[bp+4]                  ; bx = rows left
dsp_row:cmp  bx,0
        jg   dsp_go
        jmp  dsp_done
dsp_go:         cmp  dx,0
        jl   dsp_next
        cmp  dx,200
        jge  dsp_next
        mov  di,dx
        mov  cl,8
        shl  di,cl
        mov  ax,dx
        mov  cl,6
        shl  ax,cl
        add  di,ax                      ; di = y * 320
        push bx
        push dx
        xor  cx,cx                      ; cx = column 0..15
dsp_pix:mov  bx,[bp+12]
        add  bx,cx                      ; bx = screen x
        cmp  bx,0
        jl   dsp_skip
        cmp  bx,320
        jge  dsp_skip
        mov  dx,cx                      ; source column
        test word [bp+6],1
        jz   dsp_src
        mov  dx,15
        sub  dx,cx                      ; mirrored
dsp_src:push bx
        mov  bx,dx
        mov  al,[si+bx]                 ; pixel
        pop  bx
        cmp  al,0
        je   dsp_skip
        push di
        add  di,bx
        mov  [es:di],al
        pop  di
dsp_skip:
        inc  cx
        cmp  cx,16
        jb   dsp_pix
        pop  dx
        pop  bx
dsp_next:
        add  si,16
        inc  dx
        dec  bx
        jmp  dsp_row
dsp_done:
        pop  es
        pop  di
        pop  si
        pop  dx
        pop  cx
        pop  bx
        pop  ax
        pop  bp
        ret  10
