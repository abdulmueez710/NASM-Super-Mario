
timerisr:
        inc  word [cs:ticks]
        inc  word [cs:subsec]
        cmp  word [cs:subsec],30
        jb   tm_chain
        mov  word [cs:subsec],0
        inc  word [cs:secs]
tm_chain:
        jmp  far [cs:oldtimer]          ; original handler sends the EOI and does IRET

; HookInterrupts : save old vectors, install keyboard + timer, set timer to 30 Hz
HookInterrupts:
        push ax
        push es
        xor  ax,ax
        mov  es,ax
        mov  ax,[es:9*4]
        mov  [oldkb],ax
        mov  ax,[es:9*4+2]
        mov  [oldkb+2],ax
        mov  ax,[es:8*4]
        mov  [oldtimer],ax
        mov  ax,[es:8*4+2]
        mov  [oldtimer+2],ax
        cli
        mov  word [es:9*4],kbisr
        mov  [es:9*4+2],cs
        mov  word [es:8*4],timerisr
        mov  [es:8*4+2],cs
        mov  al,0x36                    ; PIT channel 0, mode 3
        out  0x43,al
        mov  ax,39772                   ; 1193182 / 39772 = about 30 Hz
        out  0x40,al
        mov  al,ah
        out  0x40,al
        sti
        pop  es
        pop  ax
        ret

; UnhookInterrupts : give back keyboard and timer vectors and the 18.2 Hz rate
UnhookInterrupts:
        push ax
        push es
        xor  ax,ax
        mov  es,ax
        cli
        mov  ax,[oldkb]
        mov  [es:9*4],ax
        mov  ax,[oldkb+2]
        mov  [es:9*4+2],ax
        mov  ax,[oldtimer]
        mov  [es:8*4],ax
        mov  ax,[oldtimer+2]
        mov  [es:8*4+2],ax
        mov  al,0x36
        out  0x43,al
        xor  al,al
        out  0x40,al
        out  0x40,al                    ; divisor 0 = 65536 = 18.2 Hz
        sti
        pop  es
        pop  ax
        ret
