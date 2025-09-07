module uart_tx #(parameter input_bits=8 ,parameter TICK=16)
(
	input clk, rst, tick, tx_en, arst_n,
	input [input_bits-1:0] tx_in, 
	input [31:0] baund_gen,
	output reg tx, tx_done,tx_busy);
		
	reg [1:0] current_state, next_state;
	reg [3:0] bit_count;
	reg [$clog2(TICK)-1:0] tick_count;

	//baud_generator TX_bg( clk, arst_n, baund_gen, tick);

	localparam IDLE=0;
	localparam START=1;
	localparam DATA=2;
	localparam STOP=3;

	always @(posedge clk or negedge arst_n or posedge rst) begin
		if (rst || !arst_n) begin
			current_state <= IDLE;	
			bit_count <=0 ;
			tick_count <=0 ;
			tx<=1;
			tx_busy<=0;	
			tx_done<=0;
		end

		else current_state <=next_state;			
	end


	always @(*)
	  begin

	  	case(current_state)
	  	IDLE : begin
	  			 bit_count=0;
	  			 tx_done=0;
	  			 tx =1;
	  			 tick_count=0;
	  	         if(tx_en) next_state = START;
	  	        end

	  	START : begin 
	  			  if(!tx_en) next_state = IDLE;
	  			  else if(tick)
	  			    begin
	  			      tx =0;
	  				  if(tick_count==15)
	  					begin
	  					  tick_count=0;
	  					  next_state=DATA;
	  					end
	  				  else tick_count=tick_count+1;
	  				end
	    		end


	    DATA : begin
	    		 if(!tx_en) next_state = IDLE;
	    		 tx= tx_in[bit_count];
	  		     if(tick)
	  			   begin 
	  			     tx_busy=1;
	  			     if(tick_count==TICK-1)
	  				   begin
	  				     tick_count =0;	 
	  					 if(bit_count==input_bits-1)
	  					   begin
	  				         next_state=STOP;
	  				         tx_done=1;
	  				       end
	  					 else 
	  					   bit_count=bit_count+1;
	  				   end

	  				 else tick_count=tick_count+1;
	    		   end
	    	  end


	    STOP : begin 
	    		  if(!tx_en) next_state = IDLE;
	  			  else if(tick)
	  			    begin
	  			      tx=1; 
	  				  if(tick_count==TICK-1)
	  					begin
	  					  next_state=IDLE;
	  					  tx_busy=0;
	  					end
	  				  else 
	  					tick_count=tick_count+1;
	  				end
	    		end

	    default : next_state= IDLE;
	    endcase

	  end

endmodule


//module baud_generator(
//	input clk, rst_n,
//	input [31:0] baud,
//	output reg tick);
//
//	reg [9:0] counter;
//
//	always @(posedge clk or negedge rst_n) 
//	  begin
//		if (!rst_n) 
//		  begin 
//			counter <= 0;
//			tick <=0 ;
//		  end
//
//		else if(counter==baud)
//		  begin
//			counter <= 0;
//			tick <=    1;
//		  end
//
//		else 
//		  begin
//			tick <=0 ;
//			counter <= counter+1;
//		  end
//	  end
//
//endmodule



