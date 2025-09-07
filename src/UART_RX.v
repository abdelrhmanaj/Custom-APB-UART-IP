module uart_rx#(parameter input_bits=8 ,parameter TICK=16) (
    input  wire       clk,  
    input  wire       en,
    input  wire       rx,
    input  wire       tick,	 
	 input  wire       rst,   
	 input  wire       arst_n,
	 input [31:0]      baund_gen,
	 
    output reg        [input_bits-1:0] rx_out,  // received data
    output reg        rx_done, // end on transaction
    output reg        rx_busy, // transaction is in process
    output reg        rx_err   // error while receiving data
);

   reg [2:0] current_state, next_state;
	reg [3:0] bit_count;
	reg [3:0] tick_count;
	reg [input_bits-1:0] rx_reg;



   //baud_generator RX_bg( clk,arst_n, baund_gen, tick);


    // states of state machine
   localparam  IDLE  = 3'd0,
               START = 3'd1,
               DATA  = 3'd2,
               STOP  = 3'd3,
               DONE  = 3'd4,
               ERROR = 3'd5;
					
	always @(posedge clk or negedge arst_n or posedge rst) 
	begin
		if (rst || !arst_n) 
		begin
			current_state <= IDLE;	
			bit_count =0 ;
			tick_count =0 ;
			rx_reg <=0;
			rx_busy =0;
			rx_done=0;
			rx_err =0;	
		end				
    else current_state = next_state;			
	end
	
  always @(*)
	 begin

	  case(current_state)
	  	IDLE : 
		begin 
		  if(~rx && en) 
	  			next_state = START; 
	  			rx_done=0; 
	  			bit_count=0;
	  			rx_reg=0;
	  			rx_err=0;

	  	end

	  	START : 
		    begin 
	  			  if(!en) next_state=IDLE;
	  			  else 
				   if(tick)
	  			    begin
	  				  if(tick_count==7)
	  					begin
	  					  tick_count=0;
	  					  next_state=DATA;
	  					end
	  				  else 
	  					tick_count=tick_count+1;
	  				end
	    		end


	    DATA : begin 
	    	  	 if(!en) next_state=IDLE;
	  		     else if(tick)
	  			   begin 
	  			     rx_busy=1;
	  			     if(tick_count==TICK-1)
	  				   begin
	  				     tick_count =0;	 
	  				     rx_reg = {rx, rx_reg[input_bits-1:1]};
	  					   if(bit_count==input_bits-1)
	  					     begin
	  						   next_state=STOP;
	  						   
	  						 end
	  					   else 
	  						 bit_count=bit_count+1;
	  					end
	  				 else tick_count=tick_count+1;
	    		   end
	    	  end


	    STOP : begin 
	              if(!en) next_state=IDLE;
	  			  else if(tick)
	  			    begin	  			      
	  				      if(tick_count==TICK-1)
	  				     	begin
	  				     	  if(rx)begin
							  
	  						   bit_count=0;
							  next_state=DONE;
							  end
	  					     else 
							  begin 

							  next_state=ERROR;
							  end
	  					    end
	  				      else 
	  					   tick_count=tick_count+1;
	  				end
	    		end
       DONE: begin
		        rx_done=1;
		        rx_out=rx_reg;
				  rx_busy=0;
				  rx_err=0;
	  			  next_state=IDLE;
				 end
		 ERROR: begin
		         rx_err=1;
					rx_done=0;
					next_state=IDLE;
				end

	    default : next_state= IDLE;
	    endcase

	  end

endmodule
	

		
module baud_generator(
	input clk, rst_n,
	input [31:0] baud,
	output reg tick);

	reg [9:0] counter;

	always @(posedge clk or negedge rst_n) 
	  begin
		if (!rst_n) 
		  begin 
			counter <= 0;
			tick <=0 ;
		  end

		else if(counter==baud)
		  begin
			counter <= 0;
			tick <=    1;
		  end

		else 
		  begin
			tick <=0 ;
			counter <= counter+1;
		  end
	  end

endmodule
