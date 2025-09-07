`timescale 1ns/1ps

module tb_APB_UART;

    parameter input_bits = 8;
    parameter TICK = 16;
    parameter ADDR_WIDTH = 4;
    parameter CLK_PERIOD = 10;

    // APB signals
    reg PCLK, PRESETn, PSEL, PENABLE, PWRITE;
    reg [ADDR_WIDTH-1:0] PADDR;
    reg [31:0] PWDATA ;
    wire [31:0] PRDATA;
    wire PREADY;

    // Instantiate DUT
    APB#(.input_bits(input_bits), .TICK(TICK), .ADDR_WIDTH(ADDR_WIDTH)) dut (
        .PCLK(PCLK),
        .PRESETn(PRESETn),
        .PSEL(PSEL),
        .PENABLE(PENABLE),
        .PWRITE(PWRITE),
        .PADDR(PADDR),
        .PWDATA(PWDATA),
        .PRDATA(PRDATA),
        .PREADY(PREADY)
    );

    // Clock generation
    always #(CLK_PERIOD/2) PCLK = ~PCLK;

    // APB write task
    task apb_write(input [ADDR_WIDTH-1:0] addr, input [31:0] data);
    begin
        @(negedge PCLK);
        PSEL    = 1;
        PENABLE = 1;
        PWRITE  = 1;
        PADDR   = addr;
        PWDATA  = data;
        @(negedge PCLK);

    end
    endtask

    // APB read task
    task apb_read(input [ADDR_WIDTH-1:0] addr, output [31:0] data);
    begin
        @(negedge PCLK);
        PSEL    = 1;
        PENABLE = 1;
        PWRITE  = 0;
        PADDR   = addr;
        @(negedge PCLK);
        data = PRDATA;
        PSEL    = 0;
        PENABLE = 0;
    end
    endtask

    // Self-checking procedure
    task send_and_check(input [input_bits-1:0] tx_val);
        reg [31:0] rdata;
    begin
        $display("\n=== Sending 0x%0h ===", tx_val);

        // Enable TX and RX (CTRL_REG[0]=tx_en, [1]=rx_en)
        apb_write(4'h0, 32'b0011); 

        // Load TX data
        apb_write(4'h2, {24'b0, tx_val});   


        // Wait until RX done
        wait(dut.rx_done);

        // Read RX data
        apb_read(4'h3, rdata);

        if (rdata[input_bits-1:0] === tx_val)
            $display(" PASS: TX=0x%0h RX=0x%0h", tx_val, rdata[input_bits-1:0]);
        else
            $display(" FAIL: TX=0x%0h RX=0x%0h", tx_val, rdata[input_bits-1:0]);
    end
    endtask

    // Main test
    initial begin
        // Init
        PCLK = 0;
        PRESETn = 0;
        PSEL = 0;
        PENABLE = 0;
        PWRITE = 0;
        PADDR = 0;
        PWDATA = 0;

        // Reset
        #(CLK_PERIOD*5);
        PRESETn = 1;

        // Run tests
		  send_and_check(8'h00);
        #(CLK_PERIOD*50);
		  send_and_check(8'hCC);
        #(CLK_PERIOD*50);
		  send_and_check(8'h0F);
        #(CLK_PERIOD*50);
        send_and_check(8'h5C);
        #(CLK_PERIOD*50);
        send_and_check(8'h3D);
        #(CLK_PERIOD*50);
        send_and_check(8'hFF);
        #(CLK_PERIOD*50);

        $display("\n test completed.");
        $stop;
    end

endmodule
