
`include "interface.sv"
`include "test.sv"

module tb_top;

    logic pclk;

    // Clock generation
    initial begin
        pclk = 0;
        forever #5 pclk = ~pclk;
    end

    // Interface instantiation
    apb_interface intf(pclk);

    // DUT instantiation
    apb_slave dut(intf);

    // Test class handle
    test t;

    // Test execution
    initial begin

        t = new(intf, 20);

        t.run();

    end

endmodule