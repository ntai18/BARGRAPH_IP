`timescale 1ns / 1ps
//==============================================================================
// Top-level demo KHONG can CPU: tu dong quet gia tri 0 -> 255 -> 0 -> ...
// Dung de kiem tra bargraph_core + chan LED tren board Arty A7 truoc khi
// lam he thong MicroBlaze.
//==============================================================================
module bargraph_demo_top #(
    parameter integer CLK_FREQ_HZ = 100_000_000,
    parameter integer STEP_MS     = 10           
)(
    input  wire       clk_100mhz,
    input  wire       resetn,                    
    output wire [7:0] leds
);

    reg [1:0] rst_sync = 2'b00;
    always @(posedge clk_100mhz) rst_sync <= {rst_sync[0], resetn};
    wire rstn_s = rst_sync[1];

    
    localparam integer STEP_CLKS = (CLK_FREQ_HZ / 1000) * STEP_MS;
    reg [31:0] t_cnt;
    reg [7:0]  value;
    reg        dir;                               
    always @(posedge clk_100mhz) begin
        if (!rstn_s) begin
            t_cnt <= 32'd0;
            value <= 8'd0;
            dir   <= 1'b0;
        end else if (t_cnt >= STEP_CLKS - 1) begin
            t_cnt <= 32'd0;
            if (!dir) begin
                if (value == 8'd255) dir <= 1'b1;
                else                 value <= value + 1'b1;
            end else begin
                if (value == 8'd0)   dir <= 1'b0;
                else                 value <= value - 1'b1;
            end
        end else begin
            t_cnt <= t_cnt + 1'b1;
        end
    end

    bargraph_core #(
        .N_LEDS(8),
        .CLK_FREQ_HZ(CLK_FREQ_HZ),
        .PWM_FREQ_HZ(2000)
    ) u_bargraph (
        .clk(clk_100mhz),
        .rstn(rstn_s),
        .blank(1'b0),
        .value(value),
        .leds(leds)
    );

endmodule
