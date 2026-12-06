HitBlock:
        push bp
        mov  bp,sp
        push ax
        push bx
        push cx
        push dx
        mov  al,[bp+4]                  ; row
        mov  dl,60
        mul  dl
        add  ax,[bp+6]                  ; + column
        mov  bx,ax
        mov  al,[map_work+bx]
        cmp  al,2
        je   hb_brick
        cmp  al,3
        je   hb_coin
        cmp  al,4
        je   hb_mush
        jmp  hb_done
hb_brick:
        cmp  word [h_hp],2
        jne  hb_done                    ; Small Mario only bumps
        mov  byte [map_work+bx],0       ; brick destroyed
        mov  ax,50
        push ax
        call AddScore
        jmp  hb_done
hb_coin:mov  byte [map_work+bx],5       ; becomes an empty block
        mov  ax,200
        push ax
        call AddScore
        call AddCoin
        mov  ax,[bp+6]
        mov  cl,4
        shl  ax,cl
        mov  [pop_x],ax
        mov  ax,[bp+4]
        shl  ax,cl
        sub  ax,16
        mov  [pop_y],ax
        mov  word [pop_timer],12        ; little coin animation
        jmp  hb_done
hb_mush:mov  byte [map_work+bx],5
        push word [bp+6]
        push word [bp+4]
        call SpawnMushroom
hb_done:pop  dx
        pop  cx
        pop  bx
        pop  ax
        pop  bp
        ret  4

; SpawnMushroom(col, row) : put a mushroom on top of the block
SpawnMushroom:
        push bp
        mov  bp,sp
        push ax
        push cx
        push si
        mov  si,enemies
sm_find:cmp  word [si],0
        je   sm_got
        add  si,16
        cmp  si,enemies_end
        jb   sm_find
        jmp  sm_done                    ; no free record
sm_got: mov  word [si],6                ; state 6 = mushroom
        mov  word [si+2],1
        mov  ax,[bp+6]
        mov  cl,4
        shl  ax,cl                      ; x = column * 16
        mov  cx,ax
        mov  ax,si
        add  ax,4
        push ax
        push cx
        call SetFixed
        mov  ax,[bp+4]
        mov  cl,4
        shl  ax,cl
        mov  [si+8],ax                  ; feet y = top of the block
        mov  ax,[c_mush]
        mov  [si+10],ax
        mov  word [si+12],0
sm_done:pop  si
        pop  cx
        pop  ax
        pop  bp
        ret  4

; AddCoin : coins + 1, at 100 coins -> +1 life (max 99) and coins = 0
AddCoin:inc  word [coins]
        cmp  word [coins],100
        jb   ac_done
        mov  word [coins],0
        cmp  word [lives],99
        jae  ac_done
        inc  word [lives]
ac_done:ret
