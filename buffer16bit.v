////////////////////////////////////////////////////////////////////////////////
// Filename:    buffer8bit.v
// Author:      Kofi Ofosu-Tuffour
// Date:        28 November 2024
// Version:     2
// Description: Behavioral model of a 16-bit buffer hardware.
//				Capable of loading parallel 16-bit data, as well
//				as left-shifting bits into the buffer.
//				Synchronous active-low reseting through reset_n.
////////////////////////////////////////////////////////////////////////////////


module buffer16bit(clock, reset_n, load, data_in, shift, bit_in, data_out);
	
	input clock, reset_n, load, shift, bit_in;
	input [15:0] data_in;

	output [15:0] data_out;


	reg [15:0] data_out; 
	
	always @(posedge clock or negedge reset_n) begin
		if (~reset_n) begin
			data_out <= 16'hFFFF;
		end
		else begin
			case ({load, shift})
				2'b00: data_out <= data_out;
				2'b01: data_out <= {data_out[14:0], bit_in};
				2'b10: data_out <= data_in;
				2'b11: data_out <= data_in;
				
				default: data_out <= 16'bxxxxxxxxxxxxxxxx;
			endcase
			
		end
	end


endmodule