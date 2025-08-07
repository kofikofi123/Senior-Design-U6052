// Filename:    clock_divider.v
// Author:      Eric Li
// Date:        3/27/24
// Version:     2
// Description: This file contains a procedural model of a clock divider that produces a 
//					 1-clock pulse wide output every tenth of a second.

module clock_divider(clock, reset_n, enable, out);
   input        clock;     // System clock
   input        reset_n;   // Asynchronous active-low reset
   input        enable;    // Synchronous active-high count enable
   output       out;       // Output pulse.
	
	reg 	 [32:0] 	state;
	reg 				out;
	
	parameter REF_FREQ = 32'd66_666_667; // S25-29 MAX II reference clock frequency
	parameter DSR_FREQ = 32'd25_600; // Desired Frequency for model
	localparam COUNT = ((REF_FREQ / DSR_FREQ) - 1);
	
	always@(posedge clock, negedge reset_n) begin
		if (!reset_n)
			state <= 32'd0;
		else if (enable) begin
			if (state == COUNT) begin
				out <= 1;
				state <= 32'd0;
			end
			else begin
				out <= 0;
				state <= state + 32'd1;
			end
		end
	end
		
endmodule
	
	
