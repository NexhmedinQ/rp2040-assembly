ENTRY(_start)

MEMORY
{
    FLASH (rx) : ORIGIN = 0x10000000, LENGTH = 2048K
    RAM   (rwx): ORIGIN = 0x20000000, LENGTH = 264K
}

SECTIONS
{
    .boot2 0x10000000 :
    {
        KEEP(*(.boot2))
    } > FLASH
    
    .text 0x10000100 :
    {
        LONG(_stack_top)
        LONG(_start + 1)
        *(.text*)
    } > FLASH
}

_stack_top = ORIGIN(RAM) + LENGTH(RAM);