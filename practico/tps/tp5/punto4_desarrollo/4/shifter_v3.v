module shifter_v3 #(parameter N = 8) (
    input  logic [N-1:0] D,
    input  logic [2:0]   H,
    output logic [N-1:0] Y
);

    always_comb begin
        case (H)
            3'b000: Y = D;                         // Sin Corrimiento (F = A)
            3'b001: Y = { D[N-2:0], 1'b0 };        // SHL: Corrimiento a la izquierda
            3'b010: Y = { D[N-1], D[N-1:1] };      // SHR: Corrimiento a la derecha
            3'b011: Y = '0;                        // Bus = 0 (Forzar ceros)
            3'b100: Y = D;                         // Sin Corrimiento
            3'b101: Y = { D[N-2:0], D[N-1] };      // ROL: Rotación a la izquierda
            3'b110: Y = { D[0], D[N-1:1] };        // ROR: Rotación a la derecha
            3'b111: Y = D;                         // Sin Corrimiento
        endcase
    end

endmodule