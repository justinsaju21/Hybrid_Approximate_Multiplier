`timescale 1ps/1ps
/*
 * Level 3: Final Output Stage (Shift + Zero Check)
 * Converts S2.13 fixed-point to 31-bit signed integer using arithmetic shift.
 * **REVISED**: Corrected shift amount to K-13 based on fixed-point scaling.
 */
module final_output_stage (
    input  wire signed [15:0] A,             // Original input A (for zero check)
    input  wire signed [15:0] B,             // Original input B (for zero check)
    input  wire signed [15:0] p1_PWL_signed_S213, // Signed PWL result (S2.13 format)
    input  wire [4:0]         K,             // 5-bit exponent sum (k1+k2, range 0-28)
    output wire signed [30:0] Product
);

    wire signed [30:0] shifted_product;
    wire               is_zero;
    wire               shift_is_left;
    wire [4:0]         shift_abs_amount; // Shift magnitude
    wire signed [5:0]  shift_amount;     // Signed shift amount K-13

    // 1. Calculate Signed Shift Amount (K - 13)
    // Need 6 bits to represent range [-13, +15]
    assign shift_amount = $signed({1'b0, K}) - 6'sd13;

    // 2. Determine Shift Direction and Unsigned Magnitude
    assign shift_is_left = (shift_amount >= 0);
    assign shift_abs_amount = shift_is_left ? shift_amount[4:0] : -shift_amount[4:0];

    // 3. Perform Arithmetic Shift
    // Sign-extend the S2.13 input (16 bits) to the final 31-bit width FIRST.
    wire signed [30:0] p1_extended = {{15{p1_PWL_signed_S213[15]}}, p1_PWL_signed_S213};

    // Explicitly use <<< for left shift and >>> for arithmetic right shift
    // Apply shift using the unsigned shift_abs_amount
    assign shifted_product = shift_is_left ?
                             (p1_extended << shift_abs_amount) :   // Left Shift by K-13
                             (p1_extended >>> shift_abs_amount);  // Arithmetic Right Shift by 13-K

    // 4. Zero Checker
    assign is_zero = (A == 16'sd0) | (B == 16'sd0);

    // 5. Final MUX
    assign Product = (is_zero) ? 31'sd0 : shifted_product;

endmodule

