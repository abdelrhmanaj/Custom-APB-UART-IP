`timescale 1ns/1ps

module tb_uart_rx();
    parameter input_bits = 8;
    parameter TICK = 16;
    parameter CLK_PERIOD = 10; // 100 MHz clock
    parameter REAL_BIT_PERIOD = 4 * CLK_PERIOD * TICK ; 
    parameter REAL_BIT_PERIOD_first = 4 * CLK_PERIOD * 8;

    reg  [31:0] baund_gen;
    reg  arst_n;
    reg  clk, rst, rx, en;
    wire tick; 
    wire  rx_busy, rx_done, rx_err;
    wire [input_bits-1:0] rx_out;
    
   
    uart_rx #(.input_bits(input_bits), .TICK(TICK)) dut (
        .baund_gen(baund_gen),
        .arst_n(arst_n),
        .clk(clk),
        .rst(rst),
        .tick(tick), 
        .rx(rx),
        .en(en),
        .rx_busy(rx_busy),
        .rx_done(rx_done),
        .rx_err(rx_err),
        .rx_out(rx_out)
    );
    
    // Clock generation
    always #(CLK_PERIOD/2) clk = ~clk;
    
    // Test task to send one byte
    task send_byte;
        input [input_bits-1:0] data;
        integer i;
        begin
            rx = 1'b0;         // Start bit
            #(REAL_BIT_PERIOD_first);
            
            for (i = 0; i < input_bits; i = i + 1) begin
                rx = data[i];   
                #(REAL_BIT_PERIOD);
            end
            
            rx = 1'b1;         // Stop bit
            #(REAL_BIT_PERIOD);
        end
    endtask 
    

    initial begin
        clk = 0;
        rst = 1;
        rx = 1;                
        en = 0;
        baund_gen=3;
        arst_n=0;
        
        #(CLK_PERIOD * 2);
        rst = 0;
        en = 1;
        arst_n=1;
        
       #100;
        
        // Test 1: Normal transmission
        $display("Starting Test 1: Normal transmission of 0xA5");
        send_byte(8'hA5);

        @(negedge clk);
        if (rx_out === 8'hA5)
            $display("TEST 1 PASS");
        else begin
            $display("TEST 1 FAIL: Expected 0xA5, Got %h", rx_out);
            $stop;
            end

        
        // Test 2: Framing error (missing stop bit)
        $display("Starting Test 2: Framing error test");
        rx = 1'b0;              
        #(REAL_BIT_PERIOD_first);
        rx = 1'b1;              
        #(REAL_BIT_PERIOD*8);
        rx = 1'b0;   
        #REAL_BIT_PERIOD;

        @(negedge clk);            
        // Don't hold the stop bit, causing a framing error
        wait(rx_err);
        @(negedge clk);
        // Check error
        if (rx_err)
            $display("TEST 2 PASS: Framing error detected");
        else
            $display("TEST 2 FAIL: Expected framing error");

        rx=1;
        en=0;
        #100;
        en=1;
        #100;
        
 

        // Test 3: Another normal transmission
        $display("Starting Test 3: Normal transmission of 0x3C");
        send_byte(8'h11);
       
        // Check results
        @(negedge clk);
        if (rx_out === 8'h11)
            $display("TEST 3 PASS ");
        else begin
            $display("TEST 3 FAIL: Expected 0x3C, Got %h", rx_out);
            end
        
        $display("All tests completed.");
        $stop;
    end

   
    
endmodule