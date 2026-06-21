`timescale 1ns / 1ps

module alu_low_power #(parameter WIDTH = 8) (
    input  wire [WIDTH-1:0] A,
    input  wire [WIDTH-1:0] B,
    input  wire [3:0]       Opcode,
    input  wire             Enable,
    output reg  [WIDTH-1:0] Result,
    output wire             Zero,
    output reg              Carry,
    output reg              Overflow,
    output wire             Negative
);

    // --------------------------------------------------------
    // LOW POWER CONCEPT: Operand Isolation
    // If Enable is 0, force internal operands to 0.
    // This stops all combinational logic from switching,
    // reducing dynamic power significantly.
    // --------------------------------------------------------
    wire [WIDTH-1:0] isolated_A = Enable ? A : {WIDTH{1'b0}};
    wire [WIDTH-1:0] isolated_B = Enable ? B : {WIDTH{1'b0}};
    
    reg [WIDTH:0] temp_result; // 9-bit temp for carry calculation

    always @(*) begin
        // Default values
        temp_result = 0;
        Carry = 0;
        Overflow = 0;

        if (!Enable) begin
            Result = {WIDTH{1'b0}};
        end else begin
            case (Opcode)
                4'b0000: begin // ADD
                    temp_result = isolated_A + isolated_B;
                    Result = temp_result[WIDTH-1:0];
                    Carry = temp_result[WIDTH];
                    Overflow = (~isolated_A[WIDTH-1] & ~isolated_B[WIDTH-1] & Result[WIDTH-1]) | 
                               (isolated_A[WIDTH-1] & isolated_B[WIDTH-1] & ~Result[WIDTH-1]);
                end
                4'b0001: begin // SUB
                    temp_result = isolated_A - isolated_B;
                    Result = temp_result[WIDTH-1:0];
                    Carry = temp_result[WIDTH]; // Borrow
                    Overflow = (~isolated_A[WIDTH-1] & isolated_B[WIDTH-1] & Result[WIDTH-1]) | 
                               (isolated_A[WIDTH-1] & ~isolated_B[WIDTH-1] & ~Result[WIDTH-1]);
                end
                4'b0010: Result = isolated_A & isolated_B;       // AND
                4'b0011: Result = isolated_A | isolated_B;       // OR
                4'b0100: Result = isolated_A ^ isolated_B;       // XOR
                4'b0101: Result = ~isolated_A;                   // NOT
                4'b0110: Result = isolated_A << 1;               // SLL
                4'b0111: Result = isolated_A >> 1;               // SRL
                4'b1000: begin // INC
                    temp_result = isolated_A + 1;
                    Result = temp_result[WIDTH-1:0];
                    Carry = temp_result[WIDTH];
                end
                4'b1001: begin // DEC
                    temp_result = isolated_A - 1;
                    Result = temp_result[WIDTH-1:0];
                end
                4'b1010: Result = (isolated_A == isolated_B) ? {WIDTH{1'b0}} : {WIDTH{1'b1}}; // CMP
                default: Result = {WIDTH{1'b0}};
            endcase
        end
    end

    // Flag Assignments
    assign Zero     = (Result == {WIDTH{1'b0}}) && Enable;
    assign Negative = Result[WIDTH-1] && Enable;

endmodule