// tb_shifter.sv
// TP8 - Prueba exhaustiva del shifter por separado.
// Para 1000 valores de entrada (algunos fijos y el resto pseudoaleatorios),
// los 4 tipos de desplazamiento y los 32 valores de shamt5, compara la salida
// del modulo shifter con un modelo de referencia escrito de otra forma
// (operadores de SystemVerilog y un lazo bit a bit para la rotacion).
// 1000 x 4 x 32 = 128000 casos.

`timescale 1ns/1ps

module tb_shifter();

  logic [31:0] a, y, ref_y;
  logic [4:0]  shamt5;
  logic [1:0]  sh;
  integer      i, s, n, errores, casos, j;

  shifter dut(a, shamt5, sh, y);

  // modelo de referencia
  function automatic logic [31:0] modelo(input logic [31:0] x,
                                         input logic [1:0]  t,
                                         input logic [4:0]  n);
    logic [31:0] r;
    case (t)
      2'b00: r = x << n;
      2'b01: r = x >> n;
      2'b10: r = $signed(x) >>> n;
      2'b11: for (int b = 0; b < 32; b++) r[b] = x[(b + n) % 32];
    endcase
    return r;
  endfunction

  initial
    begin
      errores = 0; casos = 0;
      for (i = 0; i < 1000; i = i + 1) begin
        case (i)
          0: a = 32'h00000000;
          1: a = 32'hFFFFFFFF;
          2: a = 32'h80000000;
          3: a = 32'h00000001;
          4: a = 32'h12345678;
          5: a = 32'hFFFFFF01;
          default: a = $urandom;
        endcase
        for (s = 0; s < 4; s = s + 1)
          for (n = 0; n < 32; n = n + 1) begin
            sh = s; shamt5 = n;
            #1;
            ref_y = modelo(a, sh, shamt5);
            casos = casos + 1;
            if (y !== ref_y) begin
              errores = errores + 1;
              if (errores < 10)
                $display("ERROR a=%h sh=%b shamt=%0d -> %h (esperado %h)",
                         a, sh, shamt5, y, ref_y);
            end
          end
      end
      // algunos ejemplos para el informe
      a = 32'hFFFFFF01;
      for (j = 0; j < 4; j = j + 1) begin
        sh = j; shamt5 = 4; #1;
        $display("EJEMPLO a=%h sh=%b shamt5=%0d -> y=%h", a, sh, shamt5, y);
      end
      $display("%0d casos, %0d errores", casos, errores);
      if (errores == 0) $display("Shifter OK");
      else              $display("Shifter FALLA");
      $finish;
    end
endmodule
