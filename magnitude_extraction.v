`timescale 1ps/1ps
/* * Level 3: Magnitude Extraction (ME)
 * Calculates the absolute value of a 16-bit signed input.
 */
module magnitude_extraction (
    input  wire signed [15:0] In,
    output wire [14:0]        Mag  // Output is 15-bit unsigned magnitude
);

    wire [15:0] abs_val;
    wire        is_negative;
    
    // Check the sign bit
    assign is_negative = In[15];

    // Use a subtractor to perform 0 - In if negative
    // This is equivalent to taking the 2's complement
    n_bit_subtractor #(16) complementer (
        .A(16'sd0), // Use signed zero for clarity
        .B(In),
        .Result(abs_val)
    );

    // MUX to select original (if positive) or complemented (if negative)
    // Output is only the lower 15 bits (magnitude part)
    assign Mag = (is_negative == 1'b0) ? In[14:0] : abs_val[14:0];

endmodule

