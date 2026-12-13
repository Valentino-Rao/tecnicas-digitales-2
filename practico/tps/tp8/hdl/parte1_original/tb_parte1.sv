// tb_parte1.sv
// TP8 - Tecnicas Digitales II - Puntos 1 y 2
// Testbench del procesador ARM monociclo ORIGINAL (Harris & Harris).
//
// Es el mismo testbench del libro (modulo "testbench" de arm_single.sv),
// con tres agregados que no cambian el criterio de exito:
//   1. Vuelca las formas de onda a tp8_parte1.vcd (para GTKWave).
//   2. Imprime, en cada flanco descendente, una linea "TRACE" con las senales
//      de la Tabla 1 del ejercicio (PC, Instr, SrcA, SrcB, Branch, ALUResult,
//      Flags, CondEx, WriteData, MemWrite, ReadData).
//   3. Corta la simulacion por tiempo si nunca se escribe la direccion 100.
//
// Se compila junto con arm_single.sv y alu.sv eligiendo este modulo como raiz:
//   iverilog -g2012 -s tb_parte1 -o parte1.vvp arm_single.sv alu.sv tb_parte1.sv

`timescale 1ns/1ps

module tb_parte1();

  logic        clk;
  logic        reset;

  logic [31:0] WriteData, DataAdr;
  logic        MemWrite;
  integer      ciclo;

  // dispositivo bajo prueba
  top dut(clk, reset, WriteData, DataAdr, MemWrite);

  // reset durante los primeros 22 ns (igual que el libro)
  initial
    begin
      $dumpfile("tp8_parte1.vcd");
      $dumpvars(0, tb_parte1);
      ciclo = 0;
      reset <= 1; # 22; reset <= 0;
    end

  // reloj de 10 ns
  always
    begin
      clk <= 1; # 5; clk <= 0; # 5;
    end

  // traza ciclo a ciclo (Tabla 1)
  always @(negedge clk)
    begin
      ciclo = ciclo + 1;
      $display("TRACE %0d %b %h %h %h %h %b %h %b %b %h %b %h",
               ciclo, reset, dut.arm.PC, dut.arm.Instr,
               dut.arm.dp.SrcA, dut.arm.dp.SrcB, dut.arm.c.dec.Branch,
               dut.arm.ALUResult, dut.arm.c.cl.Flags, dut.arm.c.cl.CondEx,
               dut.arm.WriteData, MemWrite, dut.arm.ReadData);
    end

  // verificacion (criterio del libro)
  always @(negedge clk)
    begin
      if(MemWrite) begin
        if(DataAdr === 100 & WriteData === 7) begin
          $display("Simulation succeeded");
          #5 $finish;
        end else if (DataAdr !== 96) begin
          $display("Simulation failed");
          #5 $finish;
        end
      end
    end

  // tiempo maximo
  initial
    begin
      #2000;
      $display("Simulation failed (timeout)");
      $finish;
    end
endmodule
