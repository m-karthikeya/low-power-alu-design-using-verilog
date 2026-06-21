`timescale 1ns / 1ps

module alu_tb;
    parameter WIDTH = 8;
    
    reg [WIDTH-1:0] A, B;
    reg [3:0] Opcode;
    reg Enable;
    
    wire [WIDTH-1:0] Result;
    wire Zero, Carry, Overflow, Negative;
    
    // Instantiate the Unit Under Test (UUT)
    alu_low_power #(WIDTH) uut (
        .A(A), .B(B), .Opcode(Opcode), .Enable(Enable),
        .Result(Result), .Zero(Zero), .Carry(Carry), 
        .Overflow(Overflow), .Negative(Negative)
    );
    
    initial begin
        // Dump waves directly to the waveforms folder
        $dumpfile("waveforms/alu_dump.vcd");
        $dumpvars(0, alu_tb);
        
        // Initialize Inputs
        A = 0; B = 0; Opcode = 0; Enable = 0;
        #10;
        
        $display("--- Starting ALU Tests ---");
        
        // Test 1: Disabled ALU (Low Power State)
        A = 8'd50; B = 8'd25; Opcode = 4'b0000; Enable = 0;
        #10 $display("Test 1 (Disabled): Enable=%b, A=%d, B=%d -> Result=%d", Enable, A, B, Result);
        
        // Test 2: ADD
        Enable = 1; A = 8'd50; B = 8'd25; Opcode = 4'b0000;
        #10 $display("Test 2 (ADD): %d + %d = %d", A, B, Result);
        
        // Test 3: SUB
        A = 8'd50; B = 8'd25; Opcode = 4'b0001;
        #10 $display("Test 3 (SUB): %d - %d = %d", A, B, Result);
        
        // Test 4: Overflow Check (120 + 10 = 130 -> goes negative in 8-bit signed)
        A = 8'd120; B = 8'd10; Opcode = 4'b0000;
        #10 $display("Test 4 (Overflow): %d + %d = %d, V=%b, N=%b", A, B, Result, Overflow, Negative);
        
        // Test 5: Logic AND
        A = 8'b10101010; B = 8'b11110000; Opcode = 4'b0010;
        #10 $display("Test 5 (AND): %b & %b = %b", A, B, Result);
        
        // Test 6: Toggle Enable off mid-operation to simulate sleep mode
        A = 8'd100; B = 8'd100; Opcode = 4'b0100; // XOR
        #10; 
        Enable = 0; // Sleep
        #10 $display("Test 6 (Sleep Mode): Result=%d, Z=%b", Result, Zero);

        #20 $finish;
    end
endmodule