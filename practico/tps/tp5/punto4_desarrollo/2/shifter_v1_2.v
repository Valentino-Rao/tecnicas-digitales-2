module shifter_v1 (
    input  logic [3:0] I,
    input  logic [1:0] H,  // Señales de control {H1, H0}
    output logic [3:0] S
);

    always_comb begin
        case(H)
            2'b00: S = I;                  // Transferencia: Salida exacta I3 I2 I1 I0
            2'b01: S = {I[2:0], 1'b0};     // Corrimiento a la izq: I2 I1 I0 0
            2'b10: S = {1'b0, I[3:1]};     // Corrimiento a la der: 0 I3 I2 I1
            2'b11: S = 4'b0000;            // Cero: Salida 0 0 0 0
        endcase
    end

endmodule

module shifter_v2 (
    input  logic [3:0] I,
    input  logic [1:0] H,  // Señales de control {H1, H0}
    output logic [3:0] S
);

    always_comb begin
        case(H)
            2'b00: S = I;                  // Sin rotación: I3 I2 I1 I0
            2'b01: S = {I[2:0], I[3]};     // Rotación 1 bit: I2 I1 I0 I3
            2'b10: S = {I[1:0], I[3:2]};   // Rotación 2 bits: I1 I0 I3 I2
            2'b11: S = {I[0], I[3:1]};     // Rotación 3 bits: I0 I3 I2 I1
        endcase
    end

endmodule