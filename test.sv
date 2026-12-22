`include "environment.sv"

`ifndef APB_TEST
`define APB_TEST

class test;

    environment env;

    function new(virtual apb_interface vif, int count);
        env = new(vif, count);
    endfunction

    task run;
        env.run();
    endtask

endclass

`endif