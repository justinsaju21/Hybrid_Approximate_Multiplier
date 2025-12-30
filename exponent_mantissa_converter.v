`timescale 1ps/1ps
/*
 * Level 3: Exponent & Mantissa Converter (EMC)
 * Instantiates the LOD and the mantissa extractor (shifter).
 * **REVISED**: Refined mantissa extraction logic for clarity and accuracy.
 */
module exponent_mantissa_converter (
    input  wire [14:0] Mag, // Unsigned magnitude (output of ME)
    output wire [3:0]  k,   // Binary exponent
    output wire [12:0] f    // Mantissa (U0.13 format)
);

    // 1. Get the exponent (k) from the LOD
    leading_one_detector lod_inst (
        .Mag(Mag),
        .k(k)
    );

    // 2. Extract the mantissa (f)
    // Mag = 2^k * (1.f)
    // The bits representing 'f' are Mag[k-1 : 0]. We need the top 13 of these.
    // Example: Mag = 010110... (k=13). 'f' bits are 0110...
    // We need to shift Mag left so that Mag[k] goes just *above* the MSB of f.
    // Shift left by (13 - (k-1)) = 14-k ? No.
    // Shift left by (number of bits in f) - k = 13 - k? No.
    // Shift Mag left by 14-k. This puts Mag[k] (the leading 1) at bit 14.
    // The mantissa f bits are then in bits [13:1]. We take the top 13, which are [13:1].
    // Let's try assigning directly based on k.
    // Need Mag[k-1 : k-13]
    // Use a variable shift left, then select the top bits.
    wire [27:0] shifted_mag_for_f = Mag << (14 - k); // Align leading '1' to bit 14

    // The 13 mantissa bits are directly below the aligned leading '1'
    assign f = shifted_mag_for_f[13:1];

    // // Alternative approach: Barrel shifter (more hardware intensive but explicit)
    // wire [14:0] shifted_f;
    // assign shifted_f = (k == 4'd14) ? Mag[13:0] : // k=14 means L1 at bit 14
    //                  (k == 4'd13) ? {Mag[12:0], 1'b0} :
    //                  (k == 4'd12) ? {Mag[11:0], 2'b0} :
    //                  (k == 4'd11) ? {Mag[10:0], 3'b0} :
    //                  (k == 4'd10) ? {Mag[9:0],  4'b0} :
    //                  (k == 4'd9)  ? {Mag[8:0],  5'b0} :
    //                  (k == 4'd8)  ? {Mag[7:0],  6'b0} :
    //                  (k == 4'd7)  ? {Mag[6:0],  7'b0} :
    //                  (k == 4'd6)  ? {Mag[5:0],  8'b0} :
    //                  (k == 4'd5)  ? {Mag[4:0],  9'b0} :
    //                  (k == 4'd4)  ? {Mag[3:0], 10'b0} :
    //                  (k == 4'd3)  ? {Mag[2:0], 11'b0} :
    //                  (k == 4'd2)  ? {Mag[1:0], 12'b0} :
    //                  (k == 4'd1)  ? {Mag[0],   13'b0} :
    //                  14'b0; // k=0 or Mag=0

    // assign f = shifted_f[13:1]; // Take top 13 bits after shifting. Check indexing. Should be [12:0]?

endmodule

