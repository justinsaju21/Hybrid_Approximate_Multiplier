`timescale 1ps/1ps
/* * Level 3: Leading One Detector (LOD)
 * A 15-bit priority encoder. Finds the position of the MSB '1'.
 * Outputs a 4-bit binary exponent (k).
 */
module leading_one_detector (
    input  wire [14:0] Mag,
    output reg [3:0]  k // Binary exponent k (position, 0-14)
);

    // This is a behavioral, parallel-case priority encoder
    // A synthesizer will convert this to efficient gate logic.
    always @* begin
        if (Mag == 15'b0) begin // Explicitly check for zero
             k = 4'd0; 
        end else if (Mag[14])      k = 4'd14;
        else if (Mag[13]) k = 4'd13;
        else if (Mag[12]) k = 4'd12;
        else if (Mag[11]) k = 4'd11;
        else if (Mag[10]) k = 4'd10;
        else if (Mag[9])  k = 4'd9;
        else if (Mag[8])  k = 4'd8;
        else if (Mag[7])  k = 4'd7;
        else if (Mag[6])  k = 4'd6;
        else if (Mag[5])  k = 4'd5;
        else if (Mag[4])  k = 4'd4;
        else if (Mag[3])  k = 4'd3;
        else if (Mag[2])  k = 4'd2;
        else if (Mag[1])  k = 4'd1;
        else if (Mag[0])  k = 4'd0;
        else              k = 4'd0; // Default case (shouldn't be hit if Mag != 0)
    end

endmodule

