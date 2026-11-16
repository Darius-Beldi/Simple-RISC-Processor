`timescale 1ns / 1ps
`include "macros.svh"

module seq_core #(
    parameter A_SIZE = `A_BITS,
    parameter D_SIZE = `D_BITS
)(
    input  logic              rst,   // active 0
    input  logic              clk,
    output logic [A_SIZE-1:0] pc,
    input  logic [15:0]       instruction,
    output logic              read,  // active 1
    output logic              write, // active 1
    output logic [A_SIZE-1:0] address,
    input  logic [D_SIZE-1:0] data_in,
    output logic [D_SIZE-1:0] data_out
);
    logic [D_SIZE-1:0] R [0:`REGISTER_COUNT-1];
    logic halted;

    wire [2:0] op0 = instruction[8:6];
    wire [2:0] op1 = instruction[5:3];
    wire [2:0] op2 = instruction[2:0];
    wire [5:0] val = instruction[5:0];

    wire [2:0] mem_op0   = instruction[10:8];
    wire [2:0] mem_op1   = instruction[2:0];
    wire [7:0] mem_const = instruction[7:0];

    wire [2:0] jmp_op0   = instruction[2:0];
    wire [5:0] jmp_off   = instruction[5:0];
    wire [2:0] jmpc_cond = instruction[11:9];
    wire [2:0] jmpc_op0  = instruction[8:6];
    wire [2:0] jmpc_op1  = instruction[2:0];

    wire [A_SIZE-1:0] rel_target = pc + A_SIZE'($signed(jmp_off));

    // ---------- data memory interface (combinational) ----------
    always_comb begin
        read     = 1'b0;
        write    = 1'b0;
        address  = '0;
        data_out = '0;
        if (!halted && instruction[15:14] == 2'b10) begin
            case (instruction[15:11])
                `LOAD: begin
                    read    = 1'b1;
                    address = R[mem_op1][A_SIZE-1:0];
                end
                `STORE: begin
                    write    = 1'b1;
                    address  = R[mem_op0][A_SIZE-1:0];
                    data_out = R[mem_op1];
                end
                default: ;
            endcase
        end
    end

    // ---------- registers / pc ----------
    always_ff @(posedge clk or negedge rst) begin
        if (!rst) begin
            for (int k = 0; k < `REGISTER_COUNT; k++) R[k] <= '0;
            pc     <= '0;
            halted <= 1'b0;
        end else if (!halted) begin
            pc <= pc + 1'b1;                       // default, overridden by jumps
            case (instruction[15:14])
                2'b01: if (instruction == `HALT) begin
                           halted <= 1'b1;
                           pc     <= pc;           // stay on HALT
                       end

                2'b00: case (instruction[15:9])
                    `ADD, `ADDF  : R[op0] <= R[op1] + R[op2];
                    `SUB, `SUBF  : R[op0] <= R[op1] - R[op2];
                    `AND         : R[op0] <= R[op1] &  R[op2];
                    `OR          : R[op0] <= R[op1] |  R[op2];
                    `XOR         : R[op0] <= R[op1] ^  R[op2];
                    `NAND        : R[op0] <= ~(R[op1] & R[op2]);
                    `NOR         : R[op0] <= ~(R[op1] | R[op2]);
                    `NXOR        : R[op0] <= ~(R[op1] ^ R[op2]);
                    `SHIFTR      : R[op0] <= R[op0] >> val;
                    `SHIFTRA     : R[op0] <= $signed(R[op0]) >>> val;
                    `SHIFTL      : R[op0] <= R[op0] << val;
                    default      : ;
                endcase

                2'b10: case (instruction[15:11])
                    `LOAD  : R[mem_op0] <= data_in;
                    `LOADC : R[mem_op0] <= {R[mem_op0][D_SIZE-1:8], mem_const};
                    default: ;   // STORE handled combinationally
                endcase

                2'b11: case (instruction[15:12])
                    `JMP  : pc <= R[jmp_op0][A_SIZE-1:0];
                    `JMPR : pc <= rel_target;
                    `JMPCOND: case (jmpc_cond)
                        `N  : if ($signed(R[jmpc_op0]) <  0) pc <= R[jmpc_op1][A_SIZE-1:0];
                        `NN : if ($signed(R[jmpc_op0]) >= 0) pc <= R[jmpc_op1][A_SIZE-1:0];
                        `Z  : if (R[jmpc_op0] == 0)          pc <= R[jmpc_op1][A_SIZE-1:0];
                        `NZ : if (R[jmpc_op0] != 0)          pc <= R[jmpc_op1][A_SIZE-1:0];
                        default: ;
                    endcase
                    `JMPRCOND: case (jmpc_cond)
                        `N  : if ($signed(R[jmpc_op0]) <  0) pc <= rel_target;
                        `NN : if ($signed(R[jmpc_op0]) >= 0) pc <= rel_target;
                        `Z  : if (R[jmpc_op0] == 0)          pc <= rel_target;
                        `NZ : if (R[jmpc_op0] != 0)          pc <= rel_target;
                        default: ;
                    endcase
                    default: ;
                endcase
            endcase
        end
    end
endmodule