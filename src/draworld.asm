
DrawHero:
        push ax
        push bx
        push dx
        cmp  word [h_hidden],0
        jne  dh_done
        test word [h_inv],2
        jnz  dh_done                    ; blink: skip every second pair of frames
        xor  bx,bx                      ; pose 0 = stand
        cmp  word [h_ground],0
        jne  dh_ground
        mov  bx,2                       ; jump pose
        jmp  dh_form
dh_ground:
        cmp  word [hvx],0
        je   dh_form
        test word [anim],4
        jz   dh_form
        mov  bx,1                       ; run pose
dh_form:cmp  word [h_hp],2
        jne  dh_small
        add  bx,3
dh_small:
        shl  bx,1
        mov  bx,[hero_sprites+bx]
        call GetHeroX
        sub  ax,[cam]
        push ax                         ; x on screen
        call HeroHeight
        mov  dx,ax
        call GetHeroY
        sub  ax,dx
        push ax                         ; y = feet - height
        push bx
        push word [h_face]
        push dx
        call DrawSprite
dh_done:pop  dx
        pop  bx
        pop  ax
        ret

; DrawEntities : enemies, shells, mushrooms and the popping coin
DrawEntities:
        push ax
        push bx
        push si
        mov  si,enemies
de_loop:mov  bx,[si]
        cmp  bx,0
        je   de_skip
        cmp  word [si+2],0
        je   de_skip
        jmp  de_go
de_skip:jmp  de_next
de_go:
        mov  al,[si+5]
        mov  ah,[si+6]
        sub  ax,[cam]                   ; screen x
        cmp  ax,-16
        jle  de_next
        cmp  ax,320
        jl   de_vis
        jmp  de_next
de_vis: shl  bx,1
        mov  bx,[ent_sprite+bx]
        push ax                         ; x
        mov  ax,[si+8]
        sub  ax,16
        push ax                         ; y
        push bx                         ; sprite
        xor  ax,ax
        cmp  word [si],1
        jne  de_dir
        mov  ax,[anim]
        shr  ax,1
        shr  ax,1
        shr  ax,1
        and  ax,1                       ; Goomba feet swap every 8 frames
        jmp  de_flag
de_dir: cmp  word [si+10],0
        jle  de_flag
        mov  ax,1                       ; art faces left, mirror when moving right
de_flag:push ax
        mov  ax,16
        push ax
        call DrawSprite
de_next:add  si,16
        cmp  si,enemies_end
        jae  de_after
        jmp  de_loop
de_after:
        cmp  word [pop_timer],0
        je   de_done
        mov  ax,[pop_x]
        sub  ax,[cam]
        push ax
        mov  ax,12
        sub  ax,[pop_timer]
        shl  ax,1
        mov  bx,[pop_y]
        sub  bx,ax
        push bx
        mov  ax,spr_coin
        push ax
        xor  ax,ax
        push ax
        mov  ax,16
        push ax
        call DrawSprite
de_done:pop  si
        pop  bx
        pop  ax
        ret

; RenderGame : steps 9 and 10 - clear, draw everything into the buffer, copy to screen
RenderGame:
        call ClearFrame
        call DrawMap
        call DrawEntities
        call DrawHero
        call DrawHUD
        call Present
        ret
