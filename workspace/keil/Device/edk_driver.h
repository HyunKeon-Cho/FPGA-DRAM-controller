#ifndef  __EDK_DRIVER_H__
#define  __EDK_DRIVER_H__

//--------------------------------------------------------
// Peripheral driver header file
//--------------------------------------------------------
#include <stdint.h>
#include "core_cm0.h"           // Cortex-M3 processor and core peripherals

//--------------------------------------------------------
//           Peripheral memory map    
//--------------------------------------------------------

#define AHB_VGA_BASE        0x50000000
#define AHB_SRAM_BASE   		0x51000000
#define AHB_SEG_BASE        0x52000000
#define AHB_TIMER_BASE      0x53000000

//--------------------------------------------------------
//           Peripheral type define    
//--------------------------------------------------------
// Timer define
typedef struct {
    volatile unsigned int INITVALUE;        
    volatile unsigned int CURVALUE;         
    volatile unsigned int CONTROL;       
    volatile unsigned int CLEAR;        
} TIMER_TypeDef;

// SRAM
#define SRAM_CAPACITY (1U<<19)

// SEG define 
typedef struct
{
    volatile unsigned int HEX03;  
    volatile unsigned int HEX45;  
    volatile unsigned int HEX67;   
} SEG_TypeDef;

// VGA define 
typedef struct
{
    volatile unsigned int CONSOLE;        
    volatile unsigned int IMG; 
} VGA_TypeDef;


//--------------------------------------------------------
// Peripheral instances define
//--------------------------------------------------------

#define SRAM         AHB_SRAM_BASE 
#define SEG         ((SEG_TypeDef *)       AHB_SEG_BASE  )
#define VGA         ((VGA_TypeDef *)       AHB_VGA_BASE   )
#define TIMER ((TIMER_TypeDef *)      AHB_TIMER_BASE )


//--------------------------------------------------------
// Peripheral driver functions
//--------------------------------------------------------

void SEG_update(SEG_TypeDef indata);

int  SRAM_read(unsigned int addr, int * data);
int SRAM_write(unsigned int addr, int data);

void vga_draw_pixel(int rgb, int img_y, int img_x);									// Draw a pixel

void timer_configure(int load_value, int prescale, int mode);		// Configure TIMER
void timer_enable(void);       																	// Enable TIMER
void timer_disable(void);       																// Disable TIMER
void timer_irq_clear(void);     																// Clear TIMER IRQ
#endif