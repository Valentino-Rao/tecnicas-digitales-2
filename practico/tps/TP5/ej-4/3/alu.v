module alu #(parameter N = 8) (
    input  logic [N-1:0] A,
    input  logic [N-1:0] B,
    input  logic [2:0]   S,    // S[2]=S2, S[1]=S1, S[0]=S0
    input  logic         Cin,
    output logic [N-1:0] F,
    output logic         Cout
);

    logic [N-1:0] Y;
    logic [N:0]   temp_F; // Bit adicional para capturar el acarreo de salida

    always_comb begin
        // Punto 1.a: Selección de entrada Y para la parte aritmética
        case (S[1:0])
            2'b00: Y = {N{1'b0}}; // 0
            2'b01: Y = ~B;         // Complemento a 1 de B
            2'b10: Y = B;        // B
            2'b11: Y = {N{1'b1}}; // Todo 1s (-1 en complemento a 2)
        endcase

        // Multiplexor principal basado en S2
        if (S[2] == 1'b0) begin
            // Operaciones Aritméticas
            temp_F = A + Y + Cin;
            F = temp_F[N-1:0];
            Cout = temp_F[N];
        end else begin
            // Operaciones Lógicas
            Cout = 1'b0; // Acarreo no definido en lógica, forzado a 0
            case (S[1:0])
                2'b00: F = A & B; // AND
                2'b01: F = A | B; // OR
                2'b10: F = A ^ B; // XOR
                2'b11: F = ~A;    // Complemento de A
            endcase
        end
    end

endmodule