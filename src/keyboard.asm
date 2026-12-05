
kbisr:  push ax
        push bx
        in   al,0x60                    ; scan code
        cmp  al,0xE0
        je   kb_eoi
        cmp  al,0xE1
        je   kb_eoi
        mov  bl,al
        and  bl,0x7F
        xor  bh,bh                      ; bx = code without the release bit
        test al,0x80
        jnz  kb_release
        cmp  byte [cs:keys+bx],0
        jne  kb_held
        mov  byte [cs:hit+bx],1         ; newly pressed
kb_held:mov  byte [cs:keys+bx],1
        jmp  kb_eoi
kb_release:
        mov  byte [cs:keys+bx],0
kb_eoi: mov  al,0x20
        out  0x20,al                    ; end of interrupt
        pop  bx
        pop  ax
        iret

; TestHit(code) : AX = 1 if the key was newly pressed since last asked (then cleared)
TestHit:
        push bp
        mov  bp,sp
        push bx
        mov  bx,[bp+4]
        xor  ax,ax
        mov  al,[hit+bx]
        mov  byte [hit+bx],0
        pop  bx
        pop  bp
        ret  2

; SetState(n) : change the game state and forget old key presses
SetState:
        push bp
        mov  bp,sp
        push ax
        push cx
        push di
        push es
        mov  ax,[bp+4]
        mov  [state],ax
        push ds
        pop  es
        mov  di,hit
        mov  cx,128
        xor  al,al
        cld
        rep  stosb
        pop  es
        pop  di
        pop  cx
        pop  ax
        pop  bp
        ret  2
