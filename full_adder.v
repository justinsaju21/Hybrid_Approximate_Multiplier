`timescale 1ps/1ps
/* * Level 1: Full Adder
 * Adds three single bits (a, b, carry_in).
 * Outputs a sum and a carry.
 * Built from two half_adders.
 */
module full_adder (
    input  wire a,
    input  wire b,
    input  wire carry_in,
    output wire sum,
    output wire carry_out
);

    wire sum1, carry1, carry2;

    // First half_adder to add a and b
    half_adder ha1 (
        .a(a),
        .b(b),
        .sum(sum1),
        .carry(carry1)
    );

    // Second half_adder to add the first sum (sum1) and the carry_in
    half_adder ha2 (
        .a(sum1),
        .b(carry_in),
        .sum(sum),     // Final sum
        .carry(carry2)
    );

    // The final carry_out is from either of the half_adders
    assign carry_out = carry1 | carry2;

endmodule

