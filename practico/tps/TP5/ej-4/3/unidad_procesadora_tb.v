`timescale 1ns/1ps

module tb_unidad_procesadora;

    localparam N = 8;
    localparam R0 = 3'd0;
    localparam R1 = 3'd1;
    localparam R2 = 3'd2;
    localparam R3 = 3'd3;

    // Entradas
    logic         clk;
    logic [15:0]  control_word;
    logic         Load_Enable;
    logic         MB_select;
    logic         MD_select;
    logic         MF_select;
    logic [N-1:0] Constant_IN;
    logic [N-1:0] Data_in;

    // Salidas
    logic [N-1:0] Address_out;
    logic [N-1:0] Data_out;
    logic         flag_V, flag_S, flag_Z, flag_C;

    // Instancia de la Unidad Procesadora
    unidad_procesadora #(N) dut (
        .clk(clk),
        .control_word(control_word),
        .Load_Enable(Load_Enable),
        .MB_select(MB_select),
        .MD_select(MD_select),
        .MF_select(MF_select),
        .Constant_IN(Constant_IN),
        .Data_in(Data_in),
        .Address_out(Address_out),
        .Data_out(Data_out),
        .flag_V(flag_V),
        .flag_S(flag_S),
        .flag_Z(flag_Z),
        .flag_C(flag_C)
    );

    // Generador de reloj
    initial clk = 1'b0;
    always #5 clk = ~clk;

    // Inicialización del banco de pruebas
    task automatic init_signals;
        begin
            control_word = 16'b0;
            Load_Enable  = 1'b0;
            MB_select    = 1'b0;
            MD_select    = 1'b0;
            MF_select    = 1'b0;
            Constant_IN  = {N{1'b0}};
            Data_in      = {N{1'b0}};
        end
    endtask

    initial begin
        $dumpfile("ondas.vcd");
        $dumpvars(0, tb_unidad_procesadora);

        init_signals();
        #10;

        $display("\n--- INICIANDO PRUEBA DE LA UNIDAD PROCESADORA ---");

        // PASO 1: cargar 5 en R1
        // D_sel = R1 (001), el resto de los campos queda en 0
        control_word = 16'b000_000_0_001_000_000;
        Data_in = 8'd5;
        MD_select = 1'b1;    // MUX D deja pasar Data_in
        Load_Enable = 1'b1;   // habilita escritura en el banco de registros
        #10;

        // PASO 2: cargar 10 en R2
        control_word = 16'b000_000_0_010_000_000;
        Data_in = 8'd10;
        #10;

        // PASO 3: sumar R1 + R2 y guardar resultado en R3
        // A_sel = R1 (001), B_sel = R2 (010), D_sel = R3 (011), F_sel = Suma (010)
        control_word = 16'b000_010_0_011_010_001;
        MD_select = 1'b0;    // MUX D recibe el resultado de la ALU/shifter
        MF_select = 1'b0;    // MUX F recibe la salida de la ALU
        MB_select = 1'b0;    // MUX B recibe el registro
        Load_Enable = 1'b1;
        #10;

        // PASO 4: leer R3 en el bus de salida para verificar el resultado
        control_word = 16'b000_000_0_000_000_011;
        Load_Enable = 1'b0;   // deshabilita escritura
        #10;

        $display("Valor en Bus A (R3 calculado): %0d (Esperado: 15)", Address_out);
        $display("-------------------------------------------------\n");

        #20 $finish;
    end
endmodule