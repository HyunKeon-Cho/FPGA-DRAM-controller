module AHB2SRAM #(
    parameter   MEM_DEPTH       = 20,
    parameter   DATA_BITWIDTH   = 16,
)(
  // --------------------------------
  // AHBLITE INTERFACE
  // --------------------------------
    // Global Signal
    input wire                      HCLK,
    input wire                      HRESETn,
    // Control
    input wire                      HWRITE,
    input wire [1:0]                HTRANS,
    input wire [2:0]                HSIZE,
    output wire                     HREADYOUT,
    input wire                      HREADY,
    // Address
    input wire [31:0]               HADDR,
    // Data
    input wire [31:0]               HWDATA,
    output reg  [31:0]              HRDATA,
    // select
    input wire                      HSEL,

  // --------------------------------
  // DRAM interface
  // --------------------------------

  
);

typedef enum reg [2:0] {
    IDLE  = 3'b001,
    READ  = 3'b010,
    WRITE = 3'b100
} state_t;



endmodule