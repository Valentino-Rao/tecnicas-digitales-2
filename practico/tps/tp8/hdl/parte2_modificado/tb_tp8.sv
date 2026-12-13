// tb_tp8.sv
// TP8 - Testbench del procesador ARM monociclo ampliado (punto 4).
//
// El testbench del libro solo mira una escritura (100 <- 7). Aca se cambio
// por un "scoreboard": el archivo EXPFILE tiene la lista, en orden, de TODAS
// las escrituras a memoria que el programa tiene que hacer (direccion y dato).
// Cada STR que ejecuta el procesador se compara con la siguiente entrada de
// la lista; cualquier diferencia de direccion o de dato es un error. Como cada
// prueba del programa termina guardando su resultado con un STR, asi se
// verifica CMP, el shifter, EOR y LDRB, y que las instrucciones originales
// sigan andando.
//
// Parametros (se cambian desde la linea de comandos con -P):
//   MEMFILE  programa en hexadecimal (una instruccion por linea)
//   EXPFILE  escrituras esperadas: direccion, dato, direccion, dato, ...
//            terminado en FFFFFFFF
//   VCDFILE  archivo de formas de onda para GTKWave
//
// Ejemplo:
//   iverilog -g2012 -s tb_tp8 -P tb_tp8.MEMFILE=\"memfile3.dat\" ...

`timescale 1ns/1ps

module tb_tp8 #(parameter MEMFILE = "programas/memfile3.dat",
                parameter EXPFILE = "programas/memfile3.exp",
                parameter VCDFILE = "tp8_memfile3.vcd")();

  logic        clk;
  logic        reset;

  logic [31:0] WriteData, DataAdr;
  logic        MemWrite;

  logic [31:0] esperado[0:127];
  integer      n_esperadas, k, errores, ciclo, i;

  // dispositivo bajo prueba, con el programa elegido
  top #(MEMFILE) dut(clk, reset, WriteData, DataAdr, MemWrite);

  initial
    begin
      for (i = 0; i < 128; i = i + 1) esperado[i] = 32'hFFFFFFFF;
      $readmemh(EXPFILE, esperado);
      n_esperadas = 0;
      while (esperado[2*n_esperadas] !== 32'hFFFFFFFF)
        n_esperadas = n_esperadas + 1;
      $display("Programa: %0s  (%0d escrituras esperadas)",
               MEMFILE, n_esperadas);

      $dumpfile(VCDFILE);
      $dumpvars(0, tb_tp8);

      k = 0; errores = 0; ciclo = 0;
      reset <= 1; # 22; reset <= 0;
    end

  // reloj de 10 ns
  always
    begin
      clk <= 1; # 5; clk <= 0; # 5;
    end

  // traza ciclo a ciclo
  always @(negedge clk)
    begin
      ciclo = ciclo + 1;
      $display("TRACE %0d %b %h %h %h %h %b %h %h %b %b %b %b %h %b %h %h",
               ciclo, reset, dut.arm.PC, dut.arm.Instr,
               dut.arm.dp.SrcA, dut.arm.dp.SrcB, dut.arm.c.dec.Branch,
               dut.arm.ALUControl, dut.arm.ALUResult, dut.arm.c.cl.Flags,
               dut.arm.c.cl.CondEx, dut.arm.RegWrite,
               dut.arm.c.NoWrite, dut.arm.WriteData, MemWrite,
               dut.arm.ReadData, dut.arm.dp.Result);
    end

  // scoreboard: cada escritura se compara con la lista esperada
  always @(negedge clk)
    begin
      if (MemWrite) begin
        if (k >= n_esperadas) begin
          $display("ERROR escritura de mas: M[%h] <- %h", DataAdr, WriteData);
          errores = errores + 1;
        end else if (DataAdr === esperado[2*k] &&
                     WriteData === esperado[2*k+1]) begin
          $display("OK    %2d: M[%h] <- %h", k+1, DataAdr, WriteData);
        end else begin
          $display("ERROR %2d: M[%h] <- %h   (se esperaba M[%h] <- %h)",
                   k+1, DataAdr, WriteData, esperado[2*k], esperado[2*k+1]);
          errores = errores + 1;
        end
        k = k + 1;
        if (k >= n_esperadas) begin
          if (errores == 0) $display("Simulation succeeded");
          else              $display("Simulation failed (%0d errores)", errores);
          #5 $finish;
        end
      end
    end

  // tiempo maximo
  initial
    begin
      #5000;
      $display("Simulation failed (timeout, %0d escrituras)", k);
      $finish;
    end
endmodule
