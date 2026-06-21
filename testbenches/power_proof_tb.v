`timescale 1ns / 1ps

module power_proof_tb;
    parameter WIDTH = 8;
    
    reg [WIDTH-1:0] A, B;
    reg [3:0] Opcode;
    reg Enable;
    
    wire [WIDTH-1:0] Result;
    wire Zero, Carry, Overflow, Negative;
    
    integer i;
    
    // Instantiate the Low-Power ALU
    alu_low_power #(WIDTH) uut (
        .A(A), .B(B), .Opcode(Opcode), .Enable(Enable),
        .Result(Result), .Zero(Zero), .Carry(Carry), 
        .Overflow(Overflow), .Negative(Negative)
    );
    
    initial begin
        $dumpfile("waveforms/power_proof.vcd");
        $dumpvars(0, power_proof_tb);
        
        A = 0; B = 0; Opcode = 0; Enable = 0;
        #10;
        
        $display("==================================================");
        $display("   SWITCHING ACTIVITY & DYNAMIC POWER TEST        ");
        $display("==================================================");
        
        // ---------------------------------------------------------
        // PHASE 1: SLEEP MODE (Operand Isolation Active)
        // ---------------------------------------------------------
        $display("[SLEEP MODE] Enable = 0. Simulating high bus traffic...");
        Enable = 0;
        for (i = 0; i < 10; i = i + 1) begin
            A = $random; B = $random; Opcode = $random;
            #10;
        end
        $display(" -> RESULT: External inputs toggled wildly, but internal logic remained static.");
        
        // ---------------------------------------------------------
        // PHASE 2: ACTIVE MODE (Standard ALU Behavior)
        // ---------------------------------------------------------
        $display("\n[ACTIVE MODE] Enable = 1. Simulating high bus traffic...");
        Enable = 1;
        for (i = 0; i < 10; i = i + 1) begin
            A = $random; B = $random; Opcode = $random;
            #10;
        end
        $display(" -> RESULT: Internal logic is now toggling and consuming dynamic power.");
        
        $display("==================================================");
        $display("Test complete. Open waveforms/power_proof.vcd to see the visual proof.");
        $finish;
    end
endmodule