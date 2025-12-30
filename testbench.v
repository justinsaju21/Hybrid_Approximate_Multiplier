/*
 * Testbench for the HAM Multiplier
 * This file is for SIMULATION ONLY (ModelSim / Vivado Simulator).
 * DO NOT include this file in your Xilo-inx Synthesis project.
 */
module testbench;

    // --- Testbench Registers ---
    reg  signed [15:0] A_tb;
    reg  signed [15:0] B_tb;
    
    // **FIX:** Moved this declaration here to be Verilog-1995 compliant.
    reg  signed [31:0] expected_result; 
    
    // --- Design Wires ---
    wire signed [30:0] Product_tb;

    // --- Instantiate the Design Under Test (DUT) ---
    ham_multiplier DUT (
        .A(A_tb),
        .B(B_tb),
        .Product(Product_tb)
    );

    // --- Simulation Stimulus ---
    initial begin
        // **FIX:** Declaration was moved outside the 'initial' block.

        // Setup waveform dumping
        $dumpfile("waveform.vcd");
        $dumpvars(0, DUT);

        // --- Test Cases ---
        $display("--- Starting HAM Multiplier Test ---");
        
        // Test 1: Simple positive numbers
        A_tb = 16'd10;  B_tb = 16'd20;  #10;
        expected_result = 200;
        $display("Test 1 (10 x 20): Expected %d, Approx %d", expected_result, Product_tb);
        
        // Test 2: Simple negative number
        A_tb = -16'sd5;  B_tb = 16'sd8;   #10; // Use explicit signed syntax
        expected_result = -32'sd40;           // Use explicit signed syntax
        $display("Test 2 (neg 5 x 8): Expected %d, Approx %d", expected_result, Product_tb);

        // Test 3: Larger numbers
        A_tb = 16'd1000; B_tb = 16'd20;  #10;
        expected_result = 20000;
        $display("Test 3 (1000 x 20): Expected %d, Approx %d", expected_result, Product_tb);
        
        // Test 4: Negative * Negative
        A_tb = -16'sd500; B_tb = -16'sd10; #10; // Use explicit signed syntax
        expected_result = 5000;
        $display("Test 4 (neg 500 x neg 10): Expected %d, Approx %d", expected_result, Product_tb);
        
        // Test 5: Zero input
        A_tb = 16'd0;   B_tb = 16'd123; #10;
        expected_result = 0;
        $display("Test 5 (0 x 123): Expected %d, Approx %d", expected_result, Product_tb);

        // Test 6: Another zero input
        A_tb = -16'sd456; B_tb = 16'd0;   #10; // Use explicit signed syntax
        expected_result = 0;
        $display("Test 6 (neg 456 x 0): Expected %d, Approx %d", expected_result, Product_tb);
        
        // Test 7: Operands from paper's example (Algorithm 1)
        // A = 0x050a = 1290
        // B = 0xfef2 = -270 (this hex is already 2's complement)
        A_tb = 16'h050a; B_tb = 16'hfef2; #10;
        expected_result = -32'sd348300; // Use explicit signed syntax
        $display("Test 7 (1290 x neg 270): Expected %d, Approx %d", expected_result, Product_tb);
        
        #20;
        $display("--- Test Finished ---");
        $finish; // End the simulation
    end

endmodule

