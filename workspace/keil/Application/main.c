#include "EDK_CM.h"
#include "edk_driver.h"
#include "core_cm0.h"			// CMSIS header
#include <stdlib.h>

//---------------------------------------------
// Define
//---------------------------------------------
#define RAND_N	 (1U << 20)

//---------------------------------------------
// value
//---------------------------------------------
SEG_TypeDef seg_seq = {
	.HEX03 = 0x0000,
	.HEX45 = 0x00,
	.HEX67 = 0xE0
};

SEG_TypeDef seg_rand = {
	.HEX03 = 0x0000,
	.HEX45 = 0x00,
	.HEX67 = 0xA0
};

// loop
volatile int i=0;

// buf
volatile int temp;
volatile int temp0;

// display state
int is_seq = 0;

//---------------------------------------------
// tb
//---------------------------------------------
void tb_SRAM_sequential() {
	int send = 0;
	int fail = 0;
	
	for (i=0; i<SRAM_CAPACITY; i++) {
		SRAM_write(i, i);
		seg_seq.HEX03++;
	}
	
	for (i=0; i<SRAM_CAPACITY; i++) {
		SRAM_read(i, (int*)&temp);
		
		if(i != temp) seg_seq.HEX45++;
	}
	seg_seq.HEX67 = 0xEA;
}

void tb_SRAM_random() {
	int send = 0;
	int fail = 0;
	
	for (i=0; i<RAND_N; i++) {
		temp = rand() % SRAM_CAPACITY;
		SRAM_write((unsigned int)temp, temp);
		
		seg_rand.HEX03++;
	}
	
	for (i=0; i<RAND_N; i++) {
		temp = rand() % SRAM_CAPACITY;
		SRAM_read(temp, (int*)&temp0);
		
		if(temp != temp0) seg_seq.HEX45++;
	}
	seg_rand.HEX67 = 0xAA;
}

//---------------------------------------------
// main
//---------------------------------------------
int main(void)
{
	// init
	srand(999); 
	
	NVIC_SetPriority(Timer_IRQn, 0x00);
	NVIC_EnableIRQ(Timer_IRQn);
	timer_configure(50000000, 1, 1);
	timer_enable();
	
	// run tb
	tb_SRAM_sequential();
	tb_SRAM_random();
	
	while(1) {}
}

//---------------------------------------------
// interrupt
//---------------------------------------------
void TIMER_ISR()
{
	timer_irq_clear();
	
	if (is_seq) {
		SEG_update(seg_rand);
		is_seq = 0;
	}
	else {
		SEG_update(seg_seq);
		is_seq = 1;
	}
}
