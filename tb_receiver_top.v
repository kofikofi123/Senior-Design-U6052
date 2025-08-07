////////////////////////////////////////////////////////////////////////////////
// Filename:    tb_receiver_top.v
// Author:      Kofi Ofosu-Tuffour
// Date:        30 November 2024
// Version:     1
// Description: Test bench for receiver module. Will test for using unique valid 
//				input sequences, will test for an invalid sequence, and test for
//				sudden changes in serial input that violates the 60 ms input hold time
////////////////////////////////////////////////////////////////////////////////

`timescale 1ns/1ns

module tb_receiver();
	reg clock;
	reg buttons;
	reg adc_in;

	reg valid_test_bits1 [15:0];
	reg valid_test_bits2 [15:0];

	reg [4:0] count;

	wire LED_R;
	wire [6:0] HEX0;
	wire [15:0] out;


	receiver_top receiver_dut(clock, buttons, adc_in, out);

	localparam PERIOD 				= 15;
	localparam DATA_PAUSE 			= 9688000;
	localparam ZERO_BIT 	 			= 156000;
	localparam ONE_BIT		 		= 156000;
	localparam INF_BIT				= 156000;


	initial begin
		valid_test_bits1[0] = 1'b0;
		valid_test_bits1[1] = 1'b1;
		valid_test_bits1[2] = 1'b0;
		valid_test_bits1[3] = 1'b0;
		valid_test_bits1[4] = 1'b1;
		valid_test_bits1[5] = 1'b1;
		valid_test_bits1[6] = 1'b1;
		valid_test_bits1[7] = 1'b0;
		valid_test_bits1[8] = 1'b1;
		valid_test_bits1[9] = 1'b0;
		valid_test_bits1[10] = 1'b1;
		valid_test_bits1[11] = 1'b1;
		valid_test_bits1[12] = 1'b0;
		valid_test_bits1[13] = 1'b0;
		valid_test_bits1[14] = 1'b0;
		valid_test_bits1[15] = 1'b1;


		valid_test_bits2[0] = 1'b0;
		valid_test_bits2[1] = 1'b1;
		valid_test_bits2[2] = 1'b0;
		valid_test_bits2[3] = 1'b1;
		valid_test_bits2[4] = 1'b0;
		valid_test_bits2[5] = 1'b1;
		valid_test_bits2[6] = 1'b0;
		valid_test_bits2[7] = 1'b1;
		valid_test_bits2[8] = 1'b1;
		valid_test_bits2[9] = 1'b0;
		valid_test_bits2[10] = 1'b1;
		valid_test_bits2[11] = 1'b0;
		valid_test_bits2[12] = 1'b1;
		valid_test_bits2[13] = 1'b0;
		valid_test_bits2[14] = 1'b1;
		valid_test_bits2[15] = 1'b0;
		
	end



	initial begin 
		clock = 1'b0;
		buttons = 1'b0;
		adc_in = 1'b1;
		$stop;
		#(PERIOD);

		/* Test 1: Valid input sequence: 0b1011000101001110 */
		buttons = 1'b1;
		
		#(DATA_PAUSE);
		repeat (4) begin
			
			adc_in = 1'b0;
			#(ZERO_BIT * 2);

			for (count = 5'd0; count < 5'd16; count = count + 5'd1) begin
				adc_in = 1'b1;
				#(ONE_BIT);
				adc_in = valid_test_bits1[count];
				#(INF_BIT);
				adc_in = 1'b0;
				#(ZERO_BIT * 2);
			end
			adc_in = 1'b1;
			#(DATA_PAUSE);
		end
		
		//assert(out == 16'b1011000101001110);// else $error("Test 1 error");

		/* Test 2: Valid input sequence: 0b0101010110101010 */
		repeat (4) begin
			adc_in = 1'b0;
			#(ZERO_BIT * 2);
			for (count = 5'd0; count < 5'd16; count = count + 5'd1) begin
				adc_in = 1'b1;
				#(ONE_BIT);
				adc_in = valid_test_bits2[count];
				#(INF_BIT);
				adc_in = 1'b0; 
				#(ZERO_BIT * 2);
			end
			adc_in = 1'b1;
			#(DATA_PAUSE);
		end
		
		//assert(out == 16'b0101010110101010);// else $error("Test 2 error");

		/* Test 3: Valid input sequence but not enough to change output: 0b01001110 */
		repeat (3) begin
			
			adc_in = 1'b0;
			#(ZERO_BIT * 2);

			for (count = 5'd0; count < 5'd16; count = count + 5'd1) begin
				adc_in = 1'b1;
				#(ONE_BIT);
				adc_in = valid_test_bits1[count];
				#(INF_BIT);
				adc_in = 1'b0;
				#(ZERO_BIT * 2);
			end
			adc_in = 1'b1;
			#(DATA_PAUSE);
		end
		

		adc_in = 1'b0;
		#(ZERO_BIT * 2);
		for (count = 5'd0; count < 5'd16; count = count + 5'd1) begin
			adc_in = 1'b1;
			#(ONE_BIT);
			adc_in = valid_test_bits2[count];
			#(INF_BIT);
			adc_in = 1'b0; 
			#(ZERO_BIT * 2);
		end
		adc_in = 1'b1;
		#(DATA_PAUSE);
		
		//assert(out == 16'b0101010110101010);// else $error("Test 3 error");
		
		/* Test 4: Invalid test sequence */
		repeat (4) begin
			
			adc_in = 1'b0;
			#(ZERO_BIT * 2);

			for (count = 5'd0; count < 5'd16; count = count + 5'd1) begin
				adc_in = 1'b0; // invalid sequence generation
				#(ONE_BIT);
				adc_in = valid_test_bits1[count];
				#(INF_BIT);
				adc_in = 1'b0;
				#(ZERO_BIT * 2);
			end
			adc_in = 1'b1;
			#(DATA_PAUSE);
		end
		
		//assert(out == 16'b0101010110101010);// else $error("Test 4 error");
		/* Test 5: Valid input sequence: 0b1011000101001110 */
		repeat (4) begin
			
			adc_in = 1'b0;
			#(ZERO_BIT * 2);

			for (count = 5'd0; count < 5'd16; count = count + 5'd1) begin
				adc_in = 1'b1;
				#(ONE_BIT);
				adc_in = valid_test_bits1[count];
				#(INF_BIT);
				adc_in = 1'b0;
				#(ZERO_BIT * 2);
			end
			adc_in = 1'b1;
			#(DATA_PAUSE);
		end
		//assert(out == 16'b1011000101001110);// else $error("Test 5 error");
		#(DATA_PAUSE);
		$stop;
	end


	always begin
		clock = ~clock;
		#(PERIOD / 2);
	end
endmodule