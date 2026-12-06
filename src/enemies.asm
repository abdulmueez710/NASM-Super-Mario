
UpdateEnemies:
        push si
        mov  si,enemies
ue_loop:cmp  word [si],0
        je   ue_next
        push si
        call UpdateOneEnemy
ue_next:add  si,16
        cmp  si,enemies_end
        jb   ue_loop
        pop  si
        ret

; UpdateOneEnemy(ptr) : activation, removal, timers, movement, gravity
UpdateOneEnemy:
        push bp
        mov  bp,sp
        push ax
        push dx
        push si
        mov  si,[bp+4]
        mov  al,[si+5]
        mov  ah,[si+6]
        mov  dx,ax                      ; dx = x in pixels
        cmp  word [si+2],0
        jne  uo_active
        mov  ax,dx
        sub  ax,[cam]
        cmp  ax,336                     ; starts walking one tile before the screen edge
        jl   uo_wake
        jmp  uo_done
uo_wake:        mov  word [si+2],1
uo_active:
        mov  ax,[cam]
        sub  ax,32
        cmp  dx,ax
        jl   uo_remove                  ; far left of the camera
        cmp  word [si+8],208
        jge  uo_remove                  ; fell below the map
        cmp  word [si+12],0
        je   uo_state
        dec  word [si+12]               ; flat timer / kick grace timer
        cmp  word [si],2
        jne  uo_state
        cmp  word [si+12],0
        je   uo_remove                  ; flat Goomba finished
uo_state:
        cmp  word [si],2
        je   uo_done                    ; flat Goomba does not move
        cmp  word [si],4
        je   uo_grav                    ; still shell only falls
        mov  ax,si
        add  ax,4
        push ax
        push word [si+10]
        call AddFixed                   ; x += speed
        push si
        call EntityTurnCheck
uo_grav:push si
        call EntityGravity
        jmp  uo_done
uo_remove:
        mov  word [si],0
uo_done:pop  si
        pop  dx
        pop  ax
        pop  bp
        ret  2

; EntityTurnCheck(ptr) : wall ahead (all) or platform edge (Koopa) -> undo move + turn
EntityTurnCheck:
        push bp
        mov  bp,sp
        push ax
        push bx
        push dx
        push si
        mov  si,[bp+4]
        mov  al,[si+5]
        mov  ah,[si+6]
        mov  bx,ax                      ; leading edge x
        cmp  word [si+10],0
        jle  et_test
        add  bx,15                      ; moving right: right side
et_test:mov  dx,[si+8]
        sub  dx,8                       ; middle of the body
        push bx
        push dx
        call SolidAt
        cmp  ax,0
        jne  et_turn
        cmp  word [si],3
        jne  et_done
        mov  dx,[si+8]
        inc  dx                         ; one pixel below the feet
        push bx
        push dx
        call SolidAt
        cmp  ax,0
        jne  et_done                    ; floor continues
et_turn:mov  ax,[si+10]
        not  ax
        inc  ax                         ; vx = -vx
        mov  [si+10],ax
        mov  bx,si
        add  bx,4
        push bx
        push ax
        call AddFixed                   ; undo the step by moving with the new speed
et_done:pop  si
        pop  dx
        pop  bx
        pop  ax
        pop  bp
        ret  2

; EntityGravity(ptr) : fall 2 pixels per frame while no floor under the centre
EntityGravity:
        push bp
        mov  bp,sp
        push ax
        push dx
        push si
        mov  si,[bp+4]
        mov  al,[si+5]
        mov  ah,[si+6]
        add  ax,8
        mov  dx,[si+8]
        push ax
        push dx
        call SolidAt
        cmp  ax,0
        jne  eg_done
        add  word [si+8],2
eg_done:pop  si
        pop  dx
        pop  ax
        pop  bp
        ret  2

; EnemyInteract : shells kill other enemies (+500), walkers bump and turn
EnemyInteract:
        push si
        push di
        mov  si,enemies
ei_outer:
        cmp  word [si],0
        je   ei_nexti
        mov  di,si
        add  di,16
ei_inner:
        cmp  di,enemies_end
        jae  ei_nexti
        cmp  word [di],0
        je   ei_nextj
        push si
        push di
        call EnemyPair
ei_nextj:
        add  di,16
        jmp  ei_inner
ei_nexti:
        add  si,16
        cmp  si,enemies_end
        jb   ei_outer
        pop  di
        pop  si
        ret

; EnemyPair(a, b) : interaction of two records
EnemyPair:
        push bp
        mov  bp,sp
        push ax
        push si
        push di
        mov  si,[bp+6]
        mov  di,[bp+4]
        cmp  word [si+2],0
        je   ep_exit
        cmp  word [di+2],0
        je   ep_exit
        cmp  word [si],2
        je   ep_exit
        cmp  word [si],6
        je   ep_exit
        cmp  word [di],2
        je   ep_exit
        cmp  word [di],6
        je   ep_exit
        jmp  ep_go
ep_exit:jmp  ep_done
ep_go:  mov  al,[si+5]
        mov  ah,[si+6]
        push ax                         ; x1
        mov  ax,[si+8]
        sub  ax,16
        push ax                         ; y1
        mov  ax,16
        push ax
        push ax                         ; w1, h1
        mov  al,[di+5]
        mov  ah,[di+6]
        push ax                         ; x2
        mov  ax,[di+8]
        sub  ax,16
        push ax                         ; y2
        mov  ax,16
        push ax
        push ax                         ; w2, h2
        call RectOverlap
        cmp  ax,0
        je   ep_done
        cmp  word [si],5
        jne  ep_second
        cmp  word [di],5
        je   ep_done                    ; two sliding shells ignore each other
        mov  word [di],0                ; sliding shell removes the other enemy
        mov  ax,500
        push ax
        call AddScore
        jmp  ep_done
ep_second:
        cmp  word [di],5
        jne  ep_bump
        mov  word [si],0
        mov  ax,500
        push ax
        call AddScore
        jmp  ep_done
ep_bump:push si
        call ReverseEnemy
        push di
        call ReverseEnemy
ep_done:pop  di
        pop  si
        pop  ax
        pop  bp
        ret  4

; ReverseEnemy(ptr) : turn a walking Goomba / Koopa around
ReverseEnemy:
        push bp
        mov  bp,sp
        push ax
        push si
        mov  si,[bp+4]
        cmp  word [si],1
        je   re_do
        cmp  word [si],3
        jne  re_done
re_do:  mov  ax,[si+10]
        not  ax
        inc  ax
        mov  [si+10],ax
re_done:pop  si
        pop  ax
        pop  bp
        ret  2

; ResolveHeroEntities : step 5 - Mario against every active record
ResolveHeroEntities:
        push si
        mov  si,enemies
rhe_loop:
        cmp  word [si],0
        je   rhe_next
        cmp  word [si+2],0
        je   rhe_next
        push si
        call HeroVsEntity
rhe_next:
        add  si,16
        cmp  si,enemies_end
        jb   rhe_loop
        pop  si
        ret

; HeroVsEntity(ptr) : stomp, kick, hurt or collect
HeroVsEntity:
        push bp
        mov  bp,sp
        push ax
        push si
        mov  si,[bp+4]
        mov  ax,[si]
        cmp  ax,2
        je   hv_skip                    ; flat Goomba is harmless
        cmp  ax,4
        jb   hv_scan
        cmp  ax,5
        ja   hv_scan
        cmp  word [si+12],0
        jne  hv_skip                    ; shell ignores Mario during its grace time
        jmp  hv_scan
hv_skip:jmp  hv_done
hv_scan:mov  al,[si+5]
        mov  ah,[si+6]
        mov  [ent_x],ax
        mov  ax,[si+8]
        mov  [ent_y],ax
        call HeroBox
        mov  ax,[box_l]
        push ax                         ; x1
        mov  ax,[box_t]
        push ax                         ; y1
        mov  ax,12
        push ax                         ; w1
        call HeroHeight
        push ax                         ; h1
        mov  ax,[ent_x]
        push ax                         ; x2
        mov  ax,[ent_y]
        sub  ax,16
        push ax                         ; y2
        mov  ax,16
        push ax
        push ax                         ; w2, h2
        call RectOverlap
        cmp  ax,0
        jne  hv_react
        jmp  hv_done
hv_react:
        push si
        call EntityReact
hv_done:pop  si
        pop  ax
        pop  bp
        ret  2

; EntityReact(ptr) : Mario overlaps the record - mushroom, stomp, kick or hurt
EntityReact:
        push bp
        mov  bp,sp
        push ax
        push si
        mov  si,[bp+4]
        cmp  word [si],6
        je   er_mush
        cmp  word [hvy],0
        jle  er_side                    ; Mario is not moving down
        mov  ax,[si+8]
        sub  ax,8                       ; upper half of the enemy
        cmp  [h_prevfeet],ax
        jg   er_side                    ; feet were not above it last frame
        push si
        call StompEntity
        jmp  er_done
er_side:cmp  word [stomped],0
        jne  er_done                    ; just bounced: no damage from a second enemy
        cmp  word [si],4
        je   er_kick
        call Hurt
        jmp  er_done
er_kick:push si
        call KickShell
        jmp  er_done
er_mush:mov  word [si],0                ; mushroom collected
        mov  ax,1000
        push ax
        call AddScore
        mov  word [h_hp],2              ; Small -> Super (stays 2 if already Super)
er_done:pop  si
        pop  ax
        pop  bp
        ret  2

; StompEntity(ptr) : Mario lands on an enemy
StompEntity:
        push bp
        mov  bp,sp
        push ax
        push si
        mov  si,[bp+4]
        mov  word [stomped],1
        mov  ax,[si]
        cmp  ax,4
        je   se_kick
        cmp  ax,1
        je   se_goomba
        mov  word [si],4                ; Koopa or sliding shell -> still shell
        mov  word [si+10],0
        mov  word [si+12],8
        call ChainScore
        jmp  se_bounce
se_goomba:
        mov  word [si],2                ; flattened
        mov  word [si+10],0
        mov  word [si+12],30            ; about 1 second
        call ChainScore
        jmp  se_bounce
se_kick:push si
        call KickShell
se_bounce:
        mov  ax,[c_bounce]
        cmp  byte [keys+0x39],0
        je   se_set
        mov  ax,[c_bounce2]             ; Space held = higher bounce
se_set: mov  [hvy],ax
        mov  word [h_ground],0
        pop  si
        pop  ax
        pop  bp
        ret  2

; KickShell(ptr) : still shell slides away from Mario, +400
KickShell:
        push bp
        mov  bp,sp
        push ax
        push bx
        push si
        mov  si,[bp+4]
        call GetHeroX
        mov  bl,[si+5]
        mov  bh,[si+6]
        mov  word [si],5
        mov  word [si+12],8             ; kick grace
        cmp  ax,bx
        jl   ks_right
        mov  ax,[c_shell_n]
        jmp  ks_set
ks_right:
        mov  ax,[c_shell]
ks_set: mov  [si+10],ax
        mov  ax,400
        push ax
        call AddScore
        pop  si
        pop  bx
        pop  ax
        pop  bp
        ret  2
