`timescale 1ns / 1ps
`include "macros.svh"

// this module keeps the register's values for the READ module
// if we only do a fetch, it returns the 2 registers
// if a write is enabled, we set the flag than the result is stored in 
                //the coresponding register

module regs#(
    parameter A_SIZE = `A_BITS,
    parameter D_SIZE = `D_BITS
)(

    input  logic              rst,  clk,   

    input  logic [`REG_OPCODE_LENGHT:0]        src1, src2,
    input  logic [`REG_OPCODE_LENGHT:0]        dest,

    output logic [D_SIZE-1:0] op1, op2,

    input  logic              we,
    input  logic [15:0]       result 
);

    logic [D_SIZE-1:0] R [0:`REGISTER_COUNT-1];

    assign op1 = R[src1];
    assign op2 = R[src2];

    always_ff @(posedge clk) begin

        if (!rst) begin
            for (int k = 0; k < `REGISTER_COUNT; k++) R[k] <= '0;
        end
        else if(we) begin
            R[dest] <= result; 
        end
    end
endmodule