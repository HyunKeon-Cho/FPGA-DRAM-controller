//--------------------------------------------------------
// Peripheral driver functions
//--------------------------------------------------------

#include "EDK_CM.h"
#include "edk_driver.h"

//---------------------------------------------
// VGA driver function
//---------------------------------------------

//Draw a pixel to the image buffer
void vga_draw_pixel (int rgb, int img_y, int img_x)
{
    //100x120 resolution
    int addr;
    addr = img_y * 128 + img_x;
    *(&(VGA->IMG) + addr) = rgb;
}

//---------------------------------------------
// TIMER driver function
//---------------------------------------------
//Timer configuration
//Control register: [0]: timer enable, [1] mode (free-run or reload) [2]: prescaler
void timer_configure(int load_value, int prescale, int mode)
{
    int control;
    int prescale_bits;
    
    if (prescale == 16)
        prescale_bits = 0x01;    
    else
        prescale_bits = 0x00;    
        
    control = ((prescale_bits << 2)|(mode << 1));
		
    TIMER->INITVALUE = load_value;
    TIMER->CONTROL = control;
    TIMER->CLEAR = 1;
}

// timer enable
void timer_enable(void)
{

	TIMER->CONTROL = 0x3;

	
}

// timer disable
void timer_disable(void)
{
    TIMER->CONTROL = 0x2;


	
}

// clear interrupt request from timer
void timer_irq_clear(void)
{

	TIMER->CLEAR = 0x1;
	
}


//---------------------------------------------
// SEG driver function
//---------------------------------------------

void SEG_update(SEG_TypeDef indata) {
		SEG->HEX03 = indata.HEX03;
		SEG->HEX45 = indata.HEX45;
		SEG->HEX67 = indata.HEX67;
}

//---------------------------------------------
// SRAM driver function
//---------------------------------------------
int  SRAM_read(unsigned int addr, int * data) {
	if (addr >= SRAM_CAPACITY) return -1; 
	
	*data = *(int*)(SRAM + (addr * 4));
	return 0;
}

int SRAM_write(unsigned int addr, int data) {
	if (addr >= SRAM_CAPACITY) return -1; 
	
	*(int*)(SRAM + (addr * 4)) = data;
	return 0;
}