////////////////////////////////////////////////////////////////////////////////
// Filename:    receiver_controller.v
// Author:      Kofi Ofosu-Tuffour
// Date:        28 November 2024
// Version:     1
// Description: Behavioral model of the main receiver controller for the 
//				U6051B replacement chip. Handles the loading of appropiate buffers 
//				and data decoding. 
//				Synchronous active-low reseting through reset_n.
////////////////////////////////////////////////////////////////////////////////


module receiver_controller(clock, 
									reset_n, 
									start_pulse, 
									data_ready, 
									data_in, 
									buffers_equal1, 
									buffers_equal2, 
									stage_counter_in, 
									clear_counter, 
									load_overflow, 
									load_buffer, 
									load_output, 
									inc_stage_counter, 
									enable_sampling,
									out_buffer);
	input clock, reset_n, data_ready, data_in, start_pulse, buffers_equal1, buffers_equal2;

	input [7:0] stage_counter_in;


	output load_output, load_overflow, load_buffer, enable_sampling, inc_stage_counter, clear_counter;

	output [15:0] out_buffer;


	///////////////////////////////////////////////////
	////////////////////  WIRES  //////////////////////
	///////////////////////////////////////////////////

	wire internal_buffer_shift;


	wire output_check;


	wire [1:0] zero_checker_buffer;
	wire [3:0] info_checker_buffer;
	


	///////////////////////////////////////////////////
	////////////////////  ETC.  ///////////////////////
	///////////////////////////////////////////////////
	reg [3:0]  state;
	reg [5:0] out;

	reg [1:0] zero_checker;
	reg [3:0] info_checker;
	localparam 	STATE_IDLE 				= 4'b0000,
				STATE_START_SKIP		= 4'b0001,
				STATE_START_CHECK 		= 4'b0010,
			   	STATE_READ_LOOP_BEGIN 	= 4'b0011,
			   	STATE_READ_LOOP_INF 	= 4'b0100,
			   	STATE_READ_LOOP_ZERO 	= 4'b0101,
			   	STATE_READ_COMPLETE 	= 4'b0110,
			   	STATE_DELAY 			= 4'b0111,
			   	STATE_CHECK_COMPARATOR1 = 4'b1000,
			   	STATE_CHECK_COMPARATOR2 = 4'b1001;


	localparam DATA_INTERVAL_COUNT 		= 8'd252;

	localparam COINCEDENCE_COUNT		= 8'd3;
	
	
	
	wire zero_checker_reached;
	wire info_checker_reached;
	
	///////////////////////////////////////////////////
	//////////  Instantiated Models  //////////////////
	///////////////////////////////////////////////////

	buffer16bit internal_buffer(clock, reset_n, 1'b0, 16'd0, internal_buffer_shift, data_in, out_buffer);
	inc2 zero_adder(zero_checker, zero_checker_buffer);
	inc4 info_adder(info_checker, info_checker_buffer);
	
	comparator zero_checker_comp({14'd0, zero_checker}, 16'd1, zero_checker_reached);
	comparator info_checker_comp({12'd0, info_checker}, 16'd15, info_checker_reached);
	
	

	///////////////////////////////////////////////////
	//////////////  WIRE ASSIGNMENTS  /////////////////
	///////////////////////////////////////////////////
	assign {load_output, clear_counter, inc_stage_counter, load_buffer, load_overflow, enable_sampling} = out;
	assign internal_buffer_shift = (state == STATE_READ_LOOP_INF) && data_ready;
	

	assign output_check = stage_counter_in == COINCEDENCE_COUNT;
	
	
	//assign zero_checker_reached = (zero_checker == 2'd1);
	//assign info_checker_reached = (info_checker == 3'd7);
		
	///////////////////////////////////////////////////
	///////////////////////////////////////////////////
	///////////////////////////////////////////////////
	///////////////////////////////////////////////////

	always @(posedge clock or negedge reset_n) begin
		if (~reset_n) begin
			state <= STATE_IDLE;
			zero_checker <= 2'd0;
			info_checker <= 4'd0;
		end
		else begin
			case (state)
				STATE_IDLE: begin
					if (start_pulse) begin
						state <= STATE_START_SKIP;
					end
					else begin
						state <= state;
					end
				end
				STATE_START_SKIP: begin
					state <= STATE_START_CHECK;
					zero_checker <= 2'd0;
					info_checker <= 4'd0;
				end
				STATE_START_CHECK: begin
					case ({data_ready, data_in})
						2'b00: state <= state;
						2'b01: state <= state;
						2'b10: begin
							state <= zero_checker_reached ? STATE_READ_LOOP_BEGIN : state;
							zero_checker <= zero_checker_buffer;
						end
						2'b11: state <= STATE_IDLE;
						default: state <= 4'bxxxx;
					endcase
				end
				STATE_READ_LOOP_BEGIN: begin
					
					case ({data_ready, data_in})
						2'b00: state <= state;
						2'b01: state <= state;
						2'b10: state <= STATE_IDLE;
						2'b11: state <= STATE_READ_LOOP_INF;
						default: state <= 4'bxxxx;
					endcase
					
				end
				STATE_READ_LOOP_INF: begin
					if (data_ready) begin
						state <= STATE_READ_LOOP_ZERO;
						zero_checker <= 2'd0;
					end
					else begin
						state <= state;
					end
				end
				STATE_READ_LOOP_ZERO: begin
					
					case ({data_ready, data_in})
						2'b00: state <= state;
						2'b01: state <= state;
						2'b10: begin
							state <= (zero_checker_reached) ? ((info_checker_reached) ? STATE_READ_COMPLETE : STATE_READ_LOOP_BEGIN) : state;
							info_checker <= ((state == STATE_READ_LOOP_ZERO) && (zero_checker_reached) && (~info_checker_reached)) ? (info_checker_buffer) : info_checker;
							zero_checker <= zero_checker_buffer;
						end
						2'b11: state <= STATE_IDLE;
						default: state <= 4'bxxxx;
					endcase
					
				end
				STATE_READ_COMPLETE: begin
					state <= STATE_DELAY;
				end
				STATE_DELAY: begin
					state <= STATE_CHECK_COMPARATOR1;
				end
				STATE_CHECK_COMPARATOR1: begin
					state <= STATE_CHECK_COMPARATOR2;
				end
				STATE_CHECK_COMPARATOR2: begin
					state <= STATE_IDLE;
				end
				default: begin
					state <= 4'bxxxx;
				end
			endcase
		end
	end
	//{load_output, clear_counter, inc_stage_counter, load_buffer, load_overflow, enable_sampling}

	always @(state, output_check, buffers_equal1, buffers_equal2) begin
		case (state)
			STATE_IDLE: begin
				out = 6'b010000;
			end
			STATE_START_SKIP: begin
				out = 6'b010000;
			end

			STATE_START_CHECK: begin
				out = 6'b010001;
			end

			STATE_READ_LOOP_BEGIN: begin
				out = 6'b010001;
			end

			STATE_READ_LOOP_INF: begin
				out = 6'b010001;
			end
			STATE_READ_LOOP_ZERO: begin
				out = 6'b010001;
			end
			STATE_READ_COMPLETE: begin
				out = 6'b010010;
			end
			STATE_DELAY: begin
				out = {1'b0, buffers_equal1, 4'b0000};
			end
			STATE_CHECK_COMPARATOR1: begin
				out = {2'b01, buffers_equal1, 3'b100};
			end
			STATE_CHECK_COMPARATOR2: begin
				out = {output_check & ~buffers_equal2, ~output_check, 4'b0000};
			end
			default: out = 6'bxxxxxx;
		endcase
	end

endmodule