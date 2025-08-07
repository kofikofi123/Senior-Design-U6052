////////////////////////////////////////////////////////////////////////////////
// Filename:    receiver_top.v
// Author:      Kofi Ofosu-Tuffour
// Date:        28 November 2024
// Version:     2
// Description: Top-level module of the U6052B replacement chip. The assumed clock
//				frequency is four times the frequency of an accompanied U6050 tranmitting chip
////////////////////////////////////////////////////////////////////////////////

module receiver_top(CLOCK, RESET_N, IN, OUTPUT);
	input CLOCK;
	input RESET_N;
	input IN;
	output [15:0] OUTPUT;

	//////////////////////////////////////////////////
	wire 				detector_out;

	wire 				controller_load_overflow, 
						controller_load_buffer, 
						controller_enable_sampling, 
						controller_inc_stage_counter, 
						controller_clear_counter,
						controller_load_output;
				
	wire 				clock_divider_out;
	
	wire [15:0]		controller_overflow_out;
	

	wire 				sampler_out;
	wire 				sampler_sample_ready;
	


	wire [15:0] 	overflow_buffer_out;

	wire [15:0] 	buffer_out;
	
	wire [15:0]		output_buffer_in;
	wire [15:0]		output_buffer_out;

	wire 				comp1_out,
						comp2_out;

	wire [7:0] 		four_stage_counter_out;
	
	
	wire 				safety_unit_out;
	
	//////////////////////////////////////////////////
	
	
	
	clock_divider divider(CLOCK,
								 RESET_N,
								 1'b1,
								 clock_divider_out);

	

	start_pulse_detector detector(clock_divider_out,
											RESET_N,
											IN,
											detector_out);

	receiver_controller controller(clock_divider_out,
											 RESET_N,
											 detector_out,
											 sampler_sample_ready,
											 sampler_out,
											 comp1_out,
											 comp2_out,
											 four_stage_counter_out,
											 controller_clear_counter,
											 controller_load_overflow,
											 controller_load_buffer,
											 controller_load_output,
											 controller_inc_stage_counter,
											 controller_enable_sampling,
											 controller_overflow_out);

	buffer16bit overflow_buffer(clock_divider_out, 
										RESET_N, 
										controller_load_overflow, 
										controller_overflow_out, 
										1'b0, 
										1'b0, 
										overflow_buffer_out);
										
	buffer16bit buffer(clock_divider_out, 
							RESET_N, 
							controller_load_buffer, 
							overflow_buffer_out, 
							1'b0, 
							1'b0, 
							buffer_out);
							
	buffer16bit output_buffer(clock_divider_out, 
									 RESET_N,
									 controller_load_output, 
									 output_buffer_in, 
									 1'b0, 
									 1'b0, 
									 output_buffer_out);
	

	comparator comp1(overflow_buffer_out, 
						 buffer_out, 
						 comp1_out);
						 
	comparator comp2(buffer_out, 
						  output_buffer_out,
						  comp2_out);

	counter four_stage_counter(clock_divider_out, 
										RESET_N, 
										controller_clear_counter, 
										controller_inc_stage_counter, 
										four_stage_counter_out);

	receiver_sampler sampler(clock_divider_out, 
									 RESET_N, 
									 controller_enable_sampling, 
									 IN, 
									 sampler_out, 
									 sampler_sample_ready);
									 
	safety_controller safety_unit(clock_divider_out,
											RESET_N,
											detector_out, 
											safety_unit_out);
									 
	
	assign output_buffer_in = buffer_out;//safety_unit_out ? buffer_out : 16'b11111111_11111111;
	assign OUTPUT = ~output_buffer_out;
endmodule