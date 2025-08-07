////////////////////////////////////////////////////////////////////////////////////////////////////
//
// Filename: sevensegmentdecoder.v
// Author:   Kofi Ofosu-Tuffour
// Date:     22 March 2024
// Revision: 1
//
// Description: This is the model for an seven-segment decoder for hexadecimal digits. Review HW 2
//              for guidance on the DE1-SOC's seven segment displays.
//
//              This module and port declaration matches the one you used in HW 2 and HW 4. You
//              should be able to copy the code from one of those models into this file to use one
//              of the seven-segment decoders you have already written.
//
////////////////////////////////////////////////////////////////////////////////////////////////////

///////////////////////////////////////////////////////////////////////////////////
//                                                                               //
//  DO NOT MODIFY THE MODULE DECLARATION OR PORT DECLARATION WITHOUT PERMISSION! //
//  You MAY declare wires in the module and use them as needed.                  //
//                                                                               //
///////////////////////////////////////////////////////////////////////////////////

module sevensegmentdecoder(hex_digit, hex_display);
   input  [3:0] hex_digit;
	output [6:0] hex_display;
	
	reg [3:0] not_hex_digit;
	reg [6:0] hex_display;


	always @(hex_digit) begin

		not_hex_digit = ~hex_digit;
		hex_display[6] = (not_hex_digit[3] & not_hex_digit[2] & not_hex_digit[1]                   ) |
							(not_hex_digit[3] &     hex_digit[2] &     hex_digit[1] &     hex_digit[0]) |
							(    hex_digit[3] &     hex_digit[2] & not_hex_digit[1] & not_hex_digit[0]);
		 hex_display[6] = (not_hex_digit[3] & not_hex_digit[2] & not_hex_digit[1]                   ) |
							(not_hex_digit[3] &     hex_digit[2] &     hex_digit[1] &     hex_digit[0]) |
							(    hex_digit[3] &     hex_digit[2] & not_hex_digit[1] & not_hex_digit[0]);


	 hex_display[5] = (not_hex_digit[3] & not_hex_digit[2] &     hex_digit[0]                   ) | 
							(not_hex_digit[3] & not_hex_digit[2] &     hex_digit[1]                   ) |
							(not_hex_digit[3] &     hex_digit[1] &     hex_digit[0]                   ) |
							(    hex_digit[3] &     hex_digit[2] & not_hex_digit[1] &     hex_digit[0]);


	 hex_display[4] = (not_hex_digit[3] &     hex_digit[0]                   ) |
							(not_hex_digit[3] &     hex_digit[2] & not_hex_digit[1]) |
							(not_hex_digit[3] &     hex_digit[2] &     hex_digit[0]) | 
							(not_hex_digit[2] & not_hex_digit[1] &     hex_digit[0]);


	 hex_display[3] = (    hex_digit[2] &     hex_digit[1] &     hex_digit[0]                   ) | 
							(not_hex_digit[2] & not_hex_digit[1] &     hex_digit[0]                   ) | 
							(    hex_digit[3] & not_hex_digit[2] &     hex_digit[1] & not_hex_digit[0]) |
							(not_hex_digit[3] &     hex_digit[2] & not_hex_digit[1] & not_hex_digit[0]);


	 hex_display[2] = (    hex_digit[3] &     hex_digit[2] &     hex_digit[1]                   ) |
							(    hex_digit[3] &     hex_digit[2] & not_hex_digit[1] & not_hex_digit[0]) |
							(not_hex_digit[3] & not_hex_digit[2] &     hex_digit[1] & not_hex_digit[0]);

	 hex_display[1] = (    hex_digit[3] &     hex_digit[2] & not_hex_digit[0]                   ) |
							(    hex_digit[3] &     hex_digit[1] &     hex_digit[0]                   ) |
							(not_hex_digit[3] &     hex_digit[2] & not_hex_digit[1] &     hex_digit[0]) |
							(not_hex_digit[3] &     hex_digit[2] &     hex_digit[1] & not_hex_digit[0]);

	 hex_display[0] = (not_hex_digit[3] &     hex_digit[2] & not_hex_digit[1] & not_hex_digit[0]) |
							(not_hex_digit[3] & not_hex_digit[2] & not_hex_digit[1] &     hex_digit[0]) |
							(    hex_digit[3] &     hex_digit[2] & not_hex_digit[1] &     hex_digit[0]) |
							(    hex_digit[3] & not_hex_digit[2] &     hex_digit[1] &     hex_digit[0]);


	end
endmodule