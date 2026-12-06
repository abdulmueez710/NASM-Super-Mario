; =====================================================================
; src/score.asm
; Owner : Member 1 (Ibtasam)
; Part  : Module 13 (logic) - score
; (included by mario.asm; the order of the %include lines must not change)
; =====================================================================
; =====================================================================
; MODULE 13 (logic) : SCORE
; =====================================================================
; AddScore(points) : 32-bit score with ADD/ADC, clamped to 999999 (000F423Fh)
AddScore:
        push bp
        mov  bp,sp
        push ax
        mov  ax,[bp+4]
        add  [score_lo],ax
        adc  word [score_hi],0
        cmp  word [score_hi],0x0F
        ja   as_clamp
        jb   as_done
        cmp  word [score_lo],0x423F
        jbe  as_done
as_clamp:
        mov  word [score_hi],0x0F
        mov  word [score_lo],0x423F
as_done:pop  ax
        pop  bp
        ret  2

; ChainScore : points of the stomp chain table, then chain counter + 1 (11th stomp = 1-UP)
ChainScore:
        push ax
        push bx
        mov  bx,[h_chain]
        cmp  bx,10
        jae  cs_life
        shl  bx,1
        mov  ax,[chain_pts+bx]
        push ax
        call AddScore
        jmp  cs_inc
cs_life:cmp  word [lives],99
        jae  cs_inc
        inc  word [lives]
cs_inc: inc  word [h_chain]
        pop  bx
        pop  ax
        ret
