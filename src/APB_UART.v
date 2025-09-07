module APB#(parameter input_bits=8 ,parameter TICK=16 ,parameter ADDR_WIDTH = 4)

    (
    input  wire                  PCLK,
    input  wire                  PRESETn,
    input  wire                  PSEL,
    input  wire                  PENABLE,
    input  wire                  PWRITE,
    input  wire [ADDR_WIDTH-1:0] PADDR,
    input  wire [31:0]           PWDATA,
    output wire [31:0]           PRDATA,
    output reg                   PREADY
    );

    wire rx_error;
	wire  tx_en;
	wire  rx_en;
	wire  [input_bits-1:0] tx_data_in;
	wire  tx_busy;
	wire  rx_busy;
	wire  tx_done;
	wire  rx_done; 
	wire  [input_bits-1:0] rx_data_out;
	wire  wr_en, re_en;
	wire  rstn_tx, rstn_rx;
	wire  [31:0] BAUDIV;

	assign wr_en = PSEL && PENABLE && PWRITE;
	assign re_en = PSEL && PENABLE && !PWRITE;
	
	always @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn) begin
            PREADY <= 1'b0;
        end else begin
            // Assert high for 1 cycle when read or write happens
            if (wr_en || re_en)
                PREADY <= 1'b1;
            else
                PREADY <= 1'b0;
        end
    end


	uart_regs #(.input_bits(input_bits))
	    part0(.clk(PCLK), .PRESETn(PRESETn), .write_enable(wr_en), .read_enable(re_en), .addr(PADDR),
		.wdata(PWDATA), .rdata(PRDATA), .rx_busy(rx_busy), .tx_busy(tx_busy), .rx_done(rx_done),
		.tx_done(tx_done), .rx_error(rx_error), .tx_en(tx_en), .rx_en(rx_en), .tx_rst(rstn_tx), .rx_rst(rstn_rx), .rx_data(rx_data_out),
		.tx_data(tx_data_in), .BAUDIV(BAUDIV));

	wire tick, tx;
	baud_generator part1(PCLK , PRESETn, BAUDIV, tick);

	uart_tx #(.input_bits(input_bits), .TICK(TICK)) 
	part2(.clk(PCLK), .rst(rstn_tx), .tx_en(tx_en), .baund_gen(BAUDIV), .tx_in(tx_data_in), .arst_n(PRESETn),
	 .tick(tick), .tx(tx), .tx_busy(tx_busy), .tx_done(tx_done));

	uart_rx #(.input_bits(input_bits), .TICK(TICK)) 
	part3(.clk(PCLK), .rst(rstn_rx), .rx(tx), .en(rx_en), .baund_gen(BAUDIV), .tick(tick), .rx_busy(rx_busy), .arst_n(PRESETn),
	  .rx_out(rx_data_out), .rx_done(rx_done), .rx_err(rx_error));


endmodule



module uart_regs #(parameter input_bits=8)
(
    input          clk,
    input          PRESETn,
    input          write_enable,
    input          read_enable,
    input          [3:0]  addr,    
    input          [31:0] wdata,
    output reg     [31:0] rdata,

    // control register outputs
    output    tx_en,
    output    rx_en,
    output    tx_rst,
    output    rx_rst,

    // status register inputs
    input     rx_busy,
    input     tx_busy,
    input     rx_done,
    input     tx_done,
    input     rx_error,

    input     [input_bits-1:0] rx_data,
    output    [input_bits-1:0] tx_data,
    output reg  [31:0] BAUDIV    

);
    reg  [31:0] TX_DATA;
    reg  [31:0] RX_DATA;
    reg  [31:0] STATS_REG;
    reg  [31:0] CTRL_REG;

    // Write operation
    always @(posedge clk or negedge PRESETn) begin
        if (!PRESETn) begin
            CTRL_REG <= 32'b0;
            TX_DATA  <= 32'b0;
            BAUDIV     <= 32'd10; // default baud divider
        end else if (write_enable) begin
            case (addr)
                4'h0: CTRL_REG <= wdata;   
                4'h2: TX_DATA  <= wdata;
                4'h4: BAUDIV   <= wdata;  
                default: ; 
            endcase
        end
    end

    // Update status register (read-only)
    always @(*) begin
        STATS_REG = {27'b0, rx_error, tx_done, rx_done, tx_busy, rx_busy};
        RX_DATA = {24'b0 , rx_data};
    end

    // Read operation
    always @(*) begin
        if (read_enable) begin
            case (addr)
                4'h0:    rdata = CTRL_REG;
                4'h1:    rdata = STATS_REG;
                4'h2:    rdata = TX_DATA;
                4'h3:    rdata = RX_DATA;
                4'h4:    rdata = BAUDIV  ;
                default: rdata = 32'b0;
            endcase
        end else begin
            rdata = 32'b0;
        end
    end

    // Assign control register bits
    assign tx_en  = CTRL_REG[0];
    assign rx_en  = CTRL_REG[1];
    assign tx_rst = CTRL_REG[2];
    assign rx_rst = CTRL_REG[3];
    assign tx_data = TX_DATA[input_bits-1:0] ;

endmodule