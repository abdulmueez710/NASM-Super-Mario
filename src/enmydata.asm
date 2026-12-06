
enemy_init:
        dw 1,0,0xE000,0,160,0xFF80,0,0   ; Goomba 1
        dw 3,0,0x9000,1,160,0xFF40,0,0   ; Koopa 1
        dw 1,0,0xB000,1,160,0xFF80,0,0   ; Goomba 2
        dw 1,0,0x9000,2,160,0xFF80,0,0   ; Goomba 3
        dw 1,0,0xA000,2,160,0xFF80,0,0   ; Goomba 4
        dw 3,0,0xF000,2,160,0xFF40,0,0   ; Koopa 2
        dw 0,0,0,0,0,0,0,0                 ; free slot (mushrooms)
        dw 0,0,0,0,0,0,0,0                 ; free slot (mushrooms)
        dw 0,0,0,0,0,0,0,0                 ; free slot (mushrooms)
        dw 0,0,0,0,0,0,0,0                 ; free slot (mushrooms)
enemies:
        dw 0,0,0,0,0,0,0,0
        dw 0,0,0,0,0,0,0,0
        dw 0,0,0,0,0,0,0,0
        dw 0,0,0,0,0,0,0,0
        dw 0,0,0,0,0,0,0,0
        dw 0,0,0,0,0,0,0,0
        dw 0,0,0,0,0,0,0,0
        dw 0,0,0,0,0,0,0,0
        dw 0,0,0,0,0,0,0,0
        dw 0,0,0,0,0,0,0,0
enemies_end:
