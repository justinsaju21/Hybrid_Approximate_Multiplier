`timescale 1ps/1ps
/*
 * Level 3: Mixed PWL Block (H6L9 Version)
 * Implements the core logic from Eq. (6) and Table I.
 * **REVISED**: Meticulously corrected fixed-point format handling (S2.13)
 * for all terms before final addition to prevent errors/overflow.
 */
module mixed_pwl_h6l9 (
    input  wire [12:0] f1, // Mantissa 1 (U0.13 format)
    input  wire [12:0] f2, // Mantissa 2 (U0.13 format)
    output wire [14:0] p1_PWL_unsigned // Approximate product (U2.13 format, range ~[1, 4))
);

    // --- Intermediate Variables ---

    // X1 = f1 + f2 (U1.13 format) - Result needs 14 bits
    wire [13:0] X1_unsigned; // Format: I.FFFFFFFFFFFFF (1 integer, 13 fractional)
    wire        x1_carry_temp; // Temporary carry for precise part
    n_bit_adder #(6) x1_precise_adder (
        .A(f1[12:7]), // Top 6 bits of fraction
        .B(f2[12:7]),
        .C_in(1'b0),
        .Sum(X1_unsigned[12:7]), // Sum bits [12:7]
        .C_out(x1_carry_temp)    // Carry-out from fractional part
    );
    // Integer bit is the carry-out from adding the top fractional bits
    assign X1_unsigned[13] = x1_carry_temp;
    n_bit_or_adder #(7) x1_loa_adder (
        .A(f1[6:0]), // Low 7 bits
        .B(f2[6:0]),
        .Sum(X1_unsigned[6:0]) // Sum bits [6:0]
    );

    // X2 = f1[12:9] - f2[12:9] (Signed 4 bits)
    wire signed [3:0] X2_signed;
    n_bit_subtractor #(4) x2_sub (
        .A(f1[12:9]),
        .B(f2[12:9]),
        .Result(X2_signed)
    );
    wire [2:0] X2_abs = X2_signed[3] ? -$unsigned(X2_signed[2:0]) : $unsigned(X2_signed[2:0]); // Absolute value (3 bits)

    // X3 = f1[12:10] + f2[12:10] (Unsigned 4 bits including carry)
    wire [3:0] X3;
    n_bit_adder #(3) x3_add (
        .A(f1[12:10]),
        .B(f2[12:10]),
        .C_in(1'b0),
        .Sum(X3[2:0]),
        .C_out(X3[3])
    );

    // X4 = Sign(X2) ? f1 : f2 (U0.13 format)
    wire [12:0] X4;
    n_bit_mux_2to1 #(13) x4_mux (
        .A(f2), // sel=0
        .B(f1), // sel=1 (X2 is negative)
        .sel(X2_signed[3]),
        .Out(X4)
    );

    // --- Terms for S2.13 Addition (16 bits: S II.FFFFFFFFFFFFF) ---
    // These wires represent the terms *before* adding the bias.
    // Ensure they are correctly formatted as S2.13 signed values.

    // Base X1 term (from U1.13 to S2.13)
    wire signed [15:0] x1_s213 = {2'b0, X1_unsigned};

    // X4 term (from U0.13 to S2.13)
    wire signed [15:0] x4_s213 = {3'b0, X4};

    // Shifted Terms (maintaining S2.13 alignment)
    wire signed [15:0] x1_shr1_s213 = x1_s213 >>> 1; // Arithmetic shift right preserves sign
    wire signed [15:0] x1_shl1_s213 = x1_s213 <<< 1; // Arithmetic shift left preserves sign
    wire signed [15:0] x1_shr4_s213 = x1_s213 >>> 4; // Arithmetic shift right
    wire signed [15:0] x4_shr2_s213 = x4_s213 >>> 2; // Arithmetic shift right

    // Negative term for Zone 5 (-1/16 * X1)
    wire signed [15:0] neg_x1_shr4_s213 = -x1_shr4_s213; // 2's complement negation

    // --- Zone Logic and Term Selection (Resulting in S2.13) ---
    reg signed [15:0] term_a_s; // S2.13 format
    reg signed [15:0] term_b_s; // S2.13 format
    reg signed [15:0] bias_s;   // S2.13 format

    // Biases from Table I (H6L9) represented in S2.13 fixed-point (scaled by 2^13 = 8192)
    localparam BIAS1 = 16'sd8288;  //  1.0117...
    localparam BIAS2 = 16'sd6400;  //  0.78125
    localparam BIAS3 = 16'sd6144;  //  0.75
    localparam BIAS4 = 16'sd8192;  //  1.0
    localparam BIAS5 = 16'sd1120;  //  0.1367...

    // Zone logic
    wire zone1_active = (X3 < 4'h4);  // X3 < 0.5
    wire zone5_active = (X3 >= 4'hA); // X3 >= 1.25
    wire zone2_active = (X2_abs < 3'h2);  // |X2| < 0.25
    wire zone4_active = (X2_abs >= 3'h5); // |X2| >= 0.5625

    always @* begin
        // Default assignment
        term_a_s = 16'sd0; term_b_s = 16'sd0; bias_s = 16'sd0;

        if (zone1_active) begin
            // Zone 1: X1 + 1/4(X4) + Bias1
            term_a_s = x1_s213;
            term_b_s = x4_shr2_s213; // Already S2.13 aligned
            bias_s   = BIAS1;
        end
        else if (zone5_active) begin
            // Zone 5: 2*X1 - 1/16*X1 + Bias5
            term_a_s = x1_shl1_s213; // Already S2.13 aligned
            term_b_s = neg_x1_shr4_s213; // Already S2.13 aligned
            bias_s   = BIAS5;
        end
        else if (zone4_active) begin
            // Zone 4: X1 + X4 + Bias4
            term_a_s = x1_s213;
            term_b_s = x4_s213; // Already S2.13 aligned
            bias_s   = BIAS4;
        end
        else if (zone2_active) begin
            // Zone 2: X1 + 1/2*X1 + Bias2
            term_a_s = x1_s213;
            term_b_s = x1_shr1_s213; // Already S2.13 aligned
            bias_s   = BIAS2;
        end
        else begin // Zone 3
            // Zone 3: X1 + 1/2*X1 + Bias3
            term_a_s = x1_s213;
            term_b_s = x1_shr1_s213; // Already S2.13 aligned
            bias_s   = BIAS3;
        end
    end

    // --- Final PWL Adder Stage (16 bits for S2.13) ---
    wire signed [15:0] sum1;
    wire signed [15:0] sum_final_signed; // S2.13 result
    wire             carry1, carry_final; // Unused carries

    // Adder 1: term_a + term_b
    n_bit_adder #(16) adder1 (
        .A(term_a_s),
        .B(term_b_s),
        .C_in(1'b0),
        .Sum(sum1),
        .C_out(carry1)
    );

    // Adder 2: sum1 + bias
    n_bit_adder #(16) adder2 (
        .A(sum1),
        .B(bias_s),
        .C_in(1'b0),
        .Sum(sum_final_signed),
        .C_out(carry_final)
    );

    // --- Output Conversion to U2.13 ---
    // The result approximates (1+f1)(1+f2), which is always positive (~1 to 4).
    // Extract the lower 15 bits, representing the magnitude in U2.13 format.
    assign p1_PWL_unsigned = sum_final_signed[14:0];

endmodule

