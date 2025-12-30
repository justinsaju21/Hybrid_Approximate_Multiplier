`timescale 1ps/1ps
/*
 * Level 4: Top-Level HAM Multiplier
 * Instantiates and connects all modules from Fig. 3
 * **REVISED**: Corrected port names for mts_block and output_block instantiations.
 */
module ham_multiplier (
    input  wire signed [15:0] A,
    input  wire signed [15:0] B,
    output wire signed [30:0] Product
);

    // --- Internal Wires ---

    // Input Processing
    wire [14:0] Mag_A, Mag_B;
    wire [3:0]  k_A, k_B;
    wire [12:0] f_A, f_B; // Mantissa is 13 bits (U0.13)

    // Exponent Adder
    wire [4:0] K_sum; // k1+k2 (0 to 28)

    // PWL Block
    wire [14:0] p1_PWL_unsigned; // U2.13 format output

    // MTS Block
    wire        final_sign;
    wire signed [15:0] p1_PWL_signed_S213; // S2.13 format output

    // --- 1. Input Processing ---

    magnitude_extraction me_A ( .In(A), .Mag(Mag_A) );
    magnitude_extraction me_B ( .In(B), .Mag(Mag_B) );

    exponent_mantissa_converter emc_A ( .Mag(Mag_A), .k(k_A), .f(f_A) );
    exponent_mantissa_converter emc_B ( .Mag(Mag_B), .k(k_B), .f(f_B) );

    // --- 2. Exponent Calculation ---

    // 5-bit adder for k1+k2
    n_bit_adder #(5) exp_adder (
        .A({1'b0, k_A}),
        .B({1'b0, k_B}),
        .C_in(1'b0),
        .Sum(K_sum),
        .C_out() // Discard carry
    );

    // --- 3. Mantissa Approximation (PWL) ---

    mixed_pwl_h6l9 pwl_block (
        .f1(f_A),
        .f2(f_B),
        .p1_PWL_unsigned(p1_PWL_unsigned) // Connect to U2.13 output
    );

    // --- 4. Output Processing ---

    // Final sign is XOR of input signs
    assign final_sign = A[15] ^ B[15];

    // Instantiate Magnitude-to-Signed converter
    magnitude_to_signed mts_block (
        .p1_PWL_unsigned(p1_PWL_unsigned), // U2.13 input
        .final_sign(final_sign),
        .p1_PWL_signed_S213(p1_PWL_signed_S213) // S2.13 output - CORRECTED PORT CONNECTION
    );

    // Instantiate Final Output Stage (Shifter + Zero Check)
    final_output_stage output_block (
        .A(A),
        .B(B),
        .p1_PWL_signed_S213(p1_PWL_signed_S213), // S2.13 input - CORRECTED PORT CONNECTION
        .K(K_sum),
        .Product(Product)
    );

endmodule

