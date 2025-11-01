#include "soc/gpio_reg.h"
#define PIN_GREEN 2
#define PIN_YELLOW 3
#define PIN_RED 8
#define PIN_SWITCH 7
#define MASK_GREEN (1u << PIN_GREEN) // 0x00000004
#define MASK_YELLOW (1u << PIN_YELLOW) // 0x00000008
#define MASK_RED (1u << PIN_RED) // 0x100000000
#define MASK_SWITCH (1u << PIN_SWITCH) // 0x10000000
#define MASK_GYR (MASK_GREEN | MASK_YELLOW | MASK_RED)
 .text
 .global traffic_lights
 .type traffic_lights, @function





# void traffic_lights(void);
traffic_lights:
 # enable output for PINs 2 (green), 3 (yellow) and 8 (red)
 #GPIO_ENABLE_W1TS_REG = MASK_GYR → OUTPUT τα GPIO2, GPIO3, GPIO8
li t0,GPIO_ENABLE_W1TS_REG
li t1,MASK_GYR
sw   t1, 0(t0)


 # enable input for PIN 7 (switch = PIN7)
#GPIO_ENABLE_W1TC_REG = MASK_SWITCH → INPUT ΤΟ GPIO7
li t0,GPIO_ENABLE_W1TC_REG
li t1,MASK_SWITCH
sw t1,0(t0)




 



 # ALL LEDS OFF: set bits -> LOW
#GPIO_OUT_W1TC_REG = MASK_GYR → LOW στα GPIO2, GPIO3, GPIO8
li t0,GPIO_OUT_W1TC_REG
li t1,MASK_GYR
sw t1,0(t0)




read_mode:
# Διαβάζει τον διακόπτη εισόδου και με βάση την τιμή του επιλέγει night_mode(1) ή day_mode (0).
li t0,GPIO_IN_REG
lw t1,MASK_SWITCH
and t2,t1,t0
#GPIO_IN_REG AND MASK_SWITCH → Έλεγχος κατάστασης GPIO7 (Low/High)

day_mode:



# ALL LEDS OFF
#GPIO_OUT_W1TC_REG = MASK_GYR → LOW στα GPIO2, GPIO3, GPIO8
li t0,GPIO_OUT_W1TC_REG
li t1,MASK_GYR
sw t1,0(t0)



#…
# LED_GREEN ON
#GPIO_OUT_W1TS_REG = MASK_GREEN → HIGH μόνο στο GPIO2
li t0,GPIO_OUT_W1TS_REG
li t1,MASK_GREEN 
SW t1,0(t0)
# delay: 1 sec
li a0, 1000000    # περίπου 1 δευτερόλεπτο
jal delay




# ALL LEDS OFF
#GPIO_OUT_W1TC_REG = MASK_GYR → LOW στα GPIO2, GPIO3, GPIO8
li t0,GPIO_OUT_W1TC_REG
li t1,MASK_GYR
sw t1,0(t0)

# LED_YELLOW ON
#GPIO_OUT_ W1TS_REG = MASK_YELLOW → HIGH μόνο στο GPIO3
li t0,GPIO_OUT_W1TS_REG
li t1,MASK_YELLOW
sw t1,0(t0)
# delay: 0,5 sec
li a0, 500000    # περίπου 0.5 δευτερόλεπτο
jal delay
# ALL LEDS OFF
#GPIO_OUT_W1TC_REG = MASK_GYR → LOW στα GPIO2, GPIO3, GPIO8
li t0,GPIO_OUT_W1TC_REG
li t1,MASK_GYR
sw t1,0(t0)
# LED_RED ON
#GPIO_OUT_ W1TS_REG = MASK_RED → HIGH μόνο στο GPIO8
li t0,GPIO_OUT_W1TS_REG
li t1,MASK_RED
sw t1,0(t0)
# delay: 1 sec
li a0, 1000000
jal delay
# jump to read_mode
jal read_mode
night_mode:
# ALL LEDS OFF
#GPIO_OUT_W1TC_REG = MASK_GYR → LOW στα GPIO2, GPIO3, GPIO8
li t0,GPIO_OUT_W1TC_REG
li t1,MASK_GYR
sw t1,0(t0)
# LED_YELLOW ON
#GPIO_OUT_ W1TS_REG = MASK_YELLOW → HIGH μόνο στο GPIO3
li t0,GPIO_OUT_W1TS_REG
li t1,MASK_YELLOW
sw t1,0(t0)
# delay: 0,5 sec
li a0, 500000    # περίπου 0.5 δευτερόλεπτο
jal delay
# ALL LEDS OFF
#GPIO_OUT_W1TC_REG = MASK_GYR → LOW στα GPIO2, GPIO3, GPIO8
li t0,GPIO_OUT_W1TC_REG
li t1,MASK_GYR
sw t1,0(t0)
# delay: 0,5 sec

jal delay
# jump to read_mode
li a0, 500000    # περίπου 0.5 δευτερόλεπτο
jal delay
# delay routine
delay:
mv t1,a0
beq t1, zero, delay_end

loop_start:

addi t1, t1, -1
bnez t1, loop_start

delay_end:

ret


# Επιστροφή στο κύριο πρόγραμμα