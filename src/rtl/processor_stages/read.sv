`timescale 1ns / 1ps
`include "macros.svh"

// this module reads from the register memory the values needed for the EXECUTION module

module read#(
    parameter A_SIZE = `A_BITS,
    parameter D_SIZE = `D_BITS
)(

    input  logic                            rst,            // active 0
    input  logic                            clk,            // the clock
    input  logic [`INSTRUCTION_LENGHT-1:0]   ir,             // the input instruction
    
    
    // to regs
    output logic [`REG_OPCODE_LENGHT:0]     src1,
    output logic [`REG_OPCODE_LENGHT:0]     src2,
    output logic [`REG_OPCODE_LENGHT:0]     dest,

    // from regs
    input  logic [D_SIZE-1:0]               op1,
    input  logic [D_SIZE-1:0]               op2,

    // to EXECUTE stage (registered)
    output logic [D_SIZE-1:0]               op1_q,
    output logic [D_SIZE-1:0]               op2_q,
    output logic [`REG_OPCODE_LENGHT:0]     dest_q,

    // to EXECUTE if jump 
    output logic [2:0]       jmp_cond_q,
    output logic [5:0]     jmp_offset_q,

);

    logic [2:0] jmp_cond;
    logic [5:0] jmp_offset;
    
     always_comb begin
        src1 = '0;
        src2 = '0;
        dest = '0;

        case (ir[15:14])
            2'b00: case (ir[15:9])
                `ADD, `ADDF, `SUB, `SUBF,
                `AND, `OR, `XOR, `NAND, `NOR, `NXOR: begin
                    src1 = ir[8:6];
                    src2 = ir[5:3];
                    dest = ir[2:0];
                end

                `SHIFTR, `SHIFTRA, `SHIFTL: begin
                    src1 = ir[8:6];   // src == dest
                    dest = ir[8:6];
                    // shift amount comes from the immediate, handled in EXECUTE
                end

                default: ;
            endcase

            2'b10: case (ir[15:11])
                `LOAD, `LOADC: begin 
                    src1 = ir[10:8]; 
                end

                `STORE: begin 
                    src1 = ir[10:8];
                    src2 = ir[2:0]; 
                end
                default: ;
            endcase

            2'b11: case (ir[15:12])
                `JMP: begin
                    src1 = [2:0]; 
                end

                `JMPR: begin
                    jump_offset = ir[5:0]; 
                end

                `JMPCOND: begin 
                    src1 = ir[8:6];
                    src2 = ir[2:0];
                    jmp_cond = [11:9];
                end

                `JMPRCOND: begin 
                    src1 = ir[8:6]; 
                    jump_offset = ir[5:0];
                    jmp_cond = [11:9];
                end

                default: ;
            endcase

            default: ;
        endcase
    end

    always_ff @(posedge clk) begin
        if (!rst) begin
            op1_q  <= '0;
            op2_q  <= '0;
            dest_q <= '0;
        end else begin
            op1_q  <= op1;   // regs outputs are already valid combinationally
            op2_q  <= op2;
            dest_q <= dest;
            jmp_offset_q <= jmp_offset;
            jmp_cond_q <= jmp_cond;
        end
    end


endmodule


