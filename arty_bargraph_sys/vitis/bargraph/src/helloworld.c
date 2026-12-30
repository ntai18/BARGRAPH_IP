/*
 * helloworld.c - Chuong trinh dieu khien va kiem thu IP bargraph_ip tren Arty A7-35T
 * Giao tiep AXI4-Lite + Giam sat qua AXI UARTLite (9600 bps, 8N1)
 */

#include "xparameters.h"
#include "xil_io.h"
#include "xil_types.h"
#include "xil_printf.h"

#if defined(XPAR_BARGRAPH_IP_0_S00_AXI_BASEADDR)
  #define BAR_BASE XPAR_BARGRAPH_IP_0_S00_AXI_BASEADDR
#elif defined(XPAR_BARGRAPH_IP_0_BASEADDR)
  #define BAR_BASE XPAR_BARGRAPH_IP_0_BASEADDR
#else
  #error "Khong tim thay base address cua bargraph_ip trong xparameters.h"
#endif

#define REG_VALUE   0x00
#define REG_CTRL    0x04
#define CTRL_BLANK  0x01

/* Cac tham so toc do va so lan chay (de dang chinh sua) */
#define DELAY_HOLD  8000000u   /* Thoi gian giu moi muc co dinh (~0.7 - 0.8 giay) */
#define DELAY_STEP  100000u    /* Toc do quet muot (~2 giay moi chieu tang/giam)  */
#define NUM_BLINKS  2          /* So lan thu tat/bat BLANK (1 hoac 2 lan)         */
#define NUM_CYCLES  2          /* So lan quet thanh LED (chay 2 lan roi dung han) */

static void bar_set(u8 value)     { Xil_Out32(BAR_BASE + REG_VALUE, value); }
static void bar_blank(int on)     { Xil_Out32(BAR_BASE + REG_CTRL, on ? CTRL_BLANK : 0); }
static void delay(volatile u32 n) { while (n--) { } }

int main(void)
{
    static const u8 test_vals[] = { 0, 8, 16, 24, 32, 48, 64, 100, 128, 160, 200, 255 };
    int i, v, cycle;

    bar_blank(0);
    bar_set(0);

    xil_printf("\r\n================================================\r\n");
    xil_printf("   DEMO IP BARGRAPH_IP TREN ARTY A7-35T\r\n");
    xil_printf("   Dia chi IP AXI: 0x%08X\r\n", (unsigned int)BAR_BASE);
    xil_printf("================================================\r\n\r\n");

    /* 1. Hien thi 12 muc gia tri co dinh */
    xil_printf("[1] Hien thi 12 muc gia tri co dinh:\r\n");
    for (i = 0; i < (int)(sizeof(test_vals) / sizeof(test_vals[0])); i++) {
        u8 val = test_vals[i];
        int idx = val / 32;
        int rem = val % 32;
        int duty_x10 = (rem * 1000) / 32;

        bar_set(val);
        xil_printf("  -> value = %3d | Sang han: %d LED | LED[%d] PWM = %2d/32 (%d.%d%%)\r\n",
                   val, idx, idx, rem, duty_x10 / 10, duty_x10 % 10);
        delay(DELAY_HOLD);
    }

    /* 2. Kiem tra tin hieu tat nhanh CTRL.BLANK (2 lan) */
    xil_printf("\r\n[2] Kiem tra tin hieu BLANK (%d lan):\r\n", NUM_BLINKS);
    bar_set(255);
    for (i = 1; i <= NUM_BLINKS; i++) {
        xil_printf("  Lan %d: BLANK = 1 (Tat het LED)\r\n", i);
        bar_blank(1);
        delay(DELAY_HOLD);

        xil_printf("  Lan %d: BLANK = 0 (Bat lai LED)\r\n", i);
        bar_blank(0);
        delay(DELAY_HOLD);
    }

    /* 3. Quet muot thanh LED 2 lan roi dung han */
    xil_printf("\r\n[3] Quet muot thanh LED 0 -> 255 -> 0 (%d lan):\r\n", NUM_CYCLES);
    for (cycle = 1; cycle <= NUM_CYCLES; cycle++) {
        for (v = 0; v <= 255; v++) { bar_set((u8)v); delay(DELAY_STEP); }
        for (v = 255; v >= 0; v--) { bar_set((u8)v); delay(DELAY_STEP); }
        xil_printf("  -> Hoan thanh lan quet %d / %d\r\n", cycle, NUM_CYCLES);
    }

    bar_set(0);
    xil_printf("\r\n=== DA HOAN THANH CHUONG TRINH DEMO ===\r\n");

    while (1) {
        /* Dung yen sau khi chay xong 2 lan. Bam nut RESET tren mach neu muon chay lai. */
    }

    return 0;
}
