
ClearFrame:
        push ax
        push cx
        push di
        push es
        mov  es,[bufseg]
        cld
        xor  di,di
        mov  ax,0x1010                  ; colour 16 twice = sky
        mov  cx,32000
        rep  stosw
        xor  di,di
        xor  ax,ax
        mov  cx,2560                    ; top 16 rows = HUD strip
        rep  stosw
        mov  di,61440                   ; row 192
        mov  cx,1280                    ; bottom 8 rows stay black
        rep  stosw
        pop  es
        pop  di
        pop  cx
        pop  ax
        ret

; Present : copy the frame buffer to video memory with one block move
Present:
        push ax
        push cx
        push si
        push di
        push ds
        push es
        mov  ax,[bufseg]
        mov  ds,ax
        mov  ax,0xA000
        mov  es,ax
        xor  si,si
        xor  di,di
        mov  cx,32000
        cld
        rep  movsw
        pop  es
        pop  ds
        pop  di
        pop  si
        pop  cx
        pop  ax
        ret
