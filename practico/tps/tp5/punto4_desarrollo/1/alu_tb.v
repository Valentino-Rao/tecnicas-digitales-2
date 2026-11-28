`timescale 1ns/1ps

module ej_4_1_tb; // Los nombres de módulo no pueden tener guiones, usamos guiones bajos

    localparam N = 8;

    // Señales de conexión al DUT
    logic [N-1:0] A;
    logic [N-1:0] B;
    logic [2:0]   S;
    logic         Cin;
    logic [N-1:0] F;
    logic         Cout;

    int errores = 0;

    // Instancia de tu ALU
    alu #(N) dut (
        .A(A),
        .B(B),
        .S(S),
        .Cin(Cin),
        .F(F),
        .Cout(Cout)
    );

    // Tarea de verificación automática
    task automatic check(input logic [N-1:0] exp_F, input logic exp_Cout, input string operacion);
        #1; // Retardo de 1ns para dejar que la lógica combinacional se asiente
        if (F !== exp_F || Cout !== exp_Cout) begin
            $display("FALLO [%s]: F=%d Cout=%b | Esperado: F=%d Cout=%b (t=%0t)",
                     operacion, F, Cout, exp_F, exp_Cout, $time);
            errores++;
        end else begin
            $display("OK    [%s]: F=%d Cout=%b", operacion, F, Cout);
        end
    endtask

    initial begin
        // Configuración para visualizar ondas en GTKWave[cite: 3]
        $dumpfile("ondas.vcd");
        $dumpvars(0, ej_4_1_tb);

        // Valores fijos de prueba en decimal (A = 10, B = 3)
        A = 8'd10; 
        B = 8'd3;

        $display("\n--- INICIANDO PRUEBAS ARITMETICAS (S[2] = 0) ---");
        
        // S = 000 (Y = 0) -> F = A + 0 + Cin
        S = 3'b000; Cin = 0; check(8'd10, 1'b0, "Transferencia (A)");
        S = 3'b000; Cin = 1; check(8'd11, 1'b0, "Incremento (A + 1)");

        // S = 001 (Y = ~B) -> F = A + ~B + Cin (Resta si Cin=1)
        // 10 - 3 = 7. El Cout será 1 indicando que el resultado es positivo.
        S = 3'b001; Cin = 1; check(8'd7, 1'b1, "Resta (A - B)");

        // S = 010 (Y = B) -> F = A + B + Cin (Suma)
        // 10 + 3 = 13
        S = 3'b010; Cin = 0; check(8'd13, 1'b0, "Suma (A + B)");

        // S = 011 (Y = Todo 1s / -1) -> F = A - 1 + Cin
        // 10 - 1 = 9
        S = 3'b011; Cin = 0; check(8'd9, 1'b1, "Decremento (A - 1)");


        $display("\n--- INICIANDO PRUEBAS LOGICAS (S[2] = 1) ---");
        Cin = 0; // El acarreo no influye en lógica, lo fijamos en 0 por limpieza
        
        // S = 100 (AND) -> 1010 AND 0011 = 0010 (2)
        S = 3'b100; check(8'd2, 1'b0, "A AND B");

        // S = 101 (OR) -> 1010 OR 0011 = 1011 (11)
        S = 3'b101; check(8'd11, 1'b0, "A OR B");

        // S = 110 (XOR) -> 1010 XOR 0011 = 1001 (9)
        S = 3'b110; check(8'd9, 1'b0, "A XOR B");

        // S = 111 (Complemento de A) -> NOT 00001010 = 11110101 (245)
        S = 3'b111; check(8'd245, 1'b0, "NOT A");

        $display("\n-------------------------------------------");
        if (errores == 0)
            $display("*** TODOS LOS CASOS PASARON CORRECTAMENTE ***"); //[cite: 3]
        else
            $display("*** %0d CASO(S) FALLARON ***", errores);
        $display("-------------------------------------------\n");

        $finish;
    end

endmodule