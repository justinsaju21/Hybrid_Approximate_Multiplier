`timescale 1ps/1ps
/* * Level 2: N-bit OR Gate Adder (LOA)
 * This is the approximate "Low-part-OR adder"
 */
module n_bit_or_adder #(
    parameter N = 7 // Default width corrected for H6L9 usage
) (
    input  wire [N-1:0] A,
    input  wire [N-1:0] B,
    output wire [N-1:0] Sum
);

    // The addition is just a bitwise OR
    assign Sum = A | B;

endmodule

