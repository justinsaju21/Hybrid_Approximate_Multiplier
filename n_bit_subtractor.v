`timescale 1ps/1ps
/* * Level 2: N-bit Subtractor (A - B)
 * Implements subtraction using 2's complement: A + (~B) + 1
 */
module n_bit_subtractor #(
    parameter N = 16
) (
    input  wire [N-1:0] A,
    input  wire [N-1:0] B,
    output wire [N-1:0] Result
);

    wire [N-1:0] B_inv;
    wire         C_out; // C_out is discarded for subtraction

    // Invert B (for 1's complement)
    assign B_inv = ~B;

    // Use an n_bit_adder to perform A + (~B) + 1
    // Setting C_in to '1' completes the 2's complement.
    n_bit_adder #(N) subtract_adder (
        .A(A),
        .B(B_inv),
        .C_in(1'b1),
        .Sum(Result),
        .C_out(C_out) // Discarded
    );

endmodule

