`timescale 1ps/1ps
/* * Level 1: Half Adder
 * Adds two single bits (a, b).
 * Outputs a sum and a carry.
 */
module half_adder (
    input  wire a,
    input  wire b,
    output wire sum,
    output wire carry
);

    assign sum   = a ^ b;
    assign carry = a & b;

endmodule

