`timescale 1ps/1ps
/* * Level 2: N-bit 2-to-1 Multiplexer
 * Selects between two N-bit buses (A, B) based on 'sel'
 */
module n_bit_mux_2to1 #(
    parameter N = 16
) (
    input  wire [N-1:0] A,
    input  wire [N-1:0] B,
    input  wire         sel,
    output wire [N-1:0] Out
);

    // Standard ternary operator for a MUX
    assign Out = (sel == 1'b0) ? A : B;

endmodule

