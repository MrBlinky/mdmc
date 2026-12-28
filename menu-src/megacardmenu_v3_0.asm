; ------------------------------------------------------------------------------
; ---                  Menu Driven Mega Cart Menu (v3.0)                     ---
; ------------------------------------------------------------------------------
; ---                                                                        ---
; ---  This is an attempt to make a 4k ROM that can be used as menu for      ---
; ---  the 'Menu Driven Mega Cart' designed by: Edwin Blink                  ---
; ---                                                                        ---
; ---  The aim was not only to create a menu that can fit in a 4k bank,      ---
; ---  but also allow the selection of as many titles as possible.           ---
; ---  This version has the possibility to select up to 208 titles of up     ---
; ---  to 13 characters. The Titles are stored as byte arrays inside         ---
; ---  the ROM, Making the menu easily adaptable.                            ---
; ---                                                                        ---
; ---  For testing purposes you can run it on 'Stella 4.1' and up.           ---
; ---                                                                        ---
; ---  Sadly, the menu is not pretty nor perfect... if you swap pages to     ---
; ---  the beginning or the end then it will just select the first or        ---
; ---  last title. This is not a terrible error but it is not a perfect      ---
; ---  user interface. At this point I'm too lazy to fix this, but there     ---
; ---  is nothing that keeps someone else from fixing it!                    ---
; ---                                                                        ---
; ------------------------------------------------------------------------------
; ------------------------------------------------------------------------------
;
;      Disclaimer:
;    ---------------
;      Use and adapt at will, but if used and released as sourcecode then
;      please give credit somewhere inside the code.
;
;      I can not guarantee that this code will not damage your PC, Atari,
;      brain or anything else that it comes in contact with. But it's
;      very unlikely that this will happen.
;
; build using the following command:                                         
; DASM megacardmenu_v3_0.asm -f3 -smegacardmenu_v3_0.sym -omegacardmenu_v3_0.bin
;
; ------------------------------------------------------------------------------
; ------------------------------------------------------------------------------
;
;      Very short summery of what happens:
;    ---------------------------------------
;    +--------------------------------------------------------------------+
;    | Each character consists of 4 pixels (3 pixels + 1 pixel of space). |
;    | So 1 sprite(1 byte) can contain 2 characters.                      |
;    +--------------------------------------------------------------------+
;
;      - Check controls and change some bytes that control the menu titles
;        according the user input
;
;      - Build sprite data;
;        - Left and right character are being read from the string
;        - Left and right graphics are being looked up for the characters
;          from 2 different tables(for speed)
;        - Lower and higher 4 bits are being combined with a simple 'OR'
;        - Sprite data is being stored in memory
;        - Repeat this for 6 sprites and 5 lines
;
;      - Draw 5 lines of 6 sprites using the data from memory
;
;      - Repeat the previous 2 steps for a total of 8 titles
;
; ------------------------------------------------------------------------------
; ------------------------------------------------------------------------------
;
;      Thanks:
;    -----------
;      - Stephen Anthony of Stella, he was so kind to offer implementing
;        the MDMC bank-switching so testing with Stella could be done.
;
;      - Edwin Blink for his work on the 'Menu Driven Mega Cart'.
;
;      - Alex_79 for helping to imprve the code.
;
;      - Not to go the mellow way or anything, but thank you scene. I'm
;        one of those silent users who hardly ever posts. But I assure
;        you, we do read and appreciate the things other people post.
;
; ------------------------------------------------------------------------------
; ------------------------------------------------------------------------------
;
;      Change log:
;     -------------
;
;     V3.0 ) by Blinky:
;
;     -  optimized and rewrote most of the code to allow space for 211 titles.
;        -The Menu title has been removed
;        -character font optimized to take less space, added double dot character
;        -Text height doubled
;        -bank table replaced by compressed rom size table supporting 4K to 64K game rom
;        -new input control supporting wrapping to first and last menu pages
;        -SELECT, RESET and B/W switches can also be used to select a title
;        -MDM rom and rewritable flash carts are supported
;        -TIA register cleared before bank switch for some games like Yars Revenge
;
;     V2.3 ) by Alex_79:
;
;      - Minor changes in VSYNC / VBLANK timing to fix sync problems on
;        some TV sets.
;
;     V2.2 ) by DrWho198
;
;      - Some games crashed because the registers were no reset, now the
;        registers are reset after a bankswitch.
;
;     V2.1 ) by Alex_79:
;
;      - Slighty changed input detection so that GameSelect routine is
;        called only when the firebutton is released.
;
;      - Added PAL option in settings.
;
;      - Number of menu lines is automatically set depending on number
;        of titles and TV format.
;
;     V2.0 ) by DrWho198
;
;      - Started again from scratch, this menu has not much in common with
;        previous versions. Please read the details in the source.
; ------------------------------------------------------------------------------
;   These configuration settings control the behaviour of the menu (Change This)
; ------------------------------------------------------------------------------

PAL             = 0                 ; 0 = NTSC, 1 = PAL, 2 = PAL60

FirstTitleBank  = 1                 ; Indicates the real BankNr of the first title in the menu.
                                    ; When setting this to 2, the menu will load the 3rd bank
                                    ; when selecting the first title.
                                    ; By default this would be 1 when bank 0 contains this menu,
                                    ; and 2 if bank 0 contains a safety net and bank 1 the menu.

NrTitles        = 211               ; The actual number of menu items, currently a range of 1 to 211

NrTitlesPerPage = 8                 ; the number of titles per menu page.
                                    ; For NTSC use range 4..10 (max 9 is recommended)
                                    ; For PAL  use range 4..12 (max 11 is recommended)

;CART_LOCK       = $00               ; use this if cartridge does not support bankswitch locking
CART_LOCK       = $80               ; cartridge supports bankswitch locking

;CART_FLASH      = $40               ; use this if cartridge is a flash cartridge that can be reprogrammed
CART_FLASH      = $00               ; cartridge is a rom cartridge and not a (rewritable) flash cartridge

; ------------------------------------------------------------------------------
;    These settings control the looks(colors) of the menu    (Change This)
; ------------------------------------------------------------------------------

;A great color and conversion chart by Random Terrain can be found at:
;https://www.randomterrain.com/atari-2600-memories-tia-color-charts.html

    IF PAL
ColorTitle      = $96   ;color for menu text
    ELSE
ColorTitle      = $A4
    ENDIF

;menu text lumminance shading effect:

TFX0            = 8
TFX1            = 6
TFX2            = 4
TFX3            = 2
TFX4            = 0
; Another example
;TFX0            = 0
;TFX1            = 2
;TFX2            = 4
;TFX3            = 6
;TFX4            = 8

    IF PAL
ColorHighlight  = $66   ;color for selected item
    ELSE
ColorHighlight  = $46
    ENDIF

;Selected menu text lumminance shading effect:
    
HFX0            = 4
HFX1            = 8
HFX2            = 6
HFX3            = 2
HFX4            = 0
; Another example
;HFX0            = 0
;HFX1            = 2
;HFX2            = 4
;HFX3            = 6
;HFX4            = 8

ColorBG         = $00   ; using black menu background so we don't need to use 
                        ; VBLANK. Using non black color will increase code size

;MenuBarGfx      = %11111111 ;normal
MenuBarGfx      = %00111110 ;minimal (ball and missle copies will show if less)

; ------------------------------------------------------------------------------

        processor 6502
        include "vcs.h"
        include "macro.h"

        SEG.U vars
        ORG $80

; title graphics buffer

chara           ds  5   ; 5 bytes per character pair
charb           ds  5
charc           ds  5
chard           ds  5
chare           ds  5
charf           ds  5
charg           ds  5
chars           = .-1   ; character stack pointer. Stack is used to fill the above buffer

;zero initialized variables

textPtr         ds  1   ; This is a pointer that points to the location of the next text that needs to be drawn
LineCounter     ds  1   ; Variable to be used in a loop while drawing titles
SelectedTitle   ds  1   ; Actual title that is selected           (if you see title 10 to 17 and Title 13 is selected then this is 13)
SelectedLine    ds  1   ; Nr of the line selected on screen       (if you see title 10 to 17 and Title 13 is selected then this is 3)
JoyDelay        ds  1   ; This var is used to eliminate double presses when holding a direction for too long

; ------------------------------------------------------------------------------

    IF NrTitles > NrTitlesPerPage

NrLines         = NrTitlesPerPage

    ELSE

NrLines         = NrTitles

    ENDIF

    IF PAL = 1

RepeatDelay     = 6

      IF NrLines > 12   ;too much for PAL

NrLines = 12 ;max supported titles per page

      ENDIF
      IF NrLines = 4

VBLANK_TMR  = 144   ;for 121.3 scanlines
OVSCAN_TMR  = 118   ;for 99.4 scanlines

      ENDIF
      IF NrLines = 5

VBLANK_TMR  = 131   ;for 110.3 scanlines
OVSCAN_TMR  = 105   ;for 88.4 scanlines

      ENDIF
      IF NrLines = 6

VBLANK_TMR  = 111   ;for 93.5 scanlines
OVSCAN_TMR  = 100   ;for 84.2 scanlines

      ENDIF
      IF NrLines = 7

VBLANK_TMR  = 95    ;for 80   scanlines
OVSCAN_TMR  = 89    ;for 74.9 scanlines

      ENDIF
      IF NrLines = 8

VBLANK_TMR  = 89    ;for 74.9 scanlines
OVSCAN_TMR  = 69    ;for 58.1 scanlines

      ENDIF
      IF NrLines = 9

VBLANK_TMR  = 76    ;for 64   scanlines
OVSCAN_TMR  = 56    ;for 47.2 scanlines

      ENDIF
      IF NrLines = 10

VBLANK_TMR  = 62    ;for 52.2 scanlines
OVSCAN_TMR  = 44    ;for 37   scanlines

      ENDIF
      IF NrLines = 11

VBLANK_TMR  = 52    ;for 43.8 scanlines
OVSCAN_TMR  = 28    ;for 23.6 scanlines

      ENDIF
      IF NrLines = 12

VBLANK_TMR  = 29    ;for 24.4 scanlines
OVSCAN_TMR  = 25    ;for 21.1 scanlines

      ENDIF
    ELSE

RepeatDelay     = 8

      IF NrLines > 10   ;too much for NTSC / PAL60

NrLines = 9 ;use save number of titles per page

      ENDIF
      IF NrLines = 4

VBLANK_TMR  = 104   ;for 87.6 scanlines
OVSCAN_TMR  = 100   ;for 84.2 scanlines

      ENDIF
      IF NrLines = 5

VBLANK_TMR  = 92    ;for 77.4 scanlines
OVSCAN_TMR  = 85    ;for 71.6 scanlines

      ENDIF
      IF NrLines = 6

VBLANK_TMR  = 79    ;for 66.5 scanlines
OVSCAN_TMR  = 72    ;for 60.6 scanlines

      ENDIF
      IF NrLines = 7

VBLANK_TMR  = 66    ;for 55.6 scanlines
OVSCAN_TMR  = 59    ;for 49.7 scanlines

      ENDIF
      IF NrLines = 8

VBLANK_TMR  = 53    ;for 44.6 scanlines
OVSCAN_TMR  = 46    ;for 38.7 scanlines

      ENDIF
      IF NrLines = 9

VBLANK_TMR  = 42    ;for 35.3 scanlines
OVSCAN_TMR  = 31    ;for 26.1 scanlines

      ENDIF
      IF NrLines = 10

VBLANK_TMR  = 23    ;for 19.3 scanlines
OVSCAN_TMR  = 24    ;for 20.2 scanlines

      ENDIF
    ENDIF

; ------------------------------------------------------------------------------
; ---              Some Macro's that are used in the code                    ---
; ------------------------------------------------------------------------------

;  Code that plots out 1 scanline of text
; ------------------------------------------------------------------------------
  MAC TEXTDISP
    lda charg+{1}   ;3   (g) char 1
    sta ENAM0       ;3
    lsr             ;2
    sta ENAM1       ;3
    lsr             ;2
    sta ENABL       ;3
    sec             ;2
.rep{1}
    lda charf+{1}   ;3
    sta GRP0        ;3  (f) chars 2/3
    lda chare+{1}   ;3
    sta GRP1        ;3  (e) chars 4/5
    ldx #ColorTitle+{2} ;2
    stx COLUP0      ;3
    stx COLUP1      ;3
    lda chard+{1}   ;3
    sta GRP0        ;3  (d) chars 6/7
    lda charc+{1}   ;3
    ldy charb+{1}   ;3
    stx COLUPF      ;3 set PF color here for ball pixel
    ldx chara+{1}   ;3
    sta GRP1        ;3  (c) chars 8/9
    sty GRP0        ;3  (b) chars 10/11
    stx GRP1        ;3  (a) chars 12/13
    sta GRP0        ;3      dummy
    ldx #ColorBG    ;2  set PF color to hide menu select bar
    stx COLUPF      ;3
    bcc .next{1}    ;2/3
    jsr burn16      ;16
    bcc .rep{1}     ;3
.next{1}
  ENDM

;  similar to TEXTDISP but for a seleected line
; ------------------------------------------------------------------------------
  MAC TEXTDISPSEL
    lda charg+{1}   ;3
    sta ENAM0       ;3
    lsr             ;2
    sta ENAM1       ;3
    lsr             ;2
    sta ENABL       ;3
    sec             ;2
.rep{1}
    lda charf+{1}   ;3
    sta GRP0        ;3
    lda chare+{1}   ;3
    sta GRP1        ;3
    lda #ColorHighlight+{2} ;2
    sta COLUPF      ;3
    sta COLUP0      ;3
    sta COLUP1      ;3
    lda chard+{1}   ;3
    sta GRP0        ;3
    lda charc+{1}   ;3
    ldy charb+{1}   ;3
    ldx chara+{1}   ;3
    sta GRP1        ;3
    sty GRP0        ;3
    stx GRP1        ;3
    sta GRP0        ;3
    inc charg       ;5 burn 5 cycles
    bcc .next{1}    ;2
    jsr burn16      ;16
    bcc .rep{1}     ;3
.next{1}
  ENDM

;  experimental macro to convert ascii to title data
; ------------------------------------------------------------------------------
  MAC PutChar
ASCIIBT      SET {1}
INV          SET 1
             IF [ASCIIBT==48]                  ; 0
                .byte Ch0
INV             SET 0
             ENDIF
             IF [ASCIIBT==49]                  ; 1
                .byte Ch1
INV             SET 0
             ENDIF
             IF [ASCIIBT==50]                  ; 2
                .byte Ch2
INV             SET 0
             ENDIF
             IF [ASCIIBT==51]                  ; 3
                .byte Ch3
INV             SET 0
             ENDIF
             IF [ASCIIBT==52]                  ; 4
                .byte Ch4
INV             SET 0
             ENDIF
             IF [ASCIIBT==53]                  ; 5
                .byte Ch5
INV             SET 0
             ENDIF
             IF [ASCIIBT==54]                  ; 6
                .byte Ch6
INV             SET 0
             ENDIF
             IF [ASCIIBT==55]                  ; 7
                .byte Ch7
INV             SET 0
             ENDIF
             IF [ASCIIBT==56]                  ; 8
                .byte Ch8
INV             SET 0
             ENDIF
             IF [ASCIIBT==57]                  ; 9
                .byte Ch9
INV             SET 0
             ENDIF
             IF [ASCIIBT==65]||[ASCIIBT==97]    ; A a
                .byte ChA
INV             SET 0
             ENDIF
             IF [ASCIIBT==66]||[ASCIIBT==98]    ; B b
                .byte ChB
INV             SET 0
             ENDIF
             IF [ASCIIBT==67]||[ASCIIBT==99]    ; C c
                .byte ChC
INV             SET 0
             ENDIF
             IF [ASCIIBT==68]||[ASCIIBT==100]   ; D d
                .byte ChD
INV             SET 0
             ENDIF
             IF [ASCIIBT==69]||[ASCIIBT==101]   ; E e
                .byte ChE
INV             SET 0
             ENDIF
             IF [ASCIIBT==70]||[ASCIIBT==102]   ; F f
                .byte ChF
INV             SET 0
             ENDIF
             IF [ASCIIBT==71]||[ASCIIBT==103]   ; G g
                .byte ChG
INV             SET 0
             ENDIF
             IF [ASCIIBT==72]||[ASCIIBT==104]   ; H h
                .byte ChH
INV             SET 0
             ENDIF
             IF [ASCIIBT==73]||[ASCIIBT==105]   ; I i
                .byte ChI
INV             SET 0
             ENDIF
             IF [ASCIIBT==74]||[ASCIIBT==106]   ; J j
                .byte ChJ
INV             SET 0
             ENDIF
             IF [ASCIIBT==75]||[ASCIIBT==107]   ; K k
                .byte ChK
INV             SET 0
             ENDIF
             IF [ASCIIBT==76]||[ASCIIBT==108]   ; L l
                .byte ChL
INV             SET 0
             ENDIF
             IF [ASCIIBT==77]||[ASCIIBT==109]   ; M m
                .byte ChM
INV             SET 0
             ENDIF
             IF [ASCIIBT==78]||[ASCIIBT==110]   ; N n
                .byte ChN
INV             SET 0
             ENDIF
             IF [ASCIIBT==79]||[ASCIIBT==111]   ; O o
                .byte ChO
INV             SET 0
             ENDIF
             IF [ASCIIBT==80]||[ASCIIBT==112]   ; P p
                .byte ChP
INV             SET 0
             ENDIF
             IF [ASCIIBT==81]||[ASCIIBT==113]   ; Q q
                .byte ChQ
INV             SET 0
             ENDIF
             IF [ASCIIBT==82]||[ASCIIBT==114]   ; R r
                .byte ChR
INV             SET 0
             ENDIF
             IF [ASCIIBT==83]||[ASCIIBT==115]   ; S s
                .byte ChS
INV             SET 0
             ENDIF
             IF [ASCIIBT==84]||[ASCIIBT==116]   ; T t
                .byte ChT
INV             SET 0
             ENDIF
             IF [ASCIIBT==85]||[ASCIIBT==117]   ; U u
                .byte ChU
INV             SET 0
             ENDIF
             IF [ASCIIBT==86]||[ASCIIBT==118]   ; V v
                .byte ChV
INV             SET 0
             ENDIF
             IF [ASCIIBT==87]||[ASCIIBT==119]   ; W w
                .byte ChW
INV             SET 0
             ENDIF
             IF [ASCIIBT==88]||[ASCIIBT==120]   ; X x
                .byte ChX
INV             SET 0
             ENDIF
             IF [ASCIIBT==89]||[ASCIIBT==121]   ; Y y
                .byte ChY
INV             SET 0
             ENDIF
             IF [ASCIIBT==90]||[ASCIIBT==122]   ; Z z
                .byte ChZ
INV             SET 0
             ENDIF
             IF [ASCIIBT==46]                  ; Dot
                .byte CDt
INV             SET 0
             ENDIF
             IF [ASCIIBT==95]                  ; Underscore for Double Dot
                .byte CDD
INV             SET 0
             ENDIF
             IF [ASCIIBT==45]                  ; Minus
                .byte CMn
INV             SET 0
             ENDIF
             IF [ASCIIBT==39]||[ASCIIBT==96]   ; Single Quote
                .byte CSQ
INV             SET 0
             ENDIF
             IF [ASCIIBT==40]||[ASCIIBT==91]   ; Opening Parenthesis
                .byte COP
INV             SET 0
             ENDIF
             IF [ASCIIBT==41]||[ASCIIBT==93]   ; Closing Parenthesis
                .byte CCP
INV             SET 0
             ENDIF
             IF [ASCIIBT==42]                  ; Asterisk
                .byte CAs
INV             SET 0
             ENDIF
             IF [INV==1]                       ; Space or unknown
                .byte Spc
             ENDIF
  ENDM

  MAC Put4Char
BYTESTRA     SET {1}
CHAR4        SET BYTESTRA&$FF
BYTESTRA     SET BYTESTRA-(BYTESTRA&$FF)
BYTESTRA     SET BYTESTRA/256
CHAR3        SET BYTESTRA&$FF
BYTESTRA     SET BYTESTRA-(BYTESTRA&$FF)
BYTESTRA     SET BYTESTRA/256
CHAR2        SET BYTESTRA&$FF
BYTESTRA     SET BYTESTRA-(BYTESTRA&$FF)
BYTESTRA     SET BYTESTRA/256
CHAR1        SET BYTESTRA&$FF

             PutChar CHAR1
             PutChar CHAR2
             PutChar CHAR3
             PutChar CHAR4
  ENDM

  MAC PutTitle
    Put4Char {1}
    Put4Char {2}
    Put4Char {3}
    PutChar  {4}&$FF
  ENDM

; ------------------------------------------------------------------------------
; ---                                                                        ---
; ---                     The actual Code starts here                        ---
; ---                                                                        ---
; ------------------------------------------------------------------------------

                SEG code
                ORG $F000

; Character graphics. Characters are stored in both high and low nibble
; most characters overlap at top and/or bottom to preserve space

; placed at the start of the rom so all character are page aligned and the
; characters ofsets can be  easily referenced by external tools.

CharSpr

ChE =<.
    .byte #%11101110    ;|### ### |
    .byte #%10001000    ;|#   #   |
    .byte #%11001100    ;|##  ##  |
    .byte #%10001000    ;|#   #   |
;    .byte #%11101110   ;|### ### | combined
ChI =<.
    .byte #%11101110    ;|### ### |
    .byte #%01000100    ;| #   #  |
    .byte #%01000100    ;| #   #  |
    .byte #%01000100    ;| #   #  |
;    .byte #%11101110   ;|### ### | combined
ChZ =<.
    .byte #%11101110    ;|### ### |
    .byte #%10001000    ;|#   #   |
    .byte #%01000100    ;| #   #  |
    .byte #%00100010    ;|  #   # |
;    .byte #%11101110   ;|### ### | combined
ChL =<.
    .byte #%11101110    ;|### ### |
    .byte #%10001000    ;|#   #   |
    .byte #%10001000    ;|#   #   |
;    .byte #%10001000   ;|#   #   | combined
;    .byte #%10001000   ;|#   #   |
ChF =<.
    .byte #%10001000    ;|#   #   |
    .byte #%10001000    ;|#   #   |
    .byte #%11001100    ;|##  ##  |
    .byte #%10001000    ;|#   #   |
;    .byte #%11101110   ;|### ### | combined
Ch1 =<.
    .byte #%11101110    ;|### ### |
    .byte #%01000100    ;| #   #  |
    .byte #%01000100    ;| #   #  |
    .byte #%11001100    ;|##  ##  |
;    .byte #%01000100   ;| #   #  | combined
CEx =<.                         
    .byte #%01000100    ;| #   #  | exclamation mark
    .byte #%00000000    ;|        |
;    .byte #%01000100   ;| #   #  | combined
;    .byte #%01000100   ;| #   #  |
;    .byte #%01000100   ;| #   #  |

ChT =<.
    .byte #%01000100    ;| #   #  |
    .byte #%01000100    ;| #   #  |
    .byte #%01000100    ;| #   #  |
;    .byte #%01000100   ;| #   #  | combined
;    .byte #%11101110   ;|### ### |
Ch4 =<.
    .byte #%01000100    ;| #   #  |
    .byte #%11101110    ;|### ### |
    .byte #%11001100    ;|##  ##  |
;    .byte #%10001000   ;|#   #   | combined with 7
;    .byte #%10001000   ;|#   #   |
Ch7 =<.
    .byte #%10001000    ;|#   #   |
    .byte #%10001000    ;|#   #   |
    .byte #%01000100    ;| #   #  |
    .byte #%00100010    ;|  #   # |
;    .byte #%11101110   ;|### ### | combined with 2
Ch2 =<.
    .byte #%11101110    ;|### ### |
    .byte #%10001000    ;|#   #   |
    .byte #%01000100    ;| #   #  |
    .byte #%00100010    ;|  #   # |
;    .byte #%11001100   ;|##  ##  | combined with 3
Ch3 =<.
    .byte #%11001100    ;|##  ##  |
    .byte #%00100010    ;|  #   # |
;    .byte #%11001100   ;|##  ##  | combined with 5
;    .byte #%00100010   ;|  #   # |
;    .byte #%11001100   ;|##  ##  |
Ch5 =<.
    .byte #%11001100    ;|##  ##  |
    .byte #%00100010    ;|  #   # |
    .byte #%11001100    ;|##  ##  |
    .byte #%10001000    ;|#   #   |
    .byte #%11101110    ;|### ### |
Ch9 =<.
    .byte #%11001100    ;|##  ##  |
    .byte #%00100010    ;|  #   # |
    .byte #%01100110    ;| ##  ## |
    .byte #%10101010    ;|# # # # |
;    .byte #%01000100   ;| #   #  | combined with 8
Ch8 =<.
    .byte #%01000100    ;| #   #  |
    .byte #%10101010    ;|# # # # |
    .byte #%01000100    ;| #   #  |
    .byte #%10101010    ;|# # # # |
;    .byte #%01000100   ;| #   #  | combined with 0
Ch0 =<.
ChO =<.                 ;           O is the same as 0
    .byte #%01000100    ;| #   #  |
    .byte #%10101010    ;|# # # # |
    .byte #%10101010    ;|# # # # |
    .byte #%10101010    ;|# # # # |
;    .byte #%01000100   ;| #   #  | combined with 6
Ch6 =<.
    .byte #%01000100    ;| #   #  |
    .byte #%10101010    ;|# # # # |
    .byte #%11001100    ;|##  ##  |
    .byte #%10001000    ;|#   #   |
;    .byte #%01100110   ;| ##  ## | combined
ChC =<.
    .byte #%01100110    ;| ##  ## |
    .byte #%10001000    ;|#   #   |
    .byte #%10001000    ;|#   #   |
    .byte #%10001000    ;|#   #   |
;    .byte #%01100110   ;| ##  ## | combined
ChG =<.
    .byte #%01100110    ;| ##  ## |
    .byte #%10101010    ;|# # # # |
    .byte #%10101010    ;|# # # # |
    .byte #%10001000    ;|#   #   |
;    .byte #%01100110   ;| ##  ## | combined
ChQ =<.
    .byte #%01100110    ;| ##  ## |
    .byte #%10101010    ;|# # # # |
    .byte #%10101010    ;|# # # # |
    .byte #%10101010    ;|# # # # |
    .byte #%01000100    ;| #   #  |
ChB =<.
    .byte #%11001100    ;|##  ##  |
    .byte #%10101010    ;|# # # # |
    .byte #%11001100    ;|##  ##  |
    .byte #%10101010    ;|# # # # |
;    .byte #%11001100   ;|##  ##  | combined
ChD =<.
    .byte #%11001100    ;|##  ##  |
    .byte #%10101010    ;|# # # # |
    .byte #%10101010    ;|# # # # |
    .byte #%10101010    ;|# # # # |
;    .byte #%11001100   ;|##  ##  | combined
ChJ =<.
    .byte #%11001100    ;|##  ##  |
    .byte #%00100010    ;|  #   # |
    .byte #%00100010    ;|  #   # |
    .byte #%00100010    ;|  #   # |
;    .byte #%01100110   ;| ##  ## | combined
ChU =<.
    .byte #%01100110    ;| ##  ## |
;    .byte #%10101010   ;|# # # # | combined with N
;    .byte #%10101010   ;|# # # # |
;    .byte #%10101010   ;|# # # # |
;    .byte #%10101010   ;|# # # # |
ChN =<.
    .byte #%10101010    ;|# # # # |
    .byte #%10101010    ;|# # # # |
    .byte #%10101010    ;|# # # # |
    .byte #%10101010    ;|# # # # |
;    .byte #%11001100   ;|##  ##  | combined with S
ChS =<.
    .byte #%11001100    ;|##  ##  |
    .byte #%00100010    ;|  #   # |
    .byte #%01000100    ;| #   #  |
    .byte #%10001000    ;|#   #   |
    .byte #%01100110    ;| ##  ## |
COP =<.                             ; Opening Parenthesis
    .byte #%00100010    ;|  #   # |
    .byte #%01000100    ;| #   #  |
    .byte #%01000100    ;| #   #  |
    .byte #%01000100    ;| #   #  |
    .byte #%00100010    ;|  #   # |
CCP =<.                             ; Closing Parenthesis
    .byte #%10001000    ;|#   #   |
    .byte #%01000100    ;| #   #  |
    .byte #%01000100    ;| #   #  |
    .byte #%01000100    ;| #   #  |
;    .byte #%10001000   ;|#   #   | combined
ChP =<.
    .byte #%10001000    ;|#   #   |
    .byte #%11001100    ;|##  ##  |
    .byte #%10101010    ;|# # # # |
    .byte #%10101010    ;|# # # # |
    .byte #%11001100    ;|##  ##  |
ChA =<.
    .byte #%10101010    ;|# # # # |
    .byte #%11101110    ;|### ### |
    .byte #%10101010    ;|# # # # |
    .byte #%10101010    ;|# # # # |
;    .byte #%01000100   ;| #   #  | combined
ChV =<.
    .byte #%01000100    ;| #   #  |
    .byte #%11101110    ;|### ### |
    .byte #%10101010    ;|# # # # |
    .byte #%10101010    ;|# # # # |
;    .byte #%10101010   ;|# # # # | combined
ChW =<.
    .byte #%10101010    ;|# # # # |
    .byte #%11101110    ;|### ### |
;    .byte #%10101010   ;|# # # # | combined with M
;    .byte #%10101010   ;|# # # # |
;    .byte #%10101010   ;|# # # # |
ChM =<.
    .byte #%10101010    ;|# # # # |
    .byte #%10101010    ;|# # # # |
    .byte #%10101010    ;|# # # # |
    .byte #%11101110    ;|### ### |
;    .byte #%10101010   ;|# # # # | combined
ChR =<.
    .byte #%10101010    ;|# # # # |
    .byte #%11001100    ;|##  ##  |
    .byte #%10101010    ;|# # # # |
    .byte #%10101010    ;|# # # # |
;    .byte #%11001100   ;|##  ##  | combined
ChY =<.
    .byte #%11001100    ;|##  ##  |
    .byte #%00100010    ;|  #   # |
    .byte #%01100110    ;| ##  ## |
;    .byte #%10101010   ;|# # # # | combined
;    .byte #%10101010   ;|# # # # |
ChX =<.
    .byte #%10101010    ;|# # # # |
    .byte #%10101010    ;|# # # # |
    .byte #%01000100    ;| #   #  |
;    .byte #%10101010   ;|# # # # | combined
;    .byte #%10101010   ;|# # # # |
ChK =<.
    .byte #%10101010    ;|# # # # |
    .byte #%10101010    ;|# # # # |
    .byte #%11001100    ;|##  ##  |
;    .byte #%10101010   ;|# # # # | combined
;    .byte #%10101010   ;|# # # # |
ChH =<.
    .byte #%10101010    ;|# # # # |
    .byte #%10101010    ;|# # # # |
    .byte #%11101110    ;|### ### |
    .byte #%10101010    ;|# # # # |
;    .byte #%10101010   ;|# # # # | combined
CAs =<.
    .byte #%10101010    ;|# # # # |    ; Asterisk
    .byte #%01000100    ;| #   #  |
    .byte #%11101110    ;|### ### |
    .byte #%01000100    ;| #   #  |
;    .byte #%10101010   ;|# # # # | combined
CDD =<.                             ; Double Dot
    .byte #%10101010    ;|# # # # |
;    .byte #%00000000   ;|        |
;    .byte #%00000000   ;|        |
;    .byte #%00000000   ;|        |
;    .byte #%00000000   ;|        |
Spc =<.                             ; Space
    .byte #%00000000    ;|        |
    .byte #%00000000    ;|        |
;    .byte #%00000000   ;|        | combined
;    .byte #%00000000   ;|        |
;    .byte #%00000000   ;|        |
CSQ =<.                             ; Single Quote
    .byte #%00000000    ;|        |
    .byte #%00000000    ;|        |
    .byte #%00000000    ;|        |
    .byte #%01000100    ;| #   #  |
;    .byte #%01000100   ;| #   #  | combined
CDt =<.                             ; Dot
    .byte #%01000100    ;| #   #  |
    .byte #%00000000    ;|        |
    .byte #%00000000    ;|        |
;    .byte #%00000000   ;|        | combined
;    .byte #%00000000   ;|        |
CMn =<.                             ; Minus
    .byte #%00000000    ;|        |
    .byte #%00000000    ;|        |
    .byte #%11101110    ;|### ### |
    .byte #%00000000    ;|        |
    .byte #%00000000    ;|        |

;draw normal title line. (Code moved here to prevent page boundary shifting)

DrawTitle:
        TEXTDISP 0, TFX0
        TEXTDISP 1, TFX1
        TEXTDISP 2, TFX2
        TEXTDISP 3, TFX3
        TEXTDISP 4, TFX4
        JMP continue        ;3

;draw selected title line. (Code moved here to prevent page boundary shifting)

DrawSelectedTitle:
        TEXTDISPSEL 0, HFX0
        TEXTDISPSEL 1, HFX1
        TEXTDISPSEL 2, HFX2
        TEXTDISPSEL 3, HFX3
        TEXTDISPSEL 4, HFX4
        JMP continue        ;3

; ------------------------------------------------------------------------------
;    Clear RAM and all TIA registers and initialize variables
; ------------------------------------------------------------------------------

Start
        sei                     ; disable interrupts
        cld                     ; clear decimal mode
        ldx #$00                ; inputs
        stx SWACNT              ; set port a and b to inputs
        stx SWBCNT                
        dex                     ; X,S = $ff
        txs                       
        ldx #RamDataEnd-RamData   
InitRam                           
        lda RamData-1,x         ; copy preset vars and ramcode to end of ram
        pha                       
        dex                       
        bne InitRam               
        txa                     ; A = 0
clear                             
        tsx                     ; set stact below initialised ram
        pha                     ; clear remaining ram and tia registers
        bne clear               ; when done stack is $ff again
        ldx #Stack              ; set stack below initialised ram
        txs

;---------------------------------------------------------------------------
;   Initialize registers
;---------------------------------------------------------------------------

        ldx #MenuBarGfx ; PF1 is used to display the selected menu item (It also covers the repeated ball and missle sprites)
        lda #%00000101  ; ball and missle size 1 clock;playfield priority;use playfield color;reflect playfield
        sta WSYNC       ; fixed timing needed to position the sprite objects
        stx PF1
        sta CTRLPF
        sta GRP0
        sta GRP1
        lda #$03        ; set both players to 3 copies
        sta NUSIZ0
        sta NUSIZ1
        lsr             ; A=1 set vertical delay on for both players
        sta VDELP0
        sta RESM0
        sta RESM1
        sta VDELP1
        sta RESBL
        sta RESP0
        sta RESP1
        lda #%11110000  ; Horizontal move P0 1 pixel right
        sta HMP1
        asl             ; A = %11100000 Horizontal move P1 2 pixels right
        sta HMP0
        lda #%10000000  ; Horizontal move Ball 8 pixels right
        sta HMBL
        lda #%10110000  ; Horizontal move M0 5 pixels right
        sta HMM0
        lda #%01010000  ; Horizontal move M1 5 pixels left
        sta HMM1
        sta WSYNC
        sta HMOVE

;--------------------------------------------------------------------------
; GameLoop
;--------------------------------------------------------------------------

GameLoop

;--------------------------------------------------------------------------
; VSync
;--------------------------------------------------------------------------

        VERTICAL_SYNC
        lda #VBLANK_TMR ; prepare timer to exit blank period (44)
        sta TIM64T      ; turn it on
        jsr UserInput

;--------------------------------------------------------------------------
; Draw visible area of a frame
;--------------------------------------------------------------------------

vbLoop
        lda INTIM       ; check timer for end of VBLANK period
        bne vbLoop      ; loop until it reaches 0
                          
    IF ColorBG > 0        
                          
        sta WSYNC         
        ;lda #$00       ; A=0 from INTIM
        sta VBLANK      ; end screen blank

     ENDIF

; ------------------------------------------------------------------------------
;    Draw menu
; ------------------------------------------------------------------------------

        ;lda #0                 ; A=0 from INTIM
        sta textPtr             ; reset page title string offset
        sta LineCounter         ; reset title line counter

mainTextLoop

; set up the stack for building screen data

        ldx #chars              ;2 stack is used to store gfx and used as counter
        txs                     ;2
        ldy textPtr             ;3 get menu page line and title char offset
        dey                     ;2 adjust for dummy char

; loop through the character pairs

textLineLoop

; load the next two text characters

        lda (TitleStringPtr),y  ;5/6  Note extra cycle for chars that go over page boundaries
        tax                     ;2    worst case is 13 extra cycles
        iny                     ;2
        lda (TitleStringPtr),y  ;5/6
        iny                     ;2
        sty textPtr             ;3
        tay                     ;2

; build screen data for next two characters

        lda CharSpr,x           ;4
        eor CharSpr,y           ;4
        and #$f0                ;2
        eor CharSpr,y           ;4
        pha                     ;3
        lda CharSpr+1,x         ;4
        eor CharSpr+1,y         ;4
        and #$f0                ;2
        eor CharSpr+1,y         ;4
        pha                     ;3
        lda CharSpr+2,x         ;4
        eor CharSpr+2,y         ;4
        and #$f0                ;2
        eor CharSpr+2,y         ;4
        pha                     ;3
        lda CharSpr+3,x         ;4
        eor CharSpr+3,y         ;4
        and #$f0                ;2
        eor CharSpr+3,y         ;4
        pha                     ;3
        lda CharSpr+4,x         ;4
        eor CharSpr+4,y         ;4
        and #$f0                ;2
        eor CharSpr+4,y         ;4
        pha                     ;3

; next character pair

        ldy textPtr             ;3
        tsx                     ;2 using stack as counter
        bmi textLineLoop        ;2

        sta WSYNC               ;  synchronize because above title fetching code may take
                                ;  1-13 extra cycles because of cross page character fetching
        ldx #Stack              ;2 reset stack
        txs                     ;2
        jsr burn16              ;16
        jsr burn14              ;14

; now render it asap

        lda LineCounter         ;3
        inc LineCounter         ;5
        cmp SelectedLine        ;3
        sec                     ;2  add one extra so we dont have to use clc
        beq Selected            ;2/3

        adc SelectedTitle       ;3  SelectedTitle+1+Linecounter-SelectedLine-1
        sbc SelectedLine        ;3
        
PatchTitles1 = .+1             ; create symbol for patching

        cmp #NrTitles           ;2
        bcs DrawBlankTitle      ;2/3

; draw normal title

        jmp DrawTitle           ;3

; draw selected title

Selected
        pla                     ;4 just burn 9 extra cycles
        pha                     ;3
        nop                     ;2
        jmp DrawSelectedTitle   ;3

; draw blank line

DrawBlankTitle
        ldy #11                 ; blank title scanlines
DrawBlanks
        sta WSYNC
        dey
        bne DrawBlanks

;all drawing methods continue here

continue:
        lda #ColorBG            ;2 make text pixels black for blank lines below text
        sta COLUP0              ;3
        sta COLUP1              ;3
        sta COLUPF              ;3 make menu bar black below text

        lda LineCounter         ;3
        cmp #NrLines            ;2
        beq overscan            ;2/3
        jmp mainTextLoop        ;3

;--------------------------------------------------------------------------
; Overscan
;--------------------------------------------------------------------------

overscan
    IF ColorBG > 0

        lda #$02
        sta VBLANK

    ENDIF
        lda #ColorBG
        sta COLUBK
        lda #OVSCAN_TMR         ; Use the timer to make sure overscan takes (34)
        sta TIM64T              ; 30 scan lines.  29 scan lines * 76 = 2204 / 64 = 34.4

;    Check fire button or reset Pressed

        lda SWCHB               ; RESET switch bit 0 to bit 7
        ror
        ror
        and INPT4               ; mask with joystick fire button bit 7
        rol                     ; move pressed/release state to carry
        rol LastButtonState     ; shift into last buttonState
        lda LastButtonState
        eor #$0F                ; 4 pressed,4 released states
        beq ExecuteTitle        ; brance button released for 4 frames
wait
        lda INTIM               ; We finished, but wait for timer
        bne wait               ; by looping till zero

        jmp GameLoop            ; back to top

ExecuteTitle

;Note:
;   BankSwitchBank contains the first available game bank
;   BankTable is a list of (packed) nibbles containing
;   the game sizes where 0=4K game and 15 a 64K game
;   optionally if a game is 4K the bankswitch will be locked

        ldx #0                  ; Table index
        inc SelectedTitle       ; make first title starts at 1
FindBank
        lda RomSizeTable,x
        and #$0f                ; low nibble only
        dec SelectedTitle
        beq testRomSize         ; found game bank. Continue with size test

        sec
        adc BankSwitchBank      ; Bank += 1..16
        sta BankSwitchBank      ; update bank
        lda RomSizeTable,x        
        lsr                     ; move to low nibble
        lsr                       
        lsr                       
        lsr                       
        dec SelectedTitle         
        beq testRomSize         ; found game bank. Continue with size test
        sec                       
        adc BankSwitchBank      ; Bank += 1..16
        sta BankSwitchBank      ; update bank
        inx                     ; next table entry
        bne FindBank            ; always loops (x never gets zero)
                                  
testRomSize                       
        cmp #01                 ; no carry if game size is 4K
        lda BankSwitchBank
        bcs NoLock
        
PatchLock = .+1                 ; create symbol for patching
                                  
        ora #CART_LOCK          ; lock 4K roms (if cart supports it)
NoLock                            
       bit BankSwitchBank       ; bank bit 6 to overflow flag for flash cart
       bvc noBankFix              
                                  
PatchBankFix = .+1              ; create symbol for patching
                                  
       adc #CART_FLASH          ; move bank bit 6 to 7 for flash cart
noBankFix                         
       sta BankSwitchBank       ; update bank
       jmp BankSwitchCode

; ------------------------------------------------------------------------------
;   Checking the controls during vblank
; ------------------------------------------------------------------------------

; After a control was acted upon, JoyDelay variable is counted down to
; avoid unwanted controls

TitleLen            = 13
FirstPage           = TitleStrings
LastPageTopTitle    = (NrTitles-1) / NrLines * NrLines
LastPage            = TitleStrings + LastPageTopTitle * TitleLen

UserInput
        ldx JoyDelay        ; decrement joystick delay counter
        dex
        bpl SetJoyDelay     ; ignore input while still counting down

        ;JoyDelay == 0, handle input

        lda	SWCHB
        and #$0A            ; keep bit 3 B/W, and bit 1: SELECT only
        beq UpPressed       ; B/W selected and SELECT pressed
        and #$02            ; now test SELECT only
        beq DownPressed     ; COLOR selected and SELECT pressed
        lda #$20            ; up mask
        bit	SWCHA           ; test with joysticks
        bpl RightPressed    ; bit 7=0: P0.right
        bvc LeftPressed     ; bit 6=0: P0.left
        beq DownPressed     ; bit 5=0: P0.down
        lsr                 ; A=$10 down mask
        bit	SWCHA           ; test with joysticks
        beq UpPressed       ; bit 4=0: P0.up
        ;rts

;subs to burn some cycles

burn16:
        nop                 ;2
burn14:
        clc                 ;2
burn12:
        rts                 ;6

ResetJoyDelay
        ldx #RepeatDelay    ; number of frames joystick input is ignored

SetJoyDelay
        stx JoyDelay        ; update joystick delay counter
NoChange
        rts

; UP button or B/W + SELECT pressed, select previous item

UpPressed
        lda SelectedTitle           ; Check if the selected title is the first one
        beq NoChange                ; If so, we can't go up further

        dec SelectedTitle           ; Select the previous title
        dec SelectedLine            ; select the line above
        bpl ResetJoyDelay           ; branch it was't at the top

        lda #NrLines-1
        sta SelectedLine            ; set SelectedLine at bottom
PrevPage
        lda TitleStringPtr
        sec
        sbc #NrLines * TitleLen     ; one page of characters
        sta TitleStringPtr
        bcs .NoUnderflow
        dec TitleStringPtr_MSB
.NoUnderflow
        bne ResetJoyDelay           ;branch always

LeftPressed
        lda SelectedTitle
        sec
        sbc #NrLines
        sta SelectedTitle
        bcs PrevPage                ;select previous page

        ;clc
        
PatchLastPageTitle1 = .+1           ;create symbol for patching

        adc #LastPageTopTitle + NrLines ;+NrLines to compensate above substraction
        
PatchTitles2 = .+1

        cmp #NrTitles
        bcc SetLastPage

SetLastTitle
PatchLastLine = .+1                 ;create symbol for patching

        lda #(NrTitles-1) % NrLines ;set Last line on last page
        sta SelectedLine
        
PatchLastTitle1 = .+1               ;create symbol for patching

        lda #NrTitles-1             ;last title

SetLastPage
        sta SelectedTitle
        
PatchLastPageLSB = .+1              ;create symbol for patching
        
        lda #<LastPage
        sta TitleStringPtr
        
PatchLastPageMSB = .+1              ;create symbol for patching

        lda #>LastPage
SetPage_MSB
        sta TitleStringPtr_MSB
        bne ResetJoyDelay

; RIGHT button pressed, select next page

RightPressed
        lda SelectedTitle
        clc
        adc #NrLines
        sta SelectedTitle
        
PatchTitles3 = .+1
        
        cmp #NrTitles
        bcc NextPage                    ; set next page if there is one
        
PatchLastPageTitle2 = .+1               ;create symbol for patching

        cmp #LastPageTopTitle + NrLines ; test if we are on the last page
        bcc SetLastTitle                ; if not, show last page

        ;wrap to first page

        lda SelectedLine
        sta SelectedTitle
        lda #<FirstPage
        sta TitleStringPtr
        lda #>FirstPage
        bne SetPage_MSB             ; set MSB and joystick delay

; DOWN button or COLOR + SELECT pressed, select next item

DownPressed
        lda SelectedTitle           ; Check if the selected title is the last one
        
PatchLastTitle2 = .+1        

        cmp #NrTitles-1             
        bcs NoChange                ; If so, skip moving down

        inc SelectedTitle           ; Select the next title
        inc SelectedLine
        lda SelectedLine
        ;clc                        ; carry is clear from above
        adc #-NrLines
        bcc ResetJoyDelay

        sta SelectedLine            ; A=0
NextPage
        lda TitleStringPtr
        clc
        adc #NrLines * TitleLen     ; substracting a negative number to add a value
        sta TitleStringPtr
        bcc .NoOverFlow
        inc TitleStringPtr_MSB
.NoOverFlow
        bne ResetJoyDelay

; ------------------------------------------------------------------------------
;            Table of bank titles written in ASCII (13 chars each)
; ------------------------------------------------------------------------------

TitleStrings
     ; For now the allowed characters are: 0-9 A-Z a-z . - ' ( ) * and _ for double dot
     ;
     ; The lines use the new macro, sadly it only allows for strings
     ; of 4 characters to be send. So titles are split in the middle

     PutTitle " -*(", "Firs", "t)*-", " "
     PutTitle "2ND_", "GAME", "__00", "2"
     PutTitle "ABCD", "EFGH", "I_00", "3"
     PutTitle "JKLM", "NOPQ", "R_00", "4"
     PutTitle "STUV", "WXYZ", "__00", "5"
     PutTitle "Game", "Titl", "e_00", "6"
     PutTitle "Game", "Titl", "e_00", "7"
     PutTitle "Game", "Titl", "e_00", "8"
     PutTitle "Game", "Titl", "e_00", "9"

     PutTitle "Game", "Titl", "e_01", "0"
     PutTitle "Game", "Titl", "e_01", "1"
     PutTitle "Game", "Titl", "e_01", "2"
     PutTitle "Game", "Titl", "e_01", "3"
     PutTitle "Game", "Titl", "e_01", "4"
     PutTitle "Game", "Titl", "e_01", "5"
     PutTitle "Game", "Titl", "e_01", "6"
     PutTitle "Game", "Titl", "e_01", "7"
     PutTitle "Game", "Titl", "e_01", "8"
     PutTitle "Game", "Titl", "e_01", "9"

     PutTitle "Game", "Titl", "e_02", "0"
     PutTitle "Game", "Titl", "e_02", "1"
     PutTitle "Game", "Titl", "e_02", "2"
     PutTitle "Game", "Titl", "e_02", "3"
     PutTitle "Game", "Titl", "e_02", "4"
     PutTitle "Game", "Titl", "e_02", "5"
     PutTitle "Game", "Titl", "e_02", "6"
     PutTitle "Game", "Titl", "e_02", "7"
     PutTitle "Game", "Titl", "e_02", "8"
     PutTitle "Game", "Titl", "e_02", "9"

     PutTitle "Game", "Titl", "e_03", "0"
     PutTitle "Game", "Titl", "e_03", "1"
     PutTitle "Game", "Titl", "e_03", "2"
     PutTitle "Game", "Titl", "e_03", "3"
     PutTitle "Game", "Titl", "e_03", "4"
     PutTitle "Game", "Titl", "e_03", "5"
     PutTitle "Game", "Titl", "e_03", "6"
     PutTitle "Game", "Titl", "e_03", "7"
     PutTitle "Game", "Titl", "e_03", "8"
     PutTitle "Game", "Titl", "e_03", "9"

     PutTitle "Game", "Titl", "e_04", "0"
     PutTitle "Game", "Titl", "e_04", "1"
     PutTitle "Game", "Titl", "e_04", "2"
     PutTitle "Game", "Titl", "e_04", "3"
     PutTitle "Game", "Titl", "e_04", "4"
     PutTitle "Game", "Titl", "e_04", "5"
     PutTitle "Game", "Titl", "e_04", "6"
     PutTitle "Game", "Titl", "e_04", "7"
     PutTitle "Game", "Titl", "e_04", "8"
     PutTitle "Game", "Titl", "e_04", "9"

     PutTitle "Game", "Titl", "e_05", "0"
     PutTitle "Game", "Titl", "e_05", "1"
     PutTitle "Game", "Titl", "e_05", "2"
     PutTitle "Game", "Titl", "e_05", "3"
     PutTitle "Game", "Titl", "e_05", "4"
     PutTitle "Game", "Titl", "e_05", "5"
     PutTitle "Game", "Titl", "e_05", "6"
     PutTitle "Game", "Titl", "e_05", "7"
     PutTitle "Game", "Titl", "e_05", "8"
     PutTitle "Game", "Titl", "e_05", "9"

     PutTitle "Game", "Titl", "e_06", "0"
     PutTitle "Game", "Titl", "e_06", "1"
     PutTitle "Game", "Titl", "e_06", "2"
     PutTitle "Game", "Titl", "e_06", "3"
     PutTitle "Game", "Titl", "e_06", "4"
     PutTitle "Game", "Titl", "e_06", "5"
     PutTitle "Game", "Titl", "e_06", "6"
     PutTitle "Game", "Titl", "e_06", "7"
     PutTitle "Game", "Titl", "e_06", "8"
     PutTitle "Game", "Titl", "e_06", "9"

     PutTitle "Game", "Titl", "e_07", "0"
     PutTitle "Game", "Titl", "e_07", "1"
     PutTitle "Game", "Titl", "e_07", "2"
     PutTitle "Game", "Titl", "e_07", "3"
     PutTitle "Game", "Titl", "e_07", "4"
     PutTitle "Game", "Titl", "e_07", "5"
     PutTitle "Game", "Titl", "e_07", "6"
     PutTitle "Game", "Titl", "e_07", "7"
     PutTitle "Game", "Titl", "e_07", "8"
     PutTitle "Game", "Titl", "e_07", "9"

     PutTitle "Game", "Titl", "e_08", "0"
     PutTitle "Game", "Titl", "e_08", "1"
     PutTitle "Game", "Titl", "e_08", "2"
     PutTitle "Game", "Titl", "e_08", "3"
     PutTitle "Game", "Titl", "e_08", "4"
     PutTitle "Game", "Titl", "e_08", "5"
     PutTitle "Game", "Titl", "e_08", "6"
     PutTitle "Game", "Titl", "e_08", "7"
     PutTitle "Game", "Titl", "e_08", "8"
     PutTitle "Game", "Titl", "e_08", "9"

     PutTitle "Game", "Titl", "e_09", "0"
     PutTitle "Game", "Titl", "e_09", "1"
     PutTitle "Game", "Titl", "e_09", "2"
     PutTitle "Game", "Titl", "e_09", "3"
     PutTitle "Game", "Titl", "e_09", "4"
     PutTitle "Game", "Titl", "e_09", "5"
     PutTitle "Game", "Titl", "e_09", "6"
     PutTitle "Game", "Titl", "e_09", "7"
     PutTitle "Game", "Titl", "e_09", "8"
     PutTitle "Game", "Titl", "e_09", "9"

     PutTitle "Game", "Titl", "e_10", "0"
     PutTitle "Game", "Titl", "e_10", "1"
     PutTitle "Game", "Titl", "e_10", "2"
     PutTitle "Game", "Titl", "e_10", "3"
     PutTitle "Game", "Titl", "e_10", "4"
     PutTitle "Game", "Titl", "e_10", "5"
     PutTitle "Game", "Titl", "e_10", "6"
     PutTitle "Game", "Titl", "e_10", "7"
     PutTitle "Game", "Titl", "e_10", "8"
     PutTitle "Game", "Titl", "e_10", "9"

     PutTitle "Game", "Titl", "e_11", "0"
     PutTitle "Game", "Titl", "e_11", "1"
     PutTitle "Game", "Titl", "e_11", "2"
     PutTitle "Game", "Titl", "e_11", "3"
     PutTitle "Game", "Titl", "e_11", "4"
     PutTitle "Game", "Titl", "e_11", "5"
     PutTitle "Game", "Titl", "e_11", "6"
     PutTitle "Game", "Titl", "e_11", "7"
     PutTitle "Game", "Titl", "e_11", "8"
     PutTitle "Game", "Titl", "e_11", "9"

     PutTitle "Game", "Titl", "e_12", "0"
     PutTitle "Game", "Titl", "e_12", "1"
     PutTitle "Game", "Titl", "e_12", "2"
     PutTitle "Game", "Titl", "e_12", "3"
     PutTitle "Game", "Titl", "e_12", "4"
     PutTitle "Game", "Titl", "e_12", "5"
     PutTitle "Game", "Titl", "e_12", "6"
     PutTitle "Game", "Titl", "e_12", "7"
     PutTitle "Game", "Titl", "e_12", "8"
     PutTitle "Game", "Titl", "e_12", "9"

     PutTitle "Game", "Titl", "e_13", "0"
     PutTitle "Game", "Titl", "e_13", "1"
     PutTitle "Game", "Titl", "e_13", "2"
     PutTitle "Game", "Titl", "e_13", "3"
     PutTitle "Game", "Titl", "e_13", "4"
     PutTitle "Game", "Titl", "e_13", "5"
     PutTitle "Game", "Titl", "e_13", "6"
     PutTitle "Game", "Titl", "e_13", "7"
     PutTitle "Game", "Titl", "e_13", "8"
     PutTitle "Game", "Titl", "e_13", "9"

     PutTitle "Game", "Titl", "e_14", "0"
     PutTitle "Game", "Titl", "e_14", "1"
     PutTitle "Game", "Titl", "e_14", "2"
     PutTitle "Game", "Titl", "e_14", "3"
     PutTitle "Game", "Titl", "e_14", "4"
     PutTitle "Game", "Titl", "e_14", "5"
     PutTitle "Game", "Titl", "e_14", "6"
     PutTitle "Game", "Titl", "e_14", "7"
     PutTitle "Game", "Titl", "e_14", "8"
     PutTitle "Game", "Titl", "e_14", "9"

     PutTitle "Game", "Titl", "e_15", "0"
     PutTitle "Game", "Titl", "e_15", "1"
     PutTitle "Game", "Titl", "e_15", "2"
     PutTitle "Game", "Titl", "e_15", "3"
     PutTitle "Game", "Titl", "e_15", "4"
     PutTitle "Game", "Titl", "e_15", "5"
     PutTitle "Game", "Titl", "e_15", "6"
     PutTitle "Game", "Titl", "e_15", "7"
     PutTitle "Game", "Titl", "e_15", "8"
     PutTitle "Game", "Titl", "e_15", "9"

     PutTitle "Game", "Titl", "e_16", "0"
     PutTitle "Game", "Titl", "e_16", "1"
     PutTitle "Game", "Titl", "e_16", "2"
     PutTitle "Game", "Titl", "e_16", "3"
     PutTitle "Game", "Titl", "e_16", "4"
     PutTitle "Game", "Titl", "e_16", "5"
     PutTitle "Game", "Titl", "e_16", "6"
     PutTitle "Game", "Titl", "e_16", "7"
     PutTitle "Game", "Titl", "e_16", "8"
     PutTitle "Game", "Titl", "e_16", "9"

     PutTitle "Game", "Titl", "e_17", "0"
     PutTitle "Game", "Titl", "e_17", "1"
     PutTitle "Game", "Titl", "e_17", "2"
     PutTitle "Game", "Titl", "e_17", "3"
     PutTitle "Game", "Titl", "e_17", "4"
     PutTitle "Game", "Titl", "e_17", "5"
     PutTitle "Game", "Titl", "e_17", "6"
     PutTitle "Game", "Titl", "e_17", "7"
     PutTitle "Game", "Titl", "e_17", "8"
     PutTitle "Game", "Titl", "e_17", "9"

     PutTitle "Game", "Titl", "e_18", "0"
     PutTitle "Game", "Titl", "e_18", "1"
     PutTitle "Game", "Titl", "e_18", "2"
     PutTitle "Game", "Titl", "e_18", "3"
     PutTitle "Game", "Titl", "e_18", "4"
     PutTitle "Game", "Titl", "e_18", "5"
     PutTitle "Game", "Titl", "e_18", "6"
     PutTitle "Game", "Titl", "e_18", "7"
     PutTitle "Game", "Titl", "e_18", "8"
     PutTitle "Game", "Titl", "e_18", "9"

     PutTitle "Game", "Titl", "e_19", "0"
     PutTitle "Game", "Titl", "e_19", "1"
     PutTitle "Game", "Titl", "e_19", "2"
     PutTitle "Game", "Titl", "e_19", "3"
     PutTitle "Game", "Titl", "e_19", "4"
     PutTitle "Game", "Titl", "e_19", "5"
     PutTitle "Game", "Titl", "e_19", "6"
     PutTitle "Game", "Titl", "e_19", "7"
     PutTitle "Game", "Titl", "e_19", "8"
     PutTitle "Game", "Titl", "e_19", "9"

     PutTitle "Game", "Titl", "e_20", "0"
     PutTitle "Game", "Titl", "e_20", "1"
     PutTitle "Game", "Titl", "e_20", "2"
     PutTitle "Game", "Titl", "e_20", "3"
     PutTitle "Game", "Titl", "e_20", "4"
     PutTitle "Game", "Titl", "e_20", "5"
     PutTitle "Game", "Titl", "e_20", "6"
     PutTitle "Game", "Titl", "e_20", "7"
     PutTitle "Game", "Titl", "e_20", "8"
     PutTitle "Game", "Titl", "e_20", "9"

     PutTitle "Game", "Titl", "e_21", "0"
;     PutTitle "Game", "Titl", "e_21", "1"

    PutTitle "THE ", "LAST", " GAM", "E"

;each byte contains the rom size of 2 titles stored as nibbles.
;The low nibble contains the first title. nibble value = romsize/4K-1
;do 0 for 4K title and 15 for a 64K title

RomSizeTable
    .byte  0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte  0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte  0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte  0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte  0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte  0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte  0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte  0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte  0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte  0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte  0, 0, 0, 0, 0, 0             ;212/2 rom sizes

; ------------------------------------------------------------------------------
;non zero initialized ram vars and code copied to end of ram
; ------------------------------------------------------------------------------

RamData

Stack           = 255+.-RamDataEnd

LastButtonState   = 256+.-RamDataEnd

        .byte   $FF                 ; joystick button not pressed for 8 frames

TitleStringPtr  = 256+.-RamDataEnd

TitleStringPtr_MSB = TitleStringPtr+1
        .word   TitleStrings

BankSwitchCode  = 256 + . - RamDataEnd
BankSwitchBank  = 256 + . - RamDataEnd + 1

PatchStartBank  = .+1               ; create symbol for patching

       lda $0800+FirstTitleBank     ; 00F3 select bank
       lda #$00                     ; 00F6 clear ram below stack and TIA regs
.clear
       tsx                          ; 00F8
       pha                          ; 00F9
       bne .clear                   ; 00FA loop until X=0 and stack = FF
       tay                          ; 00FC Y = 0
       jmp ($FFFC)                  ; 00FD execute title

RamDataEnd

    echo $FFF5-.," Bytes available"

; ------------------------------------------------------------------------------

    ORG $FFF5

BankswitchStr
    .byte "MDMC"                    ; 'Menu Driven Mega Cart' Banks-witch recognition for Stella

    ORG $FFF9                       ; 'Needed only in case of a reset button
    .byte $4C                       ; JMP absolute instruction
; -----------------------------------------------------------------------------
    ORG $FFFA
InterruptVectors
    .word Start                     ; NMI
    .word Start                     ; RESET
    .word Start                     ; IRQ

    END
