`timescale 1ns / 1ps

module tb_bargraph_core;

    localparam integer N_LEDS   = 8;
    localparam integer CLK_HZ   = 64000;   
    localparam integer PWM_HZ   = 1000;
    localparam integer STEP     = 256 / N_LEDS;             
    localparam integer TICK_DIV = CLK_HZ / (PWM_HZ * STEP);  
    localparam integer PERIOD   = STEP * TICK_DIV;         

    reg               clk   = 1'b0;
    reg               rstn  = 1'b0;
    reg               blank = 1'b0;
    reg  [7:0]        value = 8'd0;
    wire [N_LEDS-1:0] leds;

    bargraph_core #(
        .N_LEDS(N_LEDS),
        .CLK_FREQ_HZ(CLK_HZ),
        .PWM_FREQ_HZ(PWM_HZ)
    ) dut (
        .clk(clk), .rstn(rstn), .blank(blank), .value(value), .leds(leds)
    );

    always #5 clk = ~clk;    

    integer errors = 0;
    integer cnt [0:N_LEDS-1];

   
    task check_value(input [7:0] val, input verbose);
        integer idx, rem, k, t, expected;
        begin
            value = val;
            repeat (3 * PERIOD) @(posedge clk);         
            for (k = 0; k < N_LEDS; k = k + 1) cnt[k] = 0;
            for (t = 0; t < PERIOD; t = t + 1) begin    
                @(posedge clk); #1;
                for (k = 0; k < N_LEDS; k = k + 1)
                    if (leds[k]) cnt[k] = cnt[k] + 1;
            end
            idx = val / STEP;
            rem = val % STEP;
            for (k = 0; k < N_LEDS; k = k + 1) begin
                if (k < idx)       expected = PERIOD;
                else if (k == idx) expected = rem * TICK_DIV;
                else               expected = 0;
                if (cnt[k] != expected) begin
                    errors = errors + 1;
                    $display("LOI: value=%0d LED%0d dem=%0d mong doi=%0d", val, k, cnt[k], expected);
                end
            end
            if (verbose) begin
                $write("value=%3d | idx=%0d rem=%2d | so clk sang / %0d clk:", val, idx, rem, PERIOD);
                for (k = 0; k < N_LEDS; k = k + 1) $write(" %3d", cnt[k]);
                $write("\n");
            end
        end
    endtask

    integer v;
    initial begin
        
        repeat (5) @(posedge clk);
        rstn = 1'b1;
        repeat (5) @(posedge clk);

        $display("=== TEST 1: quet toan bo gia tri 0..255 ===");
        for (v = 0; v < 256; v = v + 1)
            check_value(v[7:0], (v == 0 || v == 1 || v == 16 || v == 31 || v == 32 ||
                                 v == 33 || v == 100 || v == 128 || v == 200 || v == 255));

        $display("=== TEST 2: blank = 1 phai tat het LED ===");
        value = 8'd255;
        blank = 1'b1;
        repeat (4) @(posedge clk); #1;
        if (leds !== {N_LEDS{1'b0}}) begin
            errors = errors + 1;
            $display("LOI: blank=1 nhung leds = %b", leds);
        end
        blank = 1'b0;

        $display("=== TEST 3: reset giua chung ===");
        value = 8'd255;
        repeat (2 * PERIOD) @(posedge clk);
        rstn = 1'b0;
        repeat (2) @(posedge clk); #1;
        if (leds !== {N_LEDS{1'b0}}) begin
            errors = errors + 1;
            $display("LOI: dang reset nhung leds = %b", leds);
        end
        rstn = 1'b1;

        if (errors == 0) $display("*** PASS: tat ca kiem tra deu dung ***");
        else             $display("*** FAIL: %0d loi ***", errors);
        $finish;
    end

endmodule
