// alu_tp8.sv
// TP8 - ALU de 32 bits ampliada (base: ALU original de Harris & Harris).
//
// ALUControl  operacion          usada por
//   000       A + B              ADD, LDR, LDRB, STR, B
//   001       A - B              SUB, CMP
//   010       A AND B            AND
//   011       A OR B             ORR
//   100       A XOR B            EOR                        [TP8]
//   101       B                  MOV, LSL, LSR, ASR, ROR    [TP8]
//
// Flags NZCV: N y Z en todas las operaciones; C y V solo en suma y resta.

module alu(input  logic [31:0] a, b,
           input  logic [2:0]  ALUControl,              // [TP8] 2 -> 3 bits
           output logic [31:0] Result,
           output logic [3:0]  ALUFlags);

  logic        neg, zero, carry, overflow;
  logic [31:0] condinvb;
  logic [32:0] sum;
  logic        arith;                                   // [TP8]

  assign condinvb = ALUControl[0] ? ~b : b;
  assign sum = a + condinvb + ALUControl[0];

  always_comb
    casex (ALUControl)
      3'b00?: Result = sum;                // ADD / SUB
      3'b010: Result = a & b;              // AND
      3'b011: Result = a | b;              // ORR
      3'b100: Result = a ^ b;              // EOR             [TP8]
      3'b101: Result = b;                  // MOV (pasa B)    [TP8]
      default: Result = 32'bx;
    endcase

  assign arith    = (ALUControl[2:1] == 2'b00);         // [TP8] solo ADD/SUB
  assign neg      = Result[31];
  assign zero     = (Result == 32'b0);
  assign carry    = arith & sum[32];
  assign overflow = arith &
                    ~(a[31] ^ b[31] ^ ALUControl[0]) &
                    (a[31] ^ sum[31]);
  assign ALUFlags = {neg, zero, carry, overflow};
endmodule
