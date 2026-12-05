c_accel:    dw 0x0020          ; walk acceleration  0.125
c_brake:    dw 0x0040          ; braking (opposite key) 0.25
c_fric:     dw 0x0010          ; friction 0.0625
c_walk:     dw 0x0180          ; max walk speed  1.5
c_walk_n:   dw 0xFE80          ; -1.5
c_run:      dw 0x0280          ; max run speed   2.5
c_run_n:    dw 0xFD80          ; -2.5
c_grav:     dw 0x0040          ; gravity 0.25
c_jump:     dw 0xFA00          ; jump start speed -6.0 (about 4.3 tiles, can stand on blocks)
c_cut:      dw 0xFE00          ; jump cut-off speed -2.0
c_fall:     dw 0x0400          ; maximum fall speed 4.0
c_bounce:   dw 0xFD00          ; stomp bounce -3.0
c_bounce2:  dw 0xFB00          ; stomp bounce with Space held -5.0
c_dhop:     dw 0xF900          ; death hop -7.0
c_shell:    dw 0x0300          ; sliding shell speed 3.0
c_shell_n:  dw 0xFD00          ; -3.0
c_mush:     dw 0x0100          ; mushroom speed 1.0
