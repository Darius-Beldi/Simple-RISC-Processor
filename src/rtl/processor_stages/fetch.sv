`timescale 1ns / 1ps
`include "macros.svh"

// this module fetches the instruction and than passes it to the READ module
// also updates the program counter - if the jump_en flag is set, pc = jump_addr



module fetch#(
    parameter A_SIZE = `A_BITS,
    parameter D_SIZE = `D_BITS
)(

    input  logic                            rst,            // active 0
    input  logic                            clk,            // the clock
    input  logic [INSTRUCTION_LENGHT-1:0]   instruction,    // the input instruction
    output logic [A_SIZE-1:0]               pc,             // the returned program counter
    output logic [INSTRUCTION_LENGHT-1:0]   ir              // the outputed pipeline register 


    input  logic        jump_en,       // from EXECUTE
    input  logic [15:0] jump_addr,     // from EXECUTE
);

    always_ff @(posedge clk) begin
        if (!rst) begin
            pc <= '0; ir <= '0; // resets the outputs
        end 
        else begin
            pc <= jump_en ? jump_addr : pc + 1;
            ir <= instruction;
        end
    end



endmodule