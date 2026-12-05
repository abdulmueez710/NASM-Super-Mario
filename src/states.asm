

st_playing:
        mov  ax,0x19                    ; P = pause
        push ax
        call TestHit
        cmp  ax,0
        je   stp_esc
        mov  ax,2
        push ax
        call SetState
        ret
stp_esc:mov  ax,0x01                    ; Esc = back to title
        push ax
        call TestHit
        cmp  ax,0
        je   stp_run
        xor  ax,ax
        push ax
        call SetState
        ret
stp_run:call DebugKeys
        inc  word [anim]
        call UpdateHero                 ; step 3
        call UpdateEnemies              ; step 4
        call EnemyInteract
        call ResolveHeroEntities        ; step 5
        call CollectTiles
        call CountClock                 ; step 6
        call CheckPit                   ; step 7
        cmp  word [die_flag],0
        je   stp_flag
        call StartDeath
        ret
stp_flag:
        cmp  word [flag_hit],0
        je   stp_draw
        call StartWin
        ret
stp_draw:
        call UpdateCamera               ; step 8
        call RenderGame                 ; steps 9, 10
        ret

; DebugKeys (listed in the README): F1 time=5, F2 coins=99, F3 Super Mario
DebugKeys:
        push ax
        mov  ax,0x3B
        push ax
        call TestHit
        cmp  ax,0
        je   dk_2
        mov  word [timeleft],5
dk_2:   mov  ax,0x3C
        push ax
        call TestHit
        cmp  ax,0
        je   dk_3
        mov  word [coins],99
dk_3:   mov  ax,0x3D
        push ax
        call TestHit
        cmp  ax,0
        je   dk_done
        mov  word [h_hp],2
dk_done:pop  ax
        ret

; CountClock : game seconds from the timer ISR, invulnerability and coin pop timers
CountClock:
        push ax
cc_loop:cmp  word [secs],0
        je   cc_inv
        cli
        dec  word [secs]
        sti
        dec  word [timeleft]
        jnz  cc_loop
        mov  word [die_flag],1          ; clock reached 0
        mov  word [secs],0
cc_inv: cmp  word [h_inv],0
        je   cc_pop
        dec  word [h_inv]
cc_pop: cmp  word [pop_timer],0
        je   cc_done
        dec  word [pop_timer]
cc_done:pop  ax
        ret

; st_paused : picture stays, only the PAUSED box is drawn
st_paused:
        mov  ax,0x19
        push ax
        call TestHit
        cmp  ax,0
        je   stpa_esc
        mov  ax,1
        push ax
        call SetState
        ret
stpa_esc:
        mov  ax,0x01
        push ax
        call TestHit
        cmp  ax,0
        je   stpa_draw
        xor  ax,ax
        push ax
        call SetState
        ret
stpa_draw:
        mov  ax,100
        push ax
        mov  ax,84
        push ax
        mov  ax,120
        push ax
        mov  ax,36
        push ax
        xor  ax,ax
        push ax
        call FillRect
        mov  ax,112
        push ax
        mov  ax,94
        push ax
        mov  ax,s_paused
        push ax
        mov  ax,14
        push ax
        mov  ax,2
        push ax
        call DrawString
        call Present
        ret

; st_title : menu with Up / Down / Enter / Esc
st_title:
        mov  ax,0x48                    ; Up
        push ax
        call TestHit
        cmp  ax,0
        je   stt_down
        mov  word [menu_sel],0
stt_down:
        mov  ax,0x50                    ; Down
        push ax
        call TestHit
        cmp  ax,0
        je   stt_enter
        mov  word [menu_sel],1
stt_enter:
        mov  ax,0x1C
        push ax
        call TestHit
        cmp  ax,0
        je   stt_esc
        cmp  word [menu_sel],0
        jne  stt_quit
        call NewGame
        mov  ax,1
        push ax
        call SetState                   ; START GAME
        ret
stt_quit:
        mov  ax,8
        push ax
        call SetState                   ; EXIT
        ret
stt_esc:mov  ax,0x01
        push ax
        call TestHit
        cmp  ax,0
        je   stt_draw
        mov  ax,8
        push ax
        call SetState
        ret
stt_draw:
        call DrawTitleScreen
        call Present
        ret

; DrawTitleScreen : panel, texts, menu arrow, and a strip showing the 16 custom colours
DrawTitleScreen:
        push ax
        push bx
        push cx
        call ClearFrame
        mov  ax,title_rects
        push ax
        call DrawRectList
        mov  ax,title_texts
        push ax
        call DrawTextList
        mov  ax,64                      ; arrow next to the selected entry
        push ax
        mov  ax,110
        cmp  word [menu_sel],0
        je   dts_arrow
        mov  ax,132
dts_arrow:
        push ax
        mov  ax,s_arrow
        push ax
        mov  ax,14
        push ax
        mov  ax,2
        push ax
        call DrawString
        mov  cx,24                      ; colour test strip: x position
        mov  bx,16                      ; colour number
dts_sw: push cx
        mov  ax,180
        push ax
        mov  ax,16
        push ax
        mov  ax,10
        push ax
        push bx
        call FillRect
        add  cx,17
        inc  bx
        cmp  bx,32
        jb   dts_sw
        pop  cx
        pop  bx
        pop  ax
        ret

; st_dying : step 1-2 of section 5.8 - death animation, no collisions
st_dying:
        mov  ax,hy_lo
        push ax
        push word [hvy]
        call AddFixed
        mov  ax,[hvy]
        add  ax,[c_grav]
        add  ax,[c_grav]                ; faster fall in the animation
        mov  [hvy],ax
        mov  word [h_ground],0          ; jumping pose
        call RenderGame
        dec  word [phase_timer]
        jnz  sdy_ret
        dec  word [lives]
        cmp  word [lives],0
        jne  sdy_lost
        mov  ax,7                       ; no lives left: GAME OVER
        push ax
        call SetState
        ret
sdy_lost:
        mov  ax,4                       ; LIFE LOST screen for 2 seconds
        push ax
        call SetState
        mov  word [phase_timer],60
sdy_ret:ret

; st_lifelost : world name, Mario icon and lives left, then restart the level
st_lifelost:
        call BlackScreen
        mov  ax,lost_texts
        push ax
        call DrawTextList
        mov  ax,128
        push ax
        mov  ax,96
        push ax
        mov  ax,spr_small_stand
        push ax
        xor  ax,ax
        push ax
        mov  ax,16
        push ax
        call DrawSprite
        mov  ax,180
        push ax
        mov  ax,104
        push ax
        push word [lives]
        mov  ax,2
        push ax
        call Num
        call Present
        dec  word [phase_timer]
        jnz  stl_ret
        call ResetLevel
        mov  ax,1
        push ax
        call SetState
stl_ret:ret

; BlackScreen : whole frame buffer black
BlackScreen:
        push ax
        call ClearFrame
        xor  ax,ax
        push ax
        push ax
        mov  ax,320
        push ax
        mov  ax,200
        push ax
        xor  ax,ax
        push ax
        call FillRect
        pop  ax
        ret

; st_gameover : final score, Enter returns to the title
st_gameover:
        mov  ax,0x1C
        push ax
        call TestHit
        cmp  ax,0
        je   sgo_draw
        xor  ax,ax
        push ax
        call SetState
        ret
sgo_draw:
        call BlackScreen
        mov  ax,over_texts
        push ax
        call DrawTextList
        mov  ax,136
        push ax
        mov  ax,114
        push ax
        push word [score_lo]
        push word [score_hi]
        mov  ax,6
        push ax
        mov  ax,14
        push ax
        call DrawNumber
        call Present
        ret

; st_complete : Level Complete screen, time bonus (time x 50) added once
st_complete:
        cmp  word [bonus_done],0
        jne  sco_input
        mov  ax,[timeleft]
        mov  bx,50
        mul  bx                         ; ax = time * 50 (max 15000)
        push ax
        call AddScore
        mov  word [bonus_done],1
sco_input:
        mov  ax,0x1C
        push ax
        call TestHit
        cmp  ax,0
        je   sco_draw
        xor  ax,ax
        push ax
        call SetState
        ret
sco_draw:
        call BlackScreen
        mov  ax,done_texts
        push ax
        call DrawTextList
        mov  ax,160
        push ax
        mov  ax,90
        push ax
        push word [score_lo]
        push word [score_hi]
        mov  ax,6
        push ax
        mov  ax,14
        push ax
        call DrawNumber
        mov  ax,160
        push ax
        mov  ax,106
        push ax
        push word [coins]
        mov  ax,2
        push ax
        call Num
        mov  ax,176
        push ax
        mov  ax,122
        push ax
        push word [timeleft]
        mov  ax,3
        push ax
        call Num
        call Present
        ret
