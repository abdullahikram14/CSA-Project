ENTRY(_start)
SECTIONS {
    . = 0;
    .text : { KEEP(*(.text.init)) *(.text .text.*) }
    . = ALIGN(16);
    .data : { *(.rodata .rodata.* .srodata .srodata.*) *(.data .data.* .sdata .sdata.*) }
    .bss (NOLOAD) : { *(.bss .bss.* .sbss .sbss.* COMMON) }
    ASSERT(. < 3584, "kernel image overlaps reserved stack")
}
