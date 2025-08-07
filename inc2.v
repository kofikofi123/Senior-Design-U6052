module inc2(A, S);
	input [1:0] A;
	output [1:0] S;
	
	assign S[0] = ~A[0];
	assign S[1] = A[1] ^ A[0];
	
endmodule