/*
 * main.c - Chuong trinh thu bargraph_ip tren MicroBlaze (Arty A7-35T)
 *
 * Thanh ghi cua IP:
 *   0x00 VALUE : bit[7:0] = gia tri 0..255 can hien thi
 *   0x04 CTRL  : bit0 = BLANK (1 = tat het LED)
 */
#include "xparameters.h"
#include "xil_io.h"
#include "xil_types.h"

/* Ten macro dia chi co the khac nhau tuy phien ban Vivado/Vitis.
 * Mo xparameters.h, tim chu "BARGRAPH" de xem ten dung. */
#if defined(XPAR_BARGRAPH_IP_0_S00_AXI_BASEADDR)
  #define BAR_BASE  XPAR_BARGRAPH_IP_0_S00_AXI_BASEADDR
#elif defined(XPAR_BARGRAPH_IP_0_BASEADDR)
  #define BAR_BASE  XPAR_BARGRAPH_IP_0_BASEADDR
#else
  #error "Khong tim thay base address cua bargraph_ip trong xparameters.h"
#endif

#define REG_VALUE   0x00
#define REG_CTRL    0x04
#define CTRL_BLANK  0x01

#define DELAY_HOLD  3000000u   /* thoi gian giu moi muc (chinh neu thay qua nhanh/cham) */
#define DELAY_STEP  15000u     /* toc do quet muot (chinh tuong tu)                     */

static void bar_set(u8 value)   { Xil_Out32(BAR_BASE + REG_VALUE, value); }
static void bar_blank(int on)   { Xil_Out32(BAR_BASE + REG_CTRL, on ? CTRL_BLANK : 0); }

static void delay(volatile u32 n) { while (n--) { } }

/* Bien de xem bang debugger: 1 = ghi/doc thanh ghi dung */
volatile int g_bus_ok = 0;

int main(void)
{
    static const u8 test_vals[] = { 0, 8, 16, 24, 32, 48, 64, 100,
                                    128, 160, 200, 255 };
    int i;
    int v;

    bar_blank(0);

    /* --- Test 1: ghi roi doc lai thanh ghi de kiem tra duong bus AXI --- */
    bar_set(0xA5);
    g_bus_ok = ((Xil_In32(BAR_BASE + REG_VALUE) & 0xFF) == 0xA5);
    bar_set(0);

    /* --- Test 2: cac muc co dinh --- */
    for (i = 0; i < (int)(sizeof(test_vals) / sizeof(test_vals[0])); i++) {
        bar_set(test_vals[i]);
        delay(DELAY_HOLD);
    }

    /* --- Test 3: tat/bat LED bang CTRL.BLANK --- */
    bar_set(255);
    for (i = 0; i < 3; i++) {
        bar_blank(1); delay(DELAY_HOLD / 2);
        bar_blank(0); delay(DELAY_HOLD / 2);
    }

    /* --- Test 4: quet muot 0 -> 255 -> 0 mai mai --- */
    while (1) {
        for (v = 0; v <= 255; v++)  { bar_set((u8)v); delay(DELAY_STEP); }
        for (v = 255; v >= 0; v--)  { bar_set((u8)v); delay(DELAY_STEP); }
    }

    return 0;
}
