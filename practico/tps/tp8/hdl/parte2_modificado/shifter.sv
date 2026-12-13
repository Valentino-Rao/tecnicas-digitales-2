// shifter.sv
// TP8 - Desplazador de 32 bits (descripcion de comportamiento de la catedra,
// filmina "Shifter behavioral description" de Barrel shifter).
//
// sh  operacion  descripcion
// 00  LSL        desplazamiento logico a la izquierda (entran ceros)
// 01  LSR        desplazamiento logico a la derecha (entran ceros)
// 10  ASR        desplazamiento aritmetico a la derecha (se copia el signo)
// 11  ROR        rotacion a la derecha
//
// La sintesis lo implementa como un desplazador logaritmico (de barril):
// cinco niveles de multiplexores de 1, 2, 4, 8 y 16 posiciones.

module shifter(input  logic [31:0] a,
               input  logic [4:0]  shamt5,
               input  logic [1:0]  sh,
               output logic [31:0] y);

  always_comb
    case(sh)
      2'b00: y = a << shamt5;                    // LSL
      2'b01: y = a >> shamt5;                    // LSR
      2'b10: y = {{32{a[31]}}, a} >> shamt5;     // ASR (y = a >>> shamt5)
      2'b11: y = {a, a} >> shamt5;               // ROR
    endcase
endmodule
