// arm_single_tp8.sv
// TP8 - Tecnicas Digitales II - UTN FRC - 4R2
// Procesador ARM monociclo de Harris & Harris (arm_single.sv, 2013) ampliado.
//
// Todas las lineas cambiadas o agregadas respecto del original llevan [TP8].
//
// Instrucciones originales: ADD, SUB, AND, ORR (con S y condicion), LDR, STR, B
// Agregados de la catedra (punto 2):
//   CMP  rn, op2       cmd = 1010, S = 1. Resta como SUB y actualiza NZCV,
//                      pero no escribe el registro destino (senal NoWrite).
//   Shifter            El operando registro (Rm) de las instrucciones de
//                      procesamiento de datos pasa por un desplazador:
//                        op2 = Rm <sh> #shamt5
//                        Instr[11:7] = shamt5, Instr[6:5] = sh
//                        sh = 00 LSL, 01 LSR, 10 ASR, 11 ROR
//                      Para que LSL/LSR/ASR/ROR existan como instrucciones
//                      sueltas se agrega MOV (cmd = 1101): la ALU deja pasar
//                      SrcB, que ya viene desplazado. Asi lo define ARM:
//                        LSL rd, rm, #n  ==  MOV rd, rm, LSL #n
// Instrucciones elegidas (punto 3):
//   EOR  rd, rn, op2   cmd = 0001. OR exclusiva en la ALU (ALUControl = 100).
//   LDRB rd, [rn,#imm] Op = 01, L = 1, B = Funct[2] = 1. Lee la palabra de la
//                      memoria, elige el byte con ALUResult[1:0] (little
//                      endian) y lo extiende con ceros (senal ByteLoad).
//
// Limitaciones (iguales al libro): el inmediato de 8 bits no se rota
// (Instr[11:8] = rot se ignora), no hay desplazamiento por registro
// (Instr[4] = 1) y el carry de salida del shifter no se lleva al flag C.

// ---------------------------------------------------------------------------
// Sistema completo: procesador + memorias
// ---------------------------------------------------------------------------
module top #(parameter MEMFILE = "memfile.dat")           // [TP8] programa a cargar
           (input  logic        clk, reset,
            output logic [31:0] WriteData, DataAdr,
            output logic        MemWrite);

  logic [31:0] PC, Instr, ReadData;

  arm arm(clk, reset, PC, Instr, MemWrite, DataAdr,
          WriteData, ReadData);
  imem #(MEMFILE) imem(PC, Instr);                      // [TP8]
  dmem dmem(clk, MemWrite, DataAdr, WriteData, ReadData);
endmodule

module dmem(input  logic        clk, we,
            input  logic [31:0] a, wd,
            output logic [31:0] rd);

  logic [31:0] RAM[63:0];

  assign rd = RAM[a[31:2]]; // word aligned

  always_ff @(posedge clk)
    if (we) RAM[a[31:2]] <= wd;
endmodule

module imem #(parameter MEMFILE = "memfile.dat")          // [TP8]
            (input  logic [31:0] a,
             output logic [31:0] rd);

  logic [31:0] RAM[63:0];

  initial
      $readmemh(MEMFILE, RAM);                          // [TP8]

  assign rd = RAM[a[31:2]]; // word aligned
endmodule

// ---------------------------------------------------------------------------
// Procesador
// ---------------------------------------------------------------------------
module arm(input  logic        clk, reset,
           output logic [31:0] PC,
           input  logic [31:0] Instr,
           output logic        MemWrite,
           output logic [31:0] ALUResult, WriteData,
           input  logic [31:0] ReadData);

  logic [3:0] ALUFlags;
  logic       RegWrite,
              ALUSrc, MemtoReg, PCSrc;
  logic [1:0] RegSrc, ImmSrc;
  logic [2:0] ALUControl;                               // [TP8] 2 -> 3 bits
  logic       ByteLoad;                                 // [TP8] LDRB

  controller c(clk, reset, Instr[31:12], ALUFlags,
               RegSrc, RegWrite, ImmSrc,
               ALUSrc, ALUControl,
               MemWrite, MemtoReg, PCSrc, ByteLoad);    // [TP8]
  datapath dp(clk, reset,
              RegSrc, RegWrite, ImmSrc,
              ALUSrc, ALUControl,
              MemtoReg, PCSrc, ByteLoad,                // [TP8]
              ALUFlags, PC, Instr,
              ALUResult, WriteData, ReadData);
endmodule

// ---------------------------------------------------------------------------
// Unidad de control
// ---------------------------------------------------------------------------
module controller(input  logic         clk, reset,
                  input  logic [31:12] Instr,
                  input  logic [3:0]   ALUFlags,
                  output logic [1:0]   RegSrc,
                  output logic         RegWrite,
                  output logic [1:0]   ImmSrc,
                  output logic         ALUSrc,
                  output logic [2:0]   ALUControl,      // [TP8] 3 bits
                  output logic         MemWrite, MemtoReg,
                  output logic         PCSrc,
                  output logic         ByteLoad);       // [TP8]

  logic [1:0] FlagW;
  logic       PCS, RegW, MemW;
  logic       NoWrite;                                  // [TP8] CMP

  decode dec(Instr[27:26], Instr[25:20], Instr[15:12],
             FlagW, PCS, RegW, MemW,
             MemtoReg, ALUSrc, ImmSrc, RegSrc, ALUControl,
             NoWrite, ByteLoad);                        // [TP8]
  condlogic cl(clk, reset, Instr[31:28], ALUFlags,
               FlagW, PCS, RegW, MemW, NoWrite,         // [TP8]
               PCSrc, RegWrite, MemWrite);
endmodule

module decode(input  logic [1:0] Op,
              input  logic [5:0] Funct,
              input  logic [3:0] Rd,
              output logic [1:0] FlagW,
              output logic       PCS, RegW, MemW,
              output logic       MemtoReg, ALUSrc,
              output logic [1:0] ImmSrc, RegSrc,
              output logic [2:0] ALUControl,            // [TP8] 3 bits
              output logic       NoWrite,               // [TP8] CMP
              output logic       ByteLoad);             // [TP8] LDRB

  logic [10:0] controls;                                // [TP8] 10 -> 11 bits
  logic        Branch, ALUOp;

  // Decodificador principal
  // controls = {RegSrc, ImmSrc, ALUSrc, MemtoReg, RegW, MemW, Branch, ALUOp, ByteLoad}
  always_comb
    casex(Op)
                            // Procesamiento de datos con inmediato
      2'b00: if (Funct[5])  controls = 11'b00_00_1_0_1_0_0_1_0;
                            // Procesamiento de datos con registro (desplazado)
             else           controls = 11'b00_00_0_0_1_0_0_1_0;
      2'b01: if (Funct[0]) begin
               if (Funct[2])                            // [TP8] bit B = 1
                            // LDRB                        [TP8]
                            controls = 11'b00_01_1_1_1_0_0_0_1;
               else
                            // LDR
                            controls = 11'b00_01_1_1_1_0_0_0_0;
             end
                            // STR
             else           controls = 11'b10_01_1_1_0_1_0_0_0;
                            // B
      2'b10:                controls = 11'b01_10_1_0_0_0_1_0_0;
                            // No implementada
      default:              controls = 11'bx;
    endcase

  assign {RegSrc, ImmSrc, ALUSrc, MemtoReg,
          RegW, MemW, Branch, ALUOp, ByteLoad} = controls;    // [TP8]

  // Decodificador de la ALU
  always_comb
    if (ALUOp) begin                 // que instruccion de proc. de datos?
      NoWrite = 1'b0;                                   // [TP8]
      case(Funct[4:1])
        4'b0100: ALUControl = 3'b000; // ADD
        4'b0010: ALUControl = 3'b001; // SUB
        4'b0000: ALUControl = 3'b010; // AND
        4'b1100: ALUControl = 3'b011; // ORR
        4'b0001: ALUControl = 3'b100; // EOR                       [TP8]
        4'b1101: ALUControl = 3'b101; // MOV / LSL / LSR / ASR / ROR [TP8]
        4'b1010: begin                // CMP: resta sin escribir rd  [TP8]
                   ALUControl = 3'b001;
                   NoWrite    = 1'b1;
                 end
        default: ALUControl = 3'bx;   // no implementada
      endcase
      // actualiza flags si S = 1
      // (C y V solo en instrucciones aritmeticas: ADD, SUB y CMP)
      FlagW[1]      = Funct[0]; // FlagW[1] = bit S
      FlagW[0]      = Funct[0] &
        (ALUControl == 3'b000 | ALUControl == 3'b001);  // [TP8]
    end else begin
      ALUControl = 3'b000; // suma para las que no son de proc. de datos
      FlagW      = 2'b00;  // no actualiza flags
      NoWrite    = 1'b0;                                // [TP8]
    end

  // Logica del PC
  assign PCS  = ((Rd == 4'b1111) & RegW) | Branch;
endmodule

module condlogic(input  logic       clk, reset,
                 input  logic [3:0] Cond,
                 input  logic [3:0] ALUFlags,
                 input  logic [1:0] FlagW,
                 input  logic       PCS, RegW, MemW,
                 input  logic       NoWrite,            // [TP8]
                 output logic       PCSrc, RegWrite, MemWrite);

  logic [1:0] FlagWrite;
  logic [3:0] Flags;
  logic       CondEx;

  flopenr #(2)flagreg1(clk, reset, FlagWrite[1],
                       ALUFlags[3:2], Flags[3:2]);
  flopenr #(2)flagreg0(clk, reset, FlagWrite[0],
                       ALUFlags[1:0], Flags[1:0]);

  // las escrituras dependen de la condicion
  condcheck cc(Cond, Flags, CondEx);
  assign FlagWrite = FlagW & {2{CondEx}};
  assign RegWrite  = RegW  & CondEx & ~NoWrite;         // [TP8] CMP no escribe
  assign MemWrite  = MemW  & CondEx;
  assign PCSrc     = PCS   & CondEx;
endmodule

module condcheck(input  logic [3:0] Cond,
                 input  logic [3:0] Flags,
                 output logic       CondEx);

  logic neg, zero, carry, overflow, ge;

  assign {neg, zero, carry, overflow} = Flags;
  assign ge = (neg == overflow);

  always_comb
    case(Cond)
      4'b0000: CondEx = zero;             // EQ
      4'b0001: CondEx = ~zero;            // NE
      4'b0010: CondEx = carry;            // CS
      4'b0011: CondEx = ~carry;           // CC
      4'b0100: CondEx = neg;              // MI
      4'b0101: CondEx = ~neg;             // PL
      4'b0110: CondEx = overflow;         // VS
      4'b0111: CondEx = ~overflow;        // VC
      4'b1000: CondEx = carry & ~zero;    // HI
      4'b1001: CondEx = ~(carry & ~zero); // LS
      4'b1010: CondEx = ge;               // GE
      4'b1011: CondEx = ~ge;              // LT
      4'b1100: CondEx = ~zero & ge;       // GT
      4'b1101: CondEx = ~(~zero & ge);    // LE
      4'b1110: CondEx = 1'b1;             // Always
      default: CondEx = 1'bx;             // undefined
    endcase
endmodule

// ---------------------------------------------------------------------------
// Camino de datos
// ---------------------------------------------------------------------------
module datapath(input  logic        clk, reset,
                input  logic [1:0]  RegSrc,
                input  logic        RegWrite,
                input  logic [1:0]  ImmSrc,
                input  logic        ALUSrc,
                input  logic [2:0]  ALUControl,         // [TP8] 3 bits
                input  logic        MemtoReg,
                input  logic        PCSrc,
                input  logic        ByteLoad,           // [TP8]
                output logic [3:0]  ALUFlags,
                output logic [31:0] PC,
                input  logic [31:0] Instr,
                output logic [31:0] ALUResult, WriteData,
                input  logic [31:0] ReadData);

  logic [31:0] PCNext, PCPlus4, PCPlus8;
  logic [31:0] ExtImm, SrcA, SrcB, Result;
  logic [3:0]  RA1, RA2;
  logic [31:0] ShiftedB;                                // [TP8] Rm desplazado
  logic [7:0]  ByteData;                                // [TP8] byte leido
  logic [31:0] ReadDataExt;                             // [TP8] dato a Result

  // logica del proximo PC
  mux2 #(32)  pcmux(PCPlus4, Result, PCSrc, PCNext);
  flopr #(32) pcreg(clk, reset, PCNext, PC);
  adder #(32) pcadd1(PC, 32'b100, PCPlus4);
  adder #(32) pcadd2(PCPlus4, 32'b100, PCPlus8);

  // banco de registros
  mux2 #(4)   ra1mux(Instr[19:16], 4'b1111, RegSrc[0], RA1);
  mux2 #(4)   ra2mux(Instr[3:0], Instr[15:12], RegSrc[1], RA2);
  regfile     rf(clk, RegWrite, RA1, RA2,
                 Instr[15:12], Result, PCPlus8,
                 SrcA, WriteData);
  extend      ext(Instr[23:0], ImmSrc, ExtImm);

  // [TP8] LDRB: elige el byte de la palabra leida y lo extiende con ceros
  bytesel     bsel(ReadData, ALUResult[1:0], ByteData);              // [TP8]
  mux2 #(32)  bytemux(ReadData, {24'b0, ByteData}, ByteLoad,
                      ReadDataExt);                                  // [TP8]
  mux2 #(32)  resmux(ALUResult, ReadDataExt, MemtoReg, Result);      // [TP8]

  // [TP8] shifter sobre el operando registro: Rm <sh> #shamt5
  shifter     sh(WriteData, Instr[11:7], Instr[6:5], ShiftedB);      // [TP8]

  // ALU
  mux2 #(32)  srcbmux(ShiftedB, ExtImm, ALUSrc, SrcB);               // [TP8]
  alu         alu(SrcA, SrcB, ALUControl,
                  ALUResult, ALUFlags);
endmodule

module regfile(input  logic        clk,
               input  logic        we3,
               input  logic [3:0]  ra1, ra2, wa3,
               input  logic [31:0] wd3, r15,
               output logic [31:0] rd1, rd2);

  logic [31:0] rf[14:0];

  // banco de tres puertos: dos lecturas combinacionales y una escritura en
  // el flanco ascendente; R15 se lee como PC+8

  always_ff @(posedge clk)
    if (we3) rf[wa3] <= wd3;

  assign rd1 = (ra1 == 4'b1111) ? r15 : rf[ra1];
  assign rd2 = (ra2 == 4'b1111) ? r15 : rf[ra2];
endmodule

module extend(input  logic [23:0] Instr,
              input  logic [1:0]  ImmSrc,
              output logic [31:0] ExtImm);

  always_comb
    case(ImmSrc)
               // inmediato de 8 bits sin signo
      2'b00:   ExtImm = {24'b0, Instr[7:0]};
               // inmediato de 12 bits sin signo
      2'b01:   ExtImm = {20'b0, Instr[11:0]};
               // desplazamiento de salto de 24 bits en complemento a 2, x4
      2'b10:   ExtImm = {{6{Instr[23]}}, Instr[23:0], 2'b00};
      default: ExtImm = 32'bx; // indefinido
    endcase
endmodule

// [TP8] seleccion de byte para LDRB (little endian, como ARM)
module bytesel(input  logic [31:0] word,
               input  logic [1:0]  sel,
               output logic [7:0]  b);

  always_comb
    case(sel)
      2'b00: b = word[7:0];
      2'b01: b = word[15:8];
      2'b10: b = word[23:16];
      2'b11: b = word[31:24];
    endcase
endmodule

module adder #(parameter WIDTH=8)
              (input  logic [WIDTH-1:0] a, b,
               output logic [WIDTH-1:0] y);

  assign y = a + b;
endmodule

module flopenr #(parameter WIDTH = 8)
                (input  logic             clk, reset, en,
                 input  logic [WIDTH-1:0] d,
                 output logic [WIDTH-1:0] q);

  always_ff @(posedge clk, posedge reset)
    if (reset)   q <= 0;
    else if (en) q <= d;
endmodule

module flopr #(parameter WIDTH = 8)
              (input  logic             clk, reset,
               input  logic [WIDTH-1:0] d,
               output logic [WIDTH-1:0] q);

  always_ff @(posedge clk, posedge reset)
    if (reset) q <= 0;
    else       q <= d;
endmodule

module mux2 #(parameter WIDTH = 8)
             (input  logic [WIDTH-1:0] d0, d1,
              input  logic             s,
              output logic [WIDTH-1:0] y);

  assign y = s ? d1 : d0;
endmodule
