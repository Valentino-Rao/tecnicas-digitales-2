module unidad_procesadora #(parameter N = 8) (
    input  logic         clk,
    input  logic [15:0]  control_word, // Palabra de Control de 16 bits (Bits 1 a 16)
    
    // Señales de selección de los Multiplexores y Escritura
    input  logic         Load_Enable,  // Habilita la escritura en la fila de registros
    input  logic         MB_select,    // Selección MUX B
    input  logic         MD_select,    // Selección MUX D
    input  logic         MF_select,    // Selección MUX F
    
    // Entradas externas de datos
    input  logic [N-1:0] Constant_IN,  // Entrada constante al MUX B
    input  logic [N-1:0] Data_in,      // Datos de entrada al MUX D
    
    // Salidas del sistema
    output logic [N-1:0] Address_out,  // Dirección de salida (Conectada al BUS A)
    output logic [N-1:0] Data_out,     // Datos de salida (Conectada a la salida del MUX F)
    
    // Banderas de estado
    output logic         flag_V,       // Overflow (Sobrecarga)
    output logic         flag_S,       // Sign (Signo negativo)
    output logic         flag_Z,       // Zero (Cero)
    output logic         flag_C        // Carry (Acarreo)
);

    // ==========================================
    // CABLES INTERNOS (Buses)
    // ==========================================
    logic [N-1:0] RD1, RD2;
    logic [N-1:0] bus_A, bus_B;
    logic [N-1:0] alu_out, shifter_out;
    logic [N-1:0] mux_F_out, mux_D_out;
    logic         alu_cout;
    logic [2:0]   A_sel, B_sel, D_sel, F_Sel, H_sel;
    logic         F_Cin;

    // ==========================================
    // DESGLOSE DE LA PALABRA DE CONTROL
    // ==========================================
    // El arreglo es [15:0], por lo que el bit menos significativo es [0]
    // Deben ser asignaciones continuas para que reflejen los cambios de control_word.
    assign A_sel = control_word[2:0];      // Bits 0..2 (Selección Bus A)
    assign B_sel = control_word[5:3];      // Bits 3..5 (Selección Bus B)
    assign D_sel = control_word[8:6];      // Bits 6..8 (Selección Reg. Destino)
    assign F_Cin = control_word[9];         // Bit 9 (Cin para la ALU)
    assign F_Sel = control_word[12:10];    // Bits 10..12 (S2, S1, S0 para la ALU)
    assign H_sel = control_word[15:13];    // Bits 13..15 (Selección del Shifter)

    // ==========================================
    // 1. FILA DE REGISTROS (ram3port)
    // ==========================================
    ram3port #(N) reg_file (
        .clk(clk),
        .we3(Load_Enable),
        .A1(A_sel),
        .A2(B_sel),
        .A3(D_sel),
        .D3(mux_D_out),
        .D1(RD1),
        .D2(RD2)
    );

    // ==========================================
    // 2. BUS A Y MUX B
    // ==========================================
    // El Bus A va directo desde la salida 1 del registro[cite: 2]
    assign bus_A = RD1;
    
    // MUX B: Si MB_select=1 pasa Constant_IN, si es 0 pasa el Bus B de registros[cite: 2]
    assign bus_B = MB_select ? Constant_IN : RD2;

    // ==========================================
    // 3. UNIDAD FUNCIONAL: ALU
    // ==========================================
    alu #(N) arithmetic_logic_unit (
        .A(bus_A),
        .B(bus_B),
        .S(F_Sel),
        .Cin(F_Cin),
        .F(alu_out),
        .Cout(alu_cout)
    );

    // ==========================================
    // 4. UNIDAD FUNCIONAL: SHIFTER
    // ==========================================
    // El Shifter recibe el Bus B y la señal H de 3 bits[cite: 2]
    shifter_v3 #(N) shift_unit (
        .D(bus_B),
        .H(H_sel),
        .Y(shifter_out)
    );

    // ==========================================
    // 5. MUX F Y MUX D
    // ==========================================
    // MUX F: Elige entre el resultado del Shifter (1) o la ALU (0)[cite: 2]
    assign mux_F_out = MF_select ? shifter_out : alu_out;

    // MUX D: Elige entre los Datos de entrada (1) o la salida del MUX F (0)[cite: 2]
    assign mux_D_out = MD_select ? Data_in : mux_F_out;

    // ==========================================
    // 6. SALIDAS DE DATOS Y BANDERAS (FLAGS)
    // ==========================================
    assign Address_out = bus_A;     
    assign Data_out    = mux_F_out; 

    // Zero Detect: Z es 1 si toda la salida de la ALU es 0[cite: 2]
    assign flag_Z = (alu_out == '0) ? 1'b1 : 1'b0;
    
    // Bandera de Signo (S): Copia el bit más significativo (MSB) de la ALU
    assign flag_S = alu_out[N-1];
    
    // Bandera de Acarreo (C): Recibe el Cout de la ALU
    assign flag_C = alu_cout;
    
    // Bandera de Desbordamiento (V): Requiere un cálculo avanzado. Por simplicidad se fija en 0.
    assign flag_V = 1'b0; 

endmodule