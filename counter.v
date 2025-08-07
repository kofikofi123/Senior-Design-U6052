////////////////////////////////////////////////////////////////////////////////
// Filename:    counter.v
// Author:      Kofi Ofosu-Tuffour
// Date:        28 November 2024
// Version:     1
// Description: Behavioral model of a counter hardware. Counter only
//				counts when the count signal is asserted.
//				Synchronous active-low reseting through reset_n.
////////////////////////////////////////////////////////////////////////////////

module counter(clk, reset_n, clear, count, out);
	parameter 	N = 8;
	localparam	ONE = {{N-1{1'b0}}, 1'b1};
	input clk, reset_n, count, clear;

	output [(N-1):0] out;

	reg [(N-1):0] out;


	always @(posedge clk or negedge reset_n) begin
		if (~reset_n) begin
			out <= 8'd0;
		end
		else if (~clear) begin
			out <= 8'd0;
		end
		else if (count) begin
			out <= out + ONE;
		end
		else begin
			out <= out;
		end
	end


endmodule