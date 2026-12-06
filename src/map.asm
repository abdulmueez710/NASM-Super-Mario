
GetTile:
        push bp
        mov  bp,sp
        push bx
        push cx
        push dx
        mov  ax,[bp+6]                  ; px
        mov  bx,[bp+4]                  ; py
        cmp  ax,0
        jl   gt_solid
        cmp  ax,960
        jge  gt_solid
        cmp  bx,0
        jl   gt_solid
        cmp  bx,192
        jge  gt_sky
        mov  cl,4
        shr  ax,cl                      ; column
        shr  bx,cl                      ; row
        mov  cx,ax                      ; cx = column
        mov  ax,60
        mul  bx                         ; ax = row * 60
        add  ax,cx
        mov  bx,ax
        mov  al,[map_work+bx]
        xor  ah,ah
        jmp  gt_done
gt_solid:
        mov  ax,13
        jmp  gt_done
gt_sky: xor  ax,ax
gt_done:pop  dx
        pop  cx
        pop  bx
        pop  bp
        ret  4

; SolidAt(px, py) : AX = 1 if the tile at that pixel is solid
SolidAt:
        push bp
        mov  bp,sp
        push bx
        push word [bp+6]
        push word [bp+4]
        call GetTile
        mov  bx,ax
        mov  al,[tile_solid+bx]
        xor  ah,ah
        pop  bx
        pop  bp
        ret  4

; DrawTile(x, y, addr) : opaque 16x16 tile; fast row copy when fully on screen
DrawTile:
        push bp
        mov  bp,sp
        push ax
        push bx
        push cx
        push dx
        push si
        push di
        push es
        mov  ax,[bp+8]                  ; x
        cmp  ax,0
        jl   dt_slow
        cmp  ax,304
        jg   dt_slow
        mov  es,[bufseg]
        mov  di,[bp+6]
        mov  cl,8
        shl  di,cl
        mov  bx,[bp+6]
        mov  cl,6
        shl  bx,cl
        add  di,bx
        add  di,ax                      ; di = y*320 + x
        mov  si,[bp+4]
        mov  dx,16
        cld
dt_row: mov  cx,16
        rep  movsb                      ; one tile row
        add  di,304
        dec  dx
        jnz  dt_row
        jmp  dt_done
dt_slow:push ax                         ; partly off screen: clipped sprite routine
        push word [bp+6]
        push word [bp+4]
        xor  ax,ax
        push ax
        mov  ax,16
        push ax
        call DrawSprite
dt_done:pop  es
        pop  di
        pop  si
        pop  dx
        pop  cx
        pop  bx
        pop  ax
        pop  bp
        ret  6

; DrawMapTile : draw tile (t_col, t_row) at screen x = t_x   (uses the t_ variables)
DrawMapTile:
        push ax
        push bx
        push cx
        push dx
        push si
        mov  al,[t_row]
        mov  dl,60
        mul  dl                         ; ax = row * 60
        add  ax,[t_col]
        mov  bx,ax
        mov  al,[map_work+bx]           ; al = tile code
        cmp  al,0
        je   dmt_done
        cmp  al,13
        je   dmt_done
        cmp  al,11
        je   dmt_coin
        xor  ah,ah
        mov  bx,ax
        shl  bx,1
        mov  si,[tile_art+bx]
        cmp  si,0
        je   dmt_done
        push word [t_x]
        mov  ax,[t_row]
        mov  cl,4
        shl  ax,cl
        push ax
        push si
        call DrawTile
        jmp  dmt_done
dmt_coin:
        push word [t_x]
        mov  ax,[t_row]
        mov  cl,4
        shl  ax,cl
        push ax
        mov  ax,spr_coin
        push ax
        xor  ax,ax
        push ax
        mov  ax,16
        push ax
        call DrawSprite
dmt_done:
        pop  si
        pop  dx
        pop  cx
        pop  bx
        pop  ax
        ret

; DrawMap : draw the visible tile columns (21 columns, pixel scrolling)
DrawMap:
        push ax
        push bx
        push cx
        mov  ax,[cam]
        mov  cl,4
        shr  ax,cl
        mov  [t_col],ax                 ; first visible column = camera / 16
        mov  ax,[cam]
        and  ax,15
        xor  bx,bx
        sub  bx,ax
        mov  [t_x],bx                   ; screen x of first column = -(camera mod 16)
        mov  bx,21                      ; columns to draw
dm_col: cmp  word [t_col],60
        jae  dm_next
        mov  word [t_row],1             ; row 0 is the HUD
dm_row: call DrawMapTile
        inc  word [t_row]
        cmp  word [t_row],12
        jae  dm_next
        jmp  dm_row
dm_next:inc  word [t_col]
        add  word [t_x],16
        dec  bx
        jnz  dm_col
        pop  cx
        pop  bx
        pop  ax
        ret

; ResetMap : copy the original map over the working map with one block move
ResetMap:
        push cx
        push si
        push di
        push es
        push ds
        pop  es
        cld
        mov  si,map_orig
        mov  di,map_work
        mov  cx,720
        rep  movsb
        pop  es
        pop  di
        pop  si
        pop  cx
        ret
