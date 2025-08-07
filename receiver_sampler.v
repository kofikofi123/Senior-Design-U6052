////////////////////////////////////////////////////////////////////////////////
// Filename:    receiver_sampler.v
// Author:      Kofi Ofosu-Tuffour
// Date:        28 November 2024
// Version:     1
// Description: Behavioral model of a sampling hardware
//				Samples and holds the current input.
//				Synchronous active-low reseting through reset_n.
////////////////////////////////////////////////////////////////////////////////

module receiver_sampler(clock, reset_n, enable, in, out, sample_available);
	input clock, reset_n, enable, in;

	output out, sample_available;


	assign out = in;
	assign sample_available = (state == 2'd0) && enable;

	reg [1:0] state;


	always @(posedge clock or negedge reset_n) begin
		if (!reset_n) begin
			state <= 2'd0;
		end
		else begin
			if (enable) begin
				state <= state + 2'd1;
			end
			else begin
				state <= 2'd0;
			end
		end
	end

		/*
		if (state == 3'd0) begin
			out = in;
			sample_available = 1'b1;
		end
		else begin
			out = 1'b1;
			sample_available = 1'b0;
		end
		*/
	//end
endmodule