module adder_8bit_sync (
    input  logic       clk,
    input  logic       rst_n,
    input  logic [7:0] a_in,
    input  logic [7:0] b_in,
    output logic [8:0] sum_out
);

    logic [7:0] a_ff;
    logic [7:0] b_ff;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            a_ff    <= 8'd0;
            b_ff    <= 8'd0;
            sum_out <= 9'd0;
        end else begin
            a_ff    <= a_in;
            b_ff    <= b_in;
            sum_out <= a_ff + b_ff;
        end
    end

endmodule
