`timescale 1ns / 1ps
//==============================================================================
// bargraph_core
// Doi gia tri 0..255 thanh thanh LED (thermometer code),
// LED o muc cuoi cung duoc dieu sang bang PWM de bieu dien phan le.
//
// Vi du N_LEDS = 8  ->  moi LED = 32 muc (256 / 8)
//   value = 100  ->  idx = 100 / 32 = 3 , rem = 100 % 32 = 4
//                    LED0, LED1, LED2 sang het
//                    LED3 sang PWM duty = 4/32 = 12.5 %
//                    LED4..LED7 tat
//==============================================================================
module bargraph_core #(
    parameter integer N_LEDS      = 8,            // so LED: 2,4,8,16,32,64,128
    parameter integer CLK_FREQ_HZ = 100_000_000,  // tan so clock cap vao
    parameter integer PWM_FREQ_HZ = 2_000         // tan so PWM (>= 200 Hz de khong nhap nhay)
)(
    input  wire              clk,
    input  wire              rstn,    // reset, tich cuc muc thap
    input  wire              blank,   // 1 = tat het LED
    input  wire [7:0]        value,   // gia tri vao 0..255
    output reg  [N_LEDS-1:0] leds     // 1 = LED sang
);

    // ---------------- hang so suy ra tu tham so ----------------
    localparam integer STEP      = 256 / N_LEDS;        // so muc cho moi LED
    localparam integer STEP_BITS = $clog2(STEP);        // so bit phan le
    localparam integer DIV_RAW   = CLK_FREQ_HZ / (PWM_FREQ_HZ * STEP);
    localparam integer TICK_DIV  = (DIV_RAW < 1) ? 1 : DIV_RAW;

    // ---------------- bo dem PWM ----------------
    // tick_cnt: chia tan tu clk xuong toc do "tick"
    // pwm_cnt : dem 0..STEP-1 moi tick -> 1 chu ky PWM = STEP tick
    reg [31:0]          tick_cnt;
    reg [STEP_BITS-1:0] pwm_cnt;

    always @(posedge clk) begin
        if (!rstn) begin
            tick_cnt <= 32'd0;
            pwm_cnt  <= {STEP_BITS{1'b0}};
        end else if (tick_cnt >= TICK_DIV - 1) begin
            tick_cnt <= 32'd0;
            pwm_cnt  <= pwm_cnt + 1'b1;     // tu quay ve 0 khi tran
        end else begin
            tick_cnt <= tick_cnt + 1'b1;
        end
    end

    // ---------------- tach value thanh phan nguyen / phan le ----------------
    wire [7:0]           idx     = value >> STEP_BITS;       // so LED sang het
    wire [STEP_BITS-1:0] rem     = value[STEP_BITS-1:0];     // phan le -> duty PWM
    wire                 pwm_out = (pwm_cnt < rem);          // duty = rem / STEP

    // ---------------- giai ma thermometer ----------------
    reg [N_LEDS-1:0] leds_next;
    integer i;
    always @(*) begin
        for (i = 0; i < N_LEDS; i = i + 1) begin
            if (i < idx)       leds_next[i] = 1'b1;      // LED thap hon muc hien tai: sang het
            else if (i == idx) leds_next[i] = pwm_out;   // LED o muc cuoi: PWM
            else               leds_next[i] = 1'b0;      // LED cao hon: tat
        end
    end

    // ---------------- thanh ghi dau ra (tranh glitch) ----------------
    always @(posedge clk) begin
        if (!rstn)      leds <= {N_LEDS{1'b0}};
        else if (blank) leds <= {N_LEDS{1'b0}};
        else            leds <= leds_next;
    end

endmodule
