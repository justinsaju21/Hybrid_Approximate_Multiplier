`timescale 1ps/1ps
/*
 * Level 3: Magnitude to Signed (MTS)
 * Converts unsigned PWL result (U2.13) to signed format (S2.13)
 * and applies the final sign using One's Complement (OC) for H6L9.
 * **REVISED**: Outputs S2.13 (16 bits).
 */
module magnitude_to_signed (
    input  wire [14:0] p1_PWL_unsigned, // PWL result (U2.13 format: II.FFFFFFFFFFFFF)
    input  wire        final_sign,      // 1 if final result should be negative
    output wire signed [15:0] p1_PWL_signed_S213 // Signed PWL result (S2.13 format: S II.FFFF...)
);

    // Combine sign bit '0' with unsigned magnitude for positive value
    wire signed [15:0] p1_positive_s213 = {1'b0, p1_PWL_unsigned};

    // Apply final sign using One's Complement (invert bits if negative)
    wire signed [15:0] p1_inverted;
    assign p1_inverted = ~p1_positive_s213; // Bitwise inversion for 1's complement

    // MUX to select positive or inverted
    assign p1_PWL_signed_S213 = (final_sign == 1'b0) ? p1_positive_s213 : p1_inverted;

endmodule

