`timescale 1ns/1ps

module tb_ejercicio_4;

    localparam N = 4;

    logic         clk;
    logic [15:0]  control;
    logic [N-1:0] datain;
    
    logic [3:0]   flags;
    logic [N-1:0] dataout;

    // Instancia de tu procesador jerárquico final
    datapath #(N) dut (
        .clk(clk),
        .control(control),
        .datain(datain),
        .flags(flags),
        .dataout(dataout)
    );

    // Generador de Reloj
    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("ondas.vcd");
        $dumpvars(0, tb_ejercicio_4);

        // Estado inicial
        datain  = 0;
        control = 0;

        $display("\n--- INICIANDO PRUEBA DEL DATAPATH (EJERCICIO 4) ---");

        // PASO 1: Cargar el número 5 en el registro R1
        // Palabra de Control: H=000, F=0000(Transf), D=R1(001), B=R0(000), A=R0(000)
        // El auto-MUX detecta A=000 y F=0000, dejando entrar el datain externo
        control = 16'b000_0000_001_000_000;
        datain  = 4'd5;
        #10;
        $display("R1 cargado con el dato externo: %d", datain);

        // PASO 2: Cargar el número 3 en el registro R2
        // D=R2(010)
        control = 16'b000_0000_010_000_000;
        datain  = 4'd3;
        #10;
        $display("R2 cargado con el dato externo: %d", datain);

        // PASO 3: Sumar R1 + R2 y guardar en R3
        // H=000, F=0010(Suma), D=R3(011), B=R2(010), A=R1(001)
        control = 16'b000_0010_011_010_001;
        #10;
        $display("Suma completada (R1 + R2 -> R3)");

        // PASO 4: Leer R3 hacia el bus de salida de datos
        // H=000, F=0000(Transf A), D=R0(000 -> No escribir), B=000, A=R3(011)
        control = 16'b000_0000_000_000_011;
        #10;
        
        $display("Resultado en Dataout (R3): %d (Esperado: 8)", dataout);
        $display("Banderas generadas {V, C, N, Z}: %b", flags);
        $display("---------------------------------------------------\n");

        #10 $finish;
    end

endmodule