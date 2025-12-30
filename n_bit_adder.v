`timescale 1ps/1ps
/* * Level 2: N-bit Ripple Carry Adder
 * Adds two N-bit numbers (A, B) and a carry_in.
 */
module n_bit_adder #(
    parameter N = 16  // Default width
) (
    input  wire [N-1:0] A,
    input  wire [N-1:0] B,
    input  wire         C_in,
    output wire [N-1:0] Sum,
    output wire         C_out
);

    // Internal carry wires
    wire [N:0] C;
    assign C[0] = C_in;

    // Generate loop to create a chain of N full_adders
    genvar i;
    generate
        for (i = 0; i < N; i = i + 1) begin : fa_loop
            full_adder fa_inst (
                .a(A[i]),
                .b(B[i]),
                .carry_in(C[i]),
                .sum(Sum[i]),
                .carry_out(C[i+1])
            );
        end
    endgenerate

    assign C_out = C[N];

endmodule

