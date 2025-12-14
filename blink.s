.syntax unified
.cpu cortex-m0plus
.thumb

.section .boot2, "a"
.incbin "boot2.bin"

.equ clocks_base, 0x40008000
.equ reset_rw, 0x4000c000
.equ reset_clr, 0x4000f000
.equ gpio_rw, 0x40014000
.equ xosc_base, 0x40024000
.equ xosc_set, 0x40026000 @ 0x2000 offset for atomic writes?? 
.equ sio_base, 0xd0000000

.equ STARTUP_DELAY, 47       @ Approx 1ms for 12MHz crystal
.equ CTRL_ENABLE, 0xFAB      @ Magic value to enable 
.equ CTRL_RANGE, 0xAA0       @ Magic value for 1-15MHz

.global _start
.section .text

_start:
    ldr r0, =xosc_base
    // 2. Set the Startup Delay (Offset 0x0C)
    movs r1, #STARTUP_DELAY
    str r1, [r0, #0x0C]      @ Write 47 to XOSC_STARTUP
    // 3. Construct the Control Value (ENABLE + FREQ_RANGE)
    // We need to write 0xFABAA0 to offset 0x00.    
    ldr r1, =CTRL_ENABLE     @ Load 0xFAB (4011)
    lsls r1, r1, #12         @ Shift left by 12 -> 0xFAB000
    ldr r2, =CTRL_RANGE
    orrs r1, r2              @ Combine: 0xFAB000 | 0xAA0 = 0xFABAA0
    // 4. Write to CTRL Register (Offset 0x00)
    str r1, [r0, #0x00]      @ Write 0xFABAA0 to XOSC_CTRL
xosc_startup:
    ldr r1, [r0, #0x04]
    lsls r1, r1, #31
    beq xosc_startup
    
    ldr r0, =clocks_base
    movs r2, #2
    str r0, [r2, #48] @ set the CLK_REF_CTRL to xosc
    movs r2, #0
    str r0, [r2, #60] @ set the CLK_SYS_CTRL register

    ldr r0, =reset_clr
    movs r1, #32 @ 1 shifted over 5 bits (for IO_BANK0)
    str r1, [r0] @ bring it out of reset
    ldr r0, =reset_rw
gpio_wait:
    ldr r2, [r0, #8]
    tst r2, r1
    beq gpio_wait

    ldr r0, =gpio_rw
    @ gpio pin 25 is at offset 0xcc which is 204 in decimal and the ldr has a max of 128
    adds r0, #128
    movs r1, #5 @ SIO function
    // 204 - 128 = 76
    str r1, [r0, #76] @ GPIO 25 control

    ldr r0, =sio_base
    movs r1, #1
    lsls r1, #25 @ gpio pin 25
    str r1, [r0, #36] @ set the GPIO_OE_SET
loop:
    bl led_on
    bl del
    bl led_off
    bl del
    b loop

led_on:
    ldr r0, =sio_base
    movs r1, #1
    lsls r1, #25 @ gpio pin 25
    str r1, [r0, #20] @ set the GPIO_OUT_SET to high
    bx lr

led_off:
    ldr r0, =sio_base
    movs r1, #1
    lsls r1, #25 @ gpio pin 25
    str r1, [r0, #24] @ set the GPIO_OUT_CLR to 1
    bx lr

del:
    movs r1, #1
    lsls r1, r1, #20
del_w:
    subs r1, #1
    bne del_w

    bx lr

   # movs r0, r0
