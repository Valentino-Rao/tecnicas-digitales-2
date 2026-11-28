module function_unit #(parameter N = 4) (
    input  logic [N-1:0] A,        // Bus A (Directo a la ALU)
    input  logic [N-1:0] B,        // Bus B (A la ALU y al Shifter)
    input  logic [4:0]   FS,       // FS[4:1]=Control, FS[0]=MF_Select
    output logic [N-1:0] F_out,    // Salida final del MUX F
    output logic         V, C, N_flag, Z // Banderas de estado
);

    logic [N-1:0] alu_out;
    logic [N-1:0] shifter_out;
    logic         alu_cout;

    // Desglose de la señal de 5 bits (FS)
    logic       MF_select;   // 0 = ALU, 1 = Shifter
    logic [2:0] ALU_S;       // Selector principal S2, S1, S0
    logic       ALU_Cin;     // Acarreo de entrada para operaciones aritméticas
    
    // Para el Shifter, reutilizamos algunos bits de FS como "H"
    logic [2:0] H_sel;

    assign MF_select = FS[0];
    assign ALU_S     = FS[3:1];
    assign ALU_Cin   = FS[4];
    assign H_sel     = FS[3:1];

    // 1. Instancia de la ALU (Ejercicio 1)
    alu #(N) arithmetic_logic_unit (
        .A(A),
        .B(B),
        .S(ALU_S),
        .Cin(ALU_Cin),
        .F(alu_out),
        .Cout(alu_cout)
    );

    // Asignación de la bandera C (Cout de la ALU)
    assign C = alu_cout;

    // 2. Instancia de la Unidad de Corrimiento (Ejercicio 3.a)
    shifter_v3 #(N) shift_unit (
        .D(B),
        .H(H_sel),
        .Y(shifter_out)
    );

    // 3. MUX F (Integrado dentro de la Unidad Funcional)
    assign F_out = MF_select ? shifter_out : alu_out;

    // Banderas de estado para el resultado final
    always_comb begin
        N_flag = F_out[N-1];
        Z = (F_out == {N{1'b0}});
        V = 1'b0;
    end

endmodule