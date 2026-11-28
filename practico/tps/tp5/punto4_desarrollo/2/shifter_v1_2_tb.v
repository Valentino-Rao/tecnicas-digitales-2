`timescale 1ns/1ps

module tb_shifter;

    // Señales de prueba compartidas
    logic [3:0] I;
    logic [1:0] H;
    
    // Salidas independientes para cada versión
    logic [3:0] S1; // Salida de la Versión 1 (Corrimientos)
    logic [3:0] S2; // Salida de la Versión 2 (Rotaciones)

    int errores = 0;

    // Instancia de la Versión 1 (Tabla 1)
    shifter_v1 dut1 (
        .I(I),
        .H(H),
        .S(S1)
    );

    // Instancia de la Versión 2 (Tabla 2)
    shifter_v2 dut2 (
        .I(I),
        .H(H),
        .S(S2)
    );

    // Tarea de verificación automática
    task automatic check(input logic [3:0] exp_S1, input logic [3:0] exp_S2, input string operacion);
        #1; // Retardo para asentar la lógica combinacional
        if (S1 !== exp_S1 || S2 !== exp_S2) begin
            $display("FALLO [%s]: Obtenido S1=%b S2=%b | Esperado S1=%b S2=%b (t=%0t)",
                     operacion, S1, S2, exp_S1, exp_S2, $time);
            errores++;
        end else begin
            $display("OK    [%s]: S1=%b S2=%b", operacion, S1, S2);
        end
    endtask

    initial begin
        // Archivo de ondas para visualizar en GTKWave
        $dumpfile("ondas.vcd");
        $dumpvars(0, tb_shifter);

        // Utilizamos un patrón asimétrico (1011) para notar bien hacia dónde se mueven los bits
        $display("\n--- PROBANDO SHIFTERS CON ENTRADA I = 1011 ---");
        I = 4'b1011; 
        
        // H = 00: Transferencia directa
        // Ambas versiones deben escupir el mismo 1011
        H = 2'b00; 
        check(4'b1011, 4'b1011, "H=00 Transferencia");

        // H = 01: V1 Corrimiento Izq | V2 Rotacion 1 bit
        // V1: 0110 (se cae el 1 superior, entra un 0 inferior)
        // V2: 0111 (el 1 superior da la vuelta y entra por abajo)
        H = 2'b01; 
        check(4'b0110, 4'b0111, "H=01 Desplazamiento/Rotacion Izq");

        // H = 10: V1 Corrimiento Der | V2 Rotacion 2 bits
        // V1: 0101 (entra un 0 por arriba, los bits bajan)
        // V2: 1110 (los dos bits 10 de arriba pasan abajo)
        H = 2'b10; 
        check(4'b0101, 4'b1110, "H=10 Desplazamiento Der / Rotacion 2");

        // H = 11: V1 Cero | V2 Rotacion 3 bits
        // V1: 0000 (borrado total)
        // V2: 1101 (tres bits dan la vuelta)
        H = 2'b11; 
        check(4'b0000, 4'b1101, "H=11 Cero / Rotacion 3");

        // Probamos con un segundo patrón (0110) para asegurar robustez
        $display("\n--- PROBANDO SHIFTERS CON ENTRADA I = 0110 ---");
        I = 4'b0110;
        
        H = 2'b00; check(4'b0110, 4'b0110, "H=00 Transferencia");
        H = 2'b01; check(4'b1100, 4'b1100, "H=01 Desplazamiento/Rotacion Izq");
        H = 2'b10; check(4'b0011, 4'b1001, "H=10 Desplazamiento Der / Rotacion 2");
        H = 2'b11; check(4'b0000, 4'b0011, "H=11 Cero / Rotacion 3");

        $display("\n-------------------------------------------");
        if (errores == 0)
            $display("*** TODOS LOS CASOS PASARON CORRECTAMENTE ***");
        else
            $display("*** %0d CASO(S) FALLARON ***", errores);
        $display("-------------------------------------------\n");

        $finish;
    end

endmodule