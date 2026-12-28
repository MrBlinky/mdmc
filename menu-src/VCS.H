; Atari VCS 2600 Equates

;Updated by Edwin Blink so it can be used for quick reference.

; Added symbols are marked with ';*'

;------------------------------------
; TIA (Television Interface Adapter)
;------------------------------------

;The TIA is addressed whenever address bit A12 and A7 are both zero.
;Tia registers are adressed only using address bits A5-A0.
;Any address range ANDed with $EF40 adresses the TIA.

;$0000-$003F The standard way of addressing the TIA. 
;$0040-$007F used by Tigervision or '3F bankswitching' carts.
;$0100-$017F overlaps CPU stack.

; Write registers

VSYNC   equ     $00             ;   0000 00x0       Vertical Sync Set-Clear
VBLANK  equ     $01             ;   xx00 00x0       Vertical Blank Set-Clear
WSYNC   equ     $02             ;   ---- ----       Wait for Horizontal Blank
RSYNC   equ     $03             ;   ---- ----       Reset Horizontal Sync Counter
NUSIZ0  equ     $04             ;   00xx 0xxx       Number-Size player/missle 0
NUSIZ1  equ     $05             ;   00xx 0xxx       Number-Size player/missle 1
COLUP0  equ     $06             ;   xxxx xxx0       Color-Luminance Player 0
COLUP1  equ     $07             ;   xxxx xxx0       Color-Luminance Player 1
COLUPF  equ     $08             ;   xxxx xxx0       Color-Luminance Playfield
COLUBK  equ     $09             ;   xxxx xxx0       Color-Luminance Background
CTRLPF  equ     $0A             ;   00xx 0xxx       Control Playfield, Ball, Collisions
REFP0   equ     $0B             ;   0000 x000       Reflection Player 0
REFP1   equ     $0C             ;   0000 x000       Reflection Player 1
PF0     equ     $0D             ;   xxxx 0000       Playfield Register Byte 0
PF1     equ     $0E             ;   xxxx xxxx       Playfield Register Byte 1
PF2     equ     $0F             ;   xxxx xxxx       Playfield Register Byte 2
RESP0   equ     $10             ;   ---- ----       Reset Player 0
RESP1   equ     $11             ;   ---- ----       Reset Player 1
RESM0   equ     $12             ;   ---- ----       Reset Missle 0
RESM1   equ     $13             ;   ---- ----       Reset Missle 1
RESBL   equ     $14             ;   ---- ----       Reset Ball
AUDC0   equ     $15             ;   0000 xxxx       Audio Control 0
AUDC1   equ     $16             ;   0000 xxxx       Audio Control 1
AUDF0   equ     $17             ;   000x xxxx       Audio Frequency 0
AUDF1   equ     $18             ;   000x xxxx       Audio Frequency 1
AUDV0   equ     $19             ;   0000 xxxx       Audio Volume 0
AUDV1   equ     $1A             ;   0000 xxxx       Audio Volume 1
GRP0    equ     $1B             ;   xxxx xxxx       Graphics Register Player 0
GRP1    equ     $1C             ;   xxxx xxxx       Graphics Register Player 1
ENAM0   equ     $1D             ;   0000 00x0       Graphics Enable Missle 0
ENAM1   equ     $1E             ;   0000 00x0       Graphics Enable Missle 1
ENABL   equ     $1F             ;   0000 00x0       Graphics Enable Ball
HMP0    equ     $20             ;   xxxx 0000       Horizontal Motion Player 0
HMP1    equ     $21             ;   xxxx 0000       Horizontal Motion Player 1
HMM0    equ     $22             ;   xxxx 0000       Horizontal Motion Missle 0
HMM1    equ     $23             ;   xxxx 0000       Horizontal Motion Missle 1
HMBL    equ     $24             ;   xxxx 0000       Horizontal Motion Ball
VDELP0  equ     $25             ;   0000 000x       Vertical Delay Player 0
VDELP1  equ     $26             ;   0000 000x       Vertical Delay Player 1
VDELBL  equ     $27             ;   0000 000x       Vertical Delay Ball
RESMP0  equ     $28             ;   0000 00x0       Reset Missle 0 to Player 0
RESMP1  equ     $29             ;   0000 00x0       Reset Missle 1 to Player 1
HMOVE   equ     $2A             ;   ---- ----       Apply Horizontal Motion
HMCLR   equ     $2B             ;   ---- ----       Clear Horizontal Move Registers
CXCLR   equ     $2C             ;   ---- ----       Clear Collision Latches
 
; Read Registers
                                ;                                   bit 7   bit 6
CXM0P   equ     $0              ;   xx00 0000       Read Collision  M0-P1   M0-P0 '0' no collision
CXM1P   equ     $1              ;   xx00 0000                       M1-P0   M1-P1 '1' collision
CXP0FB  equ     $2              ;   xx00 0000                       P0-PF   P0-BL
CXP1FB  equ     $3              ;   xx00 0000                       P1-PF   P1-BL
CXM0FB  equ     $4              ;   xx00 0000                       M0-PF   M0-BL
CXM1FB  equ     $5              ;   xx00 0000                       M1-PF   M1-BL
CXBLPF  equ     $6              ;   x000 0000                       BL-PF   -----
CXPPMM  equ     $7              ;   xx00 0000                       P0-P1   M0-M1
INPT0   equ     $8              ;   x000 0000       Read Pot Port 0
INPT1   equ     $9              ;   x000 0000       Read Pot Port 1
INPT2   equ     $A              ;   x000 0000       Read Pot Port 2
INPT3   equ     $B              ;   x000 0000       Read Pot Port 3
INPT4   equ     $C              ;   x000 0000       Read Input (Trigger) P0 '0' (de)pressed
INPT5   equ     $D              ;   x000 0000       Read Input (Trigger) P1 '1' not pressed 

;----------------------------------------------
; RIOT adressing (6532 Ram,Input/Output,Timer)
;----------------------------------------------

;The RIOT has 128 bytes of RAM and 2 I/O registers and a timer.
;RAM is addressed whenever  A12,A9=0 and A7=1. (addr /\ $ED80 \/ $0080)
;I/O is addressed whenever  A12=0 and A9,A7=1. (addr /\ $EF80 \/ $0280)

;$0080-$00FF Normal RAM access
;$0180-$01FF CPU stack access
;$0280-$029F Normal I/O access

;NOTES

;the RIOT enable/disable interrupt features relate to the hardware interrupt output
;which is not used (not supported by 6507 CPU too) so all enable/disable interrupt output 
;control by registers is irrelevant.

;Timer is set to countdown on 1/8/64/1024 cycle intervals and the timer will read
;0 during the last interval. The timer however still has to count interval-1 cycles
;to really ;timeout.
;When the timer timesout the timer will decrease its value every cycle to a maximum
;of -255 (or 1). so timer must be set to n+1 intervals. Also must the timer be read
;before [n x interval cycles] - [test code cycles] have passed or else a infinite loop
;may happen.
;The other (unknown?) method is to Read the interrupt flag INIRQ (added symbol) instead.
;example:

;WAIT BIT INIRQ	;bit 7 to sign flag
;     BPL WAIT	;branch back untill timer ready

;All switch-,joystick-,button-inputs are active low.

SWCHA   equ     $280            ;R/W Port A joysticks (7-0) P0 P0 P0 P0 P1 P1 P1 P1
SWACNT  equ     $281            ;R/W Port A data direction register. Bit=0 Input, Bit=1 Output
SWCHB   equ     $282            ;R/W Port B data: console switches 
SWBCNT  equ     $283            ;R/W Port B data direction register

;PL1UP  equ     %11110000       ;Player 1 up '0' Joystick moving up
;PL1DN  equ     %11110000       ;
;PL1LT  equ     %11110000       ;
;PL1RT  equ     %11110000       ;

;SWST   equ     %00000001       ;START (or RESET) switch '0'=ON
;SWSL   equ     %00000010       ;SELECT switch '0'=depressed
;               %00000100       ;Not used should be '1'
;SWBW   equ     %00001000       ;BLACK/WHITE Switch '0'= ON
;               %00010000       ;Not used should be '1'
;               %00100000       ;Not used should be '1'
;SWLD   equ     %01000000       ;Left difficulty switch 1= 'A' (difficult) position
;SWRD   equ     %10000000       ;Right difficulty switch 1= 'A' (difficult) position

INTIM   equ     $284            ;Read timer,(and Disable Interrupt)
INIRQ   equ	$285 ;*		;Read interrupt flag,(and Disable Interrupt) BIT 7 '1'=timer ready
;		$286 		;shadow of INTIM
;		$287 		;shadow of INTIRQ

;		$288 		;shadow of SWCHA
;		$289 		;shadow of SWACNT
;		$28A 		;shadow of SWCHB
;		$28B 		;shadow of SWBCNT

;INTIMI  equ    $28C ;*         ;Read timer and enble Interrupt
;INIRQI  equ    $28D ;*		;Read interrupt flag and enable Interrupt
;		$28E 		;shadow of INTIMI
;		$28F 		;shadow of INTIRQI

;		$290 		;shadow of SWCHA
;		$291 		;shadow of SWACNT
;		$292 		;shadow of SWCHB
;		$293 		;shadow of SWBCNT

TIM1T   equ     $294            ;set timer 1 clock interval(and Disable Interrupt)
TIM8T   equ     $295            ;set timer 8 clock interval(and Disable Interrupt)
TIM64T  equ     $296            ;set timer64 clock interval(and Disable Interrupt)
T1024T  equ     $297            ;set timer1024 clock interval(and Disable Interrupt)

;		$298 		;shadow of SWCHA
;		$299 		;shadow of SWACNT
;		$29A 		;shadow of SWCHB
;		$29B 		;shadow of SWBCNT

;TIM1TI  equ    $29C ;*         ;set timer 1 clock interval and enable Interrupt
;TIM8TI  equ    $29D ;*         ;set timer 8 clock interval and enable Interrupt
;TIM64TI equ    $29E ;*         ;set timer64 clock interval and enable Interrupt
;T1024TI equ    $29F ;*         ;set timer1024 clock interval and enable Interrupt


;Note Interrupts are not used by CPU

