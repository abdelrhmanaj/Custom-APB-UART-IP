`timescale 1ns/1ps

module tb_uart_tx;

    parameter input_bits = 8;
    parameter TICK = 16;
    parameter CLK_PERIOD = 10;  // 100 MHz clock
    parameter REAL_BIT_PERIOD = 4 * CLK_PERIOD * TICK ; 

    reg arst_n;
    reg [31:0] baund_gen;
    reg [3:0]error_count;
    reg clk, rst;
    reg tx_en;
    reg [input_bits-1:0] tx_in;
    wire tx, tx_done, tx_busy;
    wire tick;

    // Instantiate DUT
    uart_tx #(.input_bits(input_bits), .TICK(TICK)) dut (
        .clk(clk),
        .baund_gen(baund_gen),
        .arst_n(arst_n),
        .rst(rst),
        .tick(tick),
        .tx_en(tx_en),
        .tx_in(tx_in),
        .tx(tx),
        .tx_done(tx_done),
        .tx_busy(tx_busy)
    );


    // Clock generation
    always #(CLK_PERIOD/2) clk = ~clk;

    // Task to send and check one byte
    task send_and_check;
        input [input_bits-1:0] data;
        integer i;
        reg [input_bits:0] expected_bits; // +1 for stop bit
        begin
            expected_bits = {1'b1, data, 1'b0};

            tx_in = data;
            tx_en = 1;

            $display("[%0t] Starting transmission of 0x%0h", $time, data);

            for (i = 0; i < input_bits+2; i = i + 1) begin
                @(negedge clk);
                #(REAL_BIT_PERIOD-10);
                if (tx != expected_bits[i]) begin
                    error_count=error_count+1;
                    $display(" ERROR at bit[%0d] Expected=%b, Got=%b",
                              i,  expected_bits[i], tx);
                    end
                else
                    $display(" Bit[%0d] correct at T=%0t: %b",
                              i, $time, tx);
            end

            
            if(error_count==0) $display(" PASS : TEST");
            else $display(" FAIL : TEST");
            wait(tx_done);
            $display("[%0t] Transmission of 0x%0h completed, tx_done=%b", $time, data, tx_done);
        end
    endtask

    // Main stimulus
    initial begin
        error_count=0;
        clk = 0;
        rst = 1;
        tx_en = 0;
        tx_in = 0;
        arst_n=0;
        baund_gen=3;

        // Reset
        #(CLK_PERIOD*5);
        rst = 0;
        arst_n=1;

        // Test 1: Send 0xA5
        send_and_check(8'hA5);

        tx_en=0;
        #(CLK_PERIOD*5);
        tx_en=1;

        // Test 2: Send 0x3C
        send_and_check(8'h3C);

        // Finish
        #(CLK_PERIOD*50);
        $display("All tests completed.");
        $stop;
    end

endmodule
