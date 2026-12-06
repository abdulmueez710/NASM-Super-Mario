
StartDeath:
        push ax
        mov  ax,3
        push ax
        call SetState
        mov  word [phase_timer],45      ; about 1.5 seconds
        mov  word [hvx],0
        mov  word [hvy],0
        cmp  word [die_pit],0
        jne  sd_done
        mov  ax,[c_dhop]
        mov  [hvy],ax                   ; hop about 48 pixels
sd_done:pop  ax
        ret

; StartWin : points for the contact height, snap to the pole, start the win sequence
StartWin:
        push ax
        push bx
        push cx
        call GetHeroY
        dec  ax
        mov  cl,4
        shr  ax,cl                      ; map row of Mario's feet
        cmp  ax,11
        jbe  sw_row
        mov  ax,11
sw_row: shl  ax,1
        mov  bx,ax
        mov  ax,[flag_pts+bx]
        push ax
        call AddScore
        mov  ax,896                     ; pole column 56 * 16
        push ax
        call SetHeroX
        mov  word [hvx],0
        mov  word [hvy],0
        mov  word [h_ground],0
        mov  word [h_face],0
        mov  word [win_phase],0
        mov  word [bonus_done],0
        mov  ax,5
        push ax
        call SetState
        pop  cx
        pop  bx
        pop  ax
        ret

; st_win : slide down the pole (about 1 s), walk away (about 1 s), then LEVEL COMPLETE
st_win: cmp  word [win_phase],0
        jne  sw_walk
        call GetHeroY
        add  ax,2
        cmp  ax,144                     ; base block top
        jl   swn_set
        mov  ax,144
        mov  word [win_phase],1
        mov  word [phase_timer],30
swn_set:push ax
        call SetHeroY
        jmp  swn_draw
sw_walk:call GetHeroX
        inc  ax
        push ax
        call SetHeroX
        mov  word [h_ground],1
        mov  word [hvx],1
        dec  word [phase_timer]
        jnz  swn_draw
        mov  word [h_hidden],1          ; reaches the castle door
        mov  ax,6
        push ax
        call SetState
        ret
swn_draw:
        call RenderGame
        ret

; ResetLevel : map, enemies, clock, camera, hero (score/coins/lives are kept)
ResetLevel:
        push ax
        push cx
        push si
        push di
        push es
        call ResetMap
        push ds
        pop  es
        cld
        mov  si,enemy_init
        mov  di,enemies
        mov  cx,160
        rep  movsb                      ; enemies, shells, mushrooms back to start
        mov  word [timeleft],300
        mov  word [secs],0
        mov  word [cam],0
        mov  word [hx_lo],0x2000        ; x = 32
        mov  word [hx_hi],0
        mov  word [hy_lo],0xA000        ; feet = 160
        mov  word [hy_hi],0
        mov  word [hvx],0
        mov  word [hvy],0
        mov  word [h_ground],0
        mov  word [h_hp],1              ; always Small after a death
        mov  word [h_inv],0
        mov  word [h_chain],0
        mov  word [h_face],0
        mov  word [h_prevfeet],160
        mov  word [h_hidden],0
        mov  word [die_flag],0
        mov  word [die_pit],0
        mov  word [flag_hit],0
        mov  word [pop_timer],0
        mov  word [win_phase],0
        mov  word [bonus_done],0
        pop  es
        pop  di
        pop  si
        pop  cx
        pop  ax
        ret

; NewGame : score 0, coins 0, lives 3, then a fresh level
NewGame:mov  word [score_lo],0
        mov  word [score_hi],0
        mov  word [coins],0
        mov  word [lives],3
        call ResetLevel
        ret
