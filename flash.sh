#! /bin/bash

# arm-none-eabi-as blink.s -o blink.o
# arm-none-eabi-ld -T linker.ld blink.o -o blink.elf
# # arm-none-eabi-objcopy -O binary blink.elf blink.bin
# elf2uf2-rs blink.elf
# sudo mount /dev/sdb1 ~/sd
# sudo cp blink.uf2 ~/sd
# sudo umount ~/sd

arm-none-eabi-as -mcpu=cortex-m0plus -mthumb blink.s -o blink.o
arm-none-eabi-ld -T linker.ld blink.o -o blink.elf
elf2uf2-rs blink.elf
sudo mount /dev/sdb1 ~/sd
sudo cp blink.uf2 ~/sd
sudo umount ~/sd