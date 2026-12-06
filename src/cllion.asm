HeroBox:
        push ax
        push bx
        call GetHeroX
        mov  bx,ax
        add  ax,2
        mov  [box_l],ax
        add  bx,13
        mov  [box_r],bx
        call GetHeroY
        mov  bx,ax                      ; bx = feet
        dec  ax
        mov  [box_b],ax                 ; bottom = feet - 1
        call HeroHeight
        sub  bx,ax
        mov  [box_t],bx                 ; top = feet - height
        pop  bx
        pop  ax
        ret

; BoxHitsSolid : AX = 1 if the box box_l..box_r, box_t..box_b touches a solid tile
BoxHitsSolid:
        push dx
        mov  dx,[box_t]
bhs_row:mov  ax,[box_l]
        push ax
        push dx
        call SolidAt
        cmp  ax,0
        jne  bhs_out
        mov  ax,[box_r]
        push ax
        push dx
        call SolidAt
        cmp  ax,0
        jne  bhs_out
        cmp  dx,[box_b]
        jge  bhs_out                    ; ax is 0 here
        add  dx,16
        cmp  dx,[box_b]
        jle  bhs_row
        mov  dx,[box_b]
        jmp  bhs_row
bhs_out:pop  dx
        ret

; RectOverlap(x1,y1,w1,h1,x2,y2,w2,h2) : AX = 1 if the rectangles overlap
RectOverlap:
        push bp
        mov  bp,sp
        push bx
        mov  ax,[bp+18]                 ; x1
        mov  bx,[bp+10]
        add  bx,[bp+6]                  ; x2 + w2
        cmp  ax,bx
        jge  ro_no
        mov  ax,[bp+10]                 ; x2
        mov  bx,[bp+18]
        add  bx,[bp+14]                 ; x1 + w1
        cmp  ax,bx
        jge  ro_no
        mov  ax,[bp+16]                 ; y1
        mov  bx,[bp+8]
        add  bx,[bp+4]                  ; y2 + h2
        cmp  ax,bx
        jge  ro_no
        mov  ax,[bp+8]                  ; y2
        mov  bx,[bp+16]
        add  bx,[bp+12]                 ; y1 + h1
        cmp  ax,bx
        jge  ro_no
        mov  ax,1
        jmp  ro_out
ro_no:  xor  ax,ax
ro_out: pop  bx
        pop  bp
        ret  16

; CollectTiles : coins (+200) and flag pole touched, tested with the hitbox
CollectTiles:
        push ax
        push dx
        call HeroBox
        mov  dx,[box_t]
ct_row: mov  ax,[box_l]
        push ax
        push dx
        call CheckPoint
        mov  ax,[box_r]
        push ax
        push dx
        call CheckPoint
        cmp  dx,[box_b]
        jge  ct_done
        add  dx,16
        cmp  dx,[box_b]
        jle  ct_row
        mov  dx,[box_b]
        jmp  ct_row
ct_done:pop  dx
        pop  ax
        ret

; CheckPoint(px, py) : coin tile -> collect, flag tile -> flag_hit = 1
CheckPoint:
        push bp
        mov  bp,sp
        push ax
        push bx
        push cx
        push dx
        push word [bp+6]
        push word [bp+4]
        call GetTile
        cmp  ax,11
        je   cp_coin
        cmp  ax,12
        je   cp_flag
        cmp  ax,14
        je   cp_flag
        jmp  cp_done
cp_flag:mov  word [flag_hit],1
        jmp  cp_done
cp_coin:mov  ax,[bp+4]
        mov  cl,4
        shr  ax,cl                      ; row
        mov  dl,60
        mul  dl
        mov  bx,[bp+6]
        shr  bx,cl                      ; column
        add  bx,ax
        mov  byte [map_work+bx],0       ; coin disappears from the working map
        mov  ax,200
        push ax
        call AddScore
        call AddCoin
cp_done:pop  dx
        pop  cx
        pop  bx
        pop  ax
        pop  bp
        ret  4

; CheckPit : Mario's top below the map bottom (y >= 192) = death by pit
CheckPit:
        push ax
        call HeroBox
        cmp  word [box_t],192
        jl   cpt_done
        mov  word [die_pit],1
        mov  word [die_flag],1
cpt_done:
        pop  ax
        ret

; Hurt : enemy contact (health rules of section 5.7)
Hurt:   cmp  word [h_inv],0
        jne  hu_done                    ; invulnerable: nothing happens
        cmp  word [h_hp],2
        jne  hu_die
        mov  word [h_hp],1              ; Super -> Small, feet stay fixed
        mov  word [h_inv],60            ; 2 seconds of blinking
        ret
hu_die: mov  word [die_flag],1          ; Small Mario dies
hu_done:ret
