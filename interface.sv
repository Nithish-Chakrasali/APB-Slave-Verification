`ifndef APB_INTERFACE_SV
`define APB_INTERFACE_SV

interface apb_interface(input logic pclk);

logic preset;

logic psel;
logic penable;
logic pwrite;
logic [31:0]  paddr;
logic [31:0] pwdata;

logic pready;
logic pslverr;
logic [31:0] prdata;

clocking master_cb @(posedge pclk); // mention only signals not its width.
    default input #1step output #1ns;

        output preset;
        output psel;
        output penable;
        output pwrite;
        output paddr;
        output pwdata;
        
        input pready;
        input pslverr;
        input prdata;
endclocking

endinterface
`endif