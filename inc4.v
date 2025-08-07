////////////////////////////////////////////////////////////////////////////////
// Filename:    inc4.v
// Author:      Kofi Ofosu-Tuffour
// Date:        09 April 2025
// Version:     1
// Description: 4-bit arithmatic by-1 incrementer model used in-place of a traditional
//					 synthesized adder
////////////////////////////////////////////////////////////////////////////////


module inc4(A, S);
	input [3:0] A;
	output [3:0] S;
	
	assign S[0] = ~A[0];
	assign S[1] = A[1] ^ A[0];
	assign S[2] = A[2] ^ (A[1] & A[0]);
	assign S[3] = A[3] ^ (A[2] & A[1] & A[0]);
	
endmodule