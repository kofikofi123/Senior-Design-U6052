////////////////////////////////////////////////////////////////////////////////
// Filename:    safety_controller.v
// Author:      Kofi Ofosu-Tuffour
// Date:        15 April 2025
// Version:     1
// Description: Safety controller that monitors for start pulse that must come 
////////////////////////////////////////////////////////////////////////////////




module safety_controller(clock, reset_n, start_pulse, switch_control);
	parameter REF_FREQ = 26'd66_666_667; 	// S25-29 MAX II reference clock frequency (66.66.. MHz) 
	parameter DSR_FREQ = 26'd20;				// Frequency representing amount of time before switch off (50 ms)
	localparam COUNT	= ((REF_FREQ / DSR_FREQ) - 1);
	input clock, reset_n, start_pulse;
	
	output switch_control;
	
	localparam 	STATE_IDLE 			= 2'b00,
					STATE_SWITCH_OFF 	= 2'b01,
					STATE_SWITCH_ON	= 2'b10;
					
	reg [1:0] state;
	
	wire [7:0] internal_safety_counter_out;
	
	wire internal_safety_counter_count;
	
	reg [1:0] out;
	
	counter #(26) internal_safety_counter(clock, reset_n, 1'b1, internal_safety_counter_count, internal_safety_counter_out);
	
	always @(posedge clock or negedge reset_n) begin
		if (~reset_n) begin
			state <= STATE_IDLE;
		end
		else begin
			case (state)
				STATE_IDLE: begin
					if (start_pulse) begin
						state <= STATE_SWITCH_ON;
					end
					else if (internal_safety_counter_out == COUNT) begin
						state <= STATE_SWITCH_OFF;
					end
					else begin
						state <= state;
					end
				end
				STATE_SWITCH_ON: state <= state;
				STATE_SWITCH_OFF: state <= state;
				default:	state <= 2'bxx;
			endcase
		end
		
	end
	always @(state) begin
		case (state)
			STATE_IDLE: 		out = 2'b10;
			STATE_SWITCH_ON:	out = 2'b01;
			STATE_SWITCH_OFF:	out = 2'b00;
			default:				out = 2'bxx;
		endcase
	end
		
	assign {internal_safety_counter_count, switch_control} = out;
	
endmodule