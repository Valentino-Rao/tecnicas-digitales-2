module ram3port #(parameter N = 8) (
    input  logic         clk,
    input  logic         we3,
    input  logic [2:0]   A1,    // Dirección de lectura del Puerto 1
    input  logic [2:0]   A2,    // Dirección de lectura del Puerto 2
    input  logic [2:0]   A3,    // Dirección de escritura del Puerto 3
    input  logic [N-1:0] D3,    // Datos entrantes a escribir
    output logic [N-1:0] D1,    // Datos salientes del Puerto 1
    output logic [N-1:0] D2     // Datos salientes del Puerto 2
);

    // Banco de 8 registros de N bits
    logic [N-1:0] ram [7:0];

    // Inicializamos la RAM en 0
    initial begin
        for (int i = 0; i < 8; i++) begin
            ram[i] = '0;
        end
    end

    // Escritura sincrónica (Ocurre solo en el flanco ascendente del reloj)
    always_ff @(posedge clk) begin
        // Solo escribe si we3 está encendido Y la dirección destino NO es R0
        if (we3 && (A3 != 3'b000)) begin
            ram[A3] <= D3;
        end
    end

    // Lectura combinacional (Ocurre instantáneamente)
    // Si se pide la dirección 000, forzamos la salida a ceros
    assign D1 = (A1 == 3'b000) ? '0 : ram[A1];
    assign D2 = (A2 == 3'b000) ? '0 : ram[A2];

endmodule