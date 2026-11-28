module datapath #(parameter N = 4) (
    input  logic         clk,
    input  logic [15:0]  control,  // Palabra de control de 16 bits
    input  logic [N-1:0] datain,   // Datos de entrada desde el testbench
    output logic [3:0]   flags,    // Banderas {V, C, N, Z}
    output logic [N-1:0] dataout   // Salida de datos del procesador
);

    // ==========================================
    // 1. DESGLOSE DE LA PALABRA DE CONTROL
    // ==========================================
    logic [2:0] H_sel;  // Control del Shifter
    logic [3:0] F_sel;  // Control de la ALU {Cin, S2, S1, S0}
    logic [2:0] D_sel;  // Dirección de destino (Escritura)
    logic [2:0] B_sel;  // Dirección Bus B
    logic [2:0] A_sel;  // Dirección Bus A

    assign H_sel = control[15:13];
    assign F_sel = control[12:9];
    assign D_sel = control[8:6];
    assign B_sel = control[5:3];
    assign A_sel = control[2:0];

    // Cables internos
    logic [N-1:0] bus_A, bus_B, func_out, mux_D_out;
    logic [4:0]   FS; 
    logic         V, C, N_flag, Z;

    // ==========================================
    // 2. LÓGICA DE CONTROL DE LOS MULTIPLEXORES
    // ==========================================
    // MUX D: Si la ALU intenta hacer "Transferencia de A" (0000) pero A es R0 (000), 
    // significa que tu programa quiere cargar un dato externo (datain).
    logic MD_select;
    logic Load_Enable;
    assign MD_select = (F_sel == 4'b0000 && A_sel == 3'b000) ? 1'b1 : 1'b0;
    assign Load_Enable = (D_sel != 3'b000) ? 1'b1 : 1'b0;

    // Adaptación a la "Function Unit": Convertimos H_sel y F_sel en la señal unificada FS de 5 bits
    always_comb begin
        if (H_sel != 3'b000) begin
            // Si hay comando de Shifter, MUX F elige Shifter (FS[0]=1)
            FS[0]   = 1'b1;
            FS[3:1] = H_sel;
            FS[4]   = 1'b0;
        end else begin
            // Si H es 000, MUX F elige ALU (FS[0]=0)
            FS[0]   = 1'b0;
            FS[4]   = F_sel[3];    // Cin
            FS[3:1] = F_sel[2:0];  // S2, S1, S0
        end
    end

    // ==========================================
    // 3. ARCHIVO DE REGISTROS (Ejercicio 3.b)
    // ==========================================
    ram3port #(N) reg_file (
        .clk(clk),
        .we3(Load_Enable),
        .A1(A_sel),
        .A2(B_sel),
        .A3(D_sel),
        .D3(mux_D_out),
        .D1(bus_A),
        .D2(bus_B)
    );

    // ==========================================
    // 4. UNIDAD FUNCIONAL ENCAPSULADA (Ejercicio 4)
    // ==========================================
    // Este bloque ya contiene la ALU, el Shifter y el MUX F internamente
    function_unit #(N) func_unit (
        .A(bus_A),
        .B(bus_B),
        .FS(FS),
        .F_out(func_out),
        .V(V), 
        .C(C), 
        .N_flag(N_flag), 
        .Z(Z)
    );

    // ==========================================
    // 5. MUX D Y ASIGNACIÓN DE SALIDAS
    // ==========================================
    assign mux_D_out = MD_select ? datain : func_out;
    
    // Conexiones finales al exterior
    assign dataout = func_out;
    assign flags   = {V, C, N_flag, Z}; // Empaquetamos las 4 banderas en un solo bus

endmodule