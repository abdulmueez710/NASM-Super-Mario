
GetHeroX:
        mov  al,[hx_lo+1]
        mov  ah,[hx_hi]
        ret
GetHeroY:
        mov  al,[hy_lo+1]
        mov  ah,[hy_hi]
        ret

; HeroHeight : AX = 16 for Small Mario, 32 for Super Mario
HeroHeight:
        mov  ax,16
        cmp  word [h_hp],2
        jne  hh_done
        mov  ax,32
hh_done:ret

; AddFixed(ptr, vel) : 32-bit position at [ptr] += signed 8.8 speed (ADD + ADC)
AddFixed:
        push bp
        mov  bp,sp
        push ax
        push bx
        push dx
        mov  bx,[bp+6]
        mov  ax,[bp+4]
        xor  dx,dx
        test ax,0x8000
        jz   af_add
        mov  dx,0xFFFF                  ; sign extension
af_add: add  [bx],ax
        adc  [bx+2],dx
        pop  dx
        pop  bx
        pop  ax
        pop  bp
        ret  4

; SetFixed(ptr, pixels) : store a whole-pixel value with zero fraction
SetFixed:
        push bp
        mov  bp,sp
        push ax
        push bx
        push cx
        push dx
        mov  bx,[bp+6]
        mov  ax,[bp+4]
        mov  dx,ax
        mov  cl,8
        sar  dx,cl
        mov  [bx+2],dx                  ; high word = pixels >> 8
        shl  ax,cl
        mov  [bx],ax                    ; low word = pixels << 8
        pop  dx
        pop  cx
        pop  bx
        pop  ax
        pop  bp
        ret  4

SetHeroX:                               ; SetHeroX(pixels)
        push bp
        mov  bp,sp
        push ax
        mov  ax,hx_lo
        push ax
        push word [bp+4]
        call SetFixed
        pop  ax
        pop  bp
        ret  2
SetHeroY:                               ; SetHeroY(pixels)
        push bp
        mov  bp,sp
        push ax
        mov  ax,hy_lo
        push ax
        push word [bp+4]
        call SetFixed
        pop  ax
        pop  bp
        ret  2

; UpdateHero : step 3 of the frame - input, gravity, move x then y with collision
UpdateHero:
        push ax
        call GetHeroY
        mov  [h_prevfeet],ax            ; needed by the stomp test
        mov  word [stomped],0
        call HeroInputX
        call HeroJumpGravity
        call HeroMoveX
        call HeroMoveY
        call HeroGroundCheck
        pop  ax
        ret

; HeroInputX : acceleration, braking, friction, speed limits
HeroInputX:
        push ax
        mov  ax,[c_walk]
        mov  [lim_p],ax
        mov  ax,[c_walk_n]
        mov  [lim_n],ax
        cmp  byte [keys+0x2A],0         ; Left Shift = run
        je   hix_dir
        mov  ax,[c_run]
        mov  [lim_p],ax
        mov  ax,[c_run_n]
        mov  [lim_n],ax
hix_dir:mov  al,[keys+0x4D]             ; Right arrow
        mov  ah,[keys+0x4B]             ; Left arrow
        cmp  al,ah
        jne  hix_move
        jmp  hix_fric                   ; none or both held: friction
hix_move:
        cmp  al,0
        je   hix_left
        mov  word [h_face],0
        mov  ax,[hvx]
        cmp  ax,0
        jge  hix_racc
        add  ax,[c_brake]               ; moving left: brake faster
        jmp  hix_rlim
hix_racc:
        add  ax,[c_accel]
hix_rlim:
        cmp  ax,[lim_p]
        jle  hix_rst
        mov  ax,[lim_p]
hix_rst:mov  [hvx],ax
        jmp  hix_done
hix_left:
        mov  word [h_face],1
        mov  ax,[hvx]
        cmp  ax,0
        jle  hix_lacc
        sub  ax,[c_brake]
        jmp  hix_llim
hix_lacc:
        sub  ax,[c_accel]
hix_llim:
        cmp  ax,[lim_n]
        jge  hix_lst
        mov  ax,[lim_n]
hix_lst:mov  [hvx],ax
        jmp  hix_done
hix_fric:
        mov  ax,[hvx]
        cmp  ax,0
        jg   hix_fpos
        jl   hix_fneg
        jmp  hix_done
hix_fpos:
        sub  ax,[c_fric]
        jge  hix_fst
        xor  ax,ax
        jmp  hix_fst
hix_fneg:
        add  ax,[c_fric]
        jle  hix_fst
        xor  ax,ax
hix_fst:mov  [hvx],ax
hix_done:
        pop  ax
        ret

; HeroJumpGravity : jump (ground only), variable jump height, gravity
HeroJumpGravity:
        push ax
        mov  ax,0x39                    ; Space
        push ax
        call TestHit                    ; newly pressed?
        cmp  ax,0
        je   hjg_cut
        cmp  word [h_ground],0
        je   hjg_cut                    ; no double jump
        mov  ax,[c_jump]
        mov  [hvy],ax
        mov  word [h_ground],0
hjg_cut:cmp  byte [keys+0x39],0
        jne  hjg_grav                   ; Space still held
        mov  ax,[hvy]
        cmp  ax,0
        jge  hjg_grav                   ; not rising
        cmp  ax,[c_cut]
        jge  hjg_grav                   ; already slower than cut-off
        mov  ax,[c_cut]
        mov  [hvy],ax
hjg_grav:
        mov  ax,[hvy]
        add  ax,[c_grav]
        cmp  ax,[c_fall]
        jle  hjg_st
        mov  ax,[c_fall]
hjg_st: mov  [hvy],ax
        pop  ax
        ret

; HeroMoveX : move horizontally, stop at level end and at solid walls
HeroMoveX:
        push ax
        push cx
        mov  ax,hx_lo
        push ax
        push word [hvx]
        call AddFixed
        call GetHeroX
        cmp  ax,944                     ; right end of the level
        jle  hmx_chk
        mov  ax,944
        push ax
        call SetHeroX
        mov  word [hvx],0
hmx_chk:call HeroBox
        call BoxHitsSolid
        cmp  ax,0
        je   hmx_done
        cmp  word [hvx],0
        jl   hmx_left
        call GetHeroX                   ; moving right: right edge against the wall
        add  ax,13
        mov  cl,4
        shr  ax,cl
        shl  ax,cl
        sub  ax,14
        jmp  hmx_set
hmx_left:
        call GetHeroX                   ; moving left: left edge against the wall
        add  ax,2
        mov  cl,4
        shr  ax,cl
        inc  ax
        shl  ax,cl
        sub  ax,2
hmx_set:push ax
        call SetHeroX
        mov  word [hvx],0
hmx_done:
        pop  cx
        pop  ax
        ret

; HeroMoveY : move vertically; land on floors, bump heads (triggers blocks)
HeroMoveY:
        push ax
        push bx
        push cx
        mov  ax,hy_lo
        push ax
        push word [hvy]
        call AddFixed
        call HeroBox
        call BoxHitsSolid
        cmp  ax,0
        je   hmy_done
        cmp  word [hvy],0
        jl   hmy_head
        call GetHeroY                   ; landing: feet on top of the tile row
        dec  ax
        mov  cl,4
        shr  ax,cl
        shl  ax,cl
        push ax
        call SetHeroY
        mov  word [hvy],0
        jmp  hmy_done
hmy_head:
        mov  ax,[box_t]                 ; row of the tile above the head
        mov  cl,4
        shr  ax,cl
        mov  bx,ax
        call GetHeroX
        add  ax,8                       ; centre of the head
        shr  ax,cl
        push ax                         ; column
        push bx                         ; row
        call HitBlock
        inc  bx
        mov  ax,bx
        shl  ax,cl                      ; bottom edge of that tile row
        mov  bx,ax
        call HeroHeight
        add  ax,bx                      ; new feet = new top + height
        push ax
        call SetHeroY
        mov  word [hvy],0
hmy_done:
        pop  cx
        pop  bx
        pop  ax
        ret

; HeroGroundCheck : on_ground = solid tile directly below the feet
HeroGroundCheck:
        push ax
        call HeroBox
        inc  word [box_t]
        inc  word [box_b]
        call BoxHitsSolid
        mov  [h_ground],ax
        cmp  ax,0
        je   hgc_done
        mov  word [h_chain],0           ; landing resets the stomp chain
hgc_done:
        pop  ax
        ret
