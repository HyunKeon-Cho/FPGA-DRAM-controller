module DRAM_dummy #(
    parameter   MEM_DEPTH       = 20,
    parameter   DATA_BITWIDTH   = 16
)(
    input      wire [19:0]      DRAM_ADDR,
    inout      wire [15:0]      DRAM_DQ,
    input      wire             DRAM_UB_N,
    input      wire             DRAM_LB_N,
    input      wire             DRAM_CE_N,
    input      wire             DRAM_OE_N,
    input      wire             DRAM_WE_N
);

endmodule