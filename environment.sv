`include "generator.sv"
`include "driver.sv"
`include "monitor.sv"
`include "scoreboard.sv"


`ifndef APB_ENVIRONMENT
`define APB_ENVIRONMENT

    class environment;

        generator g;
        driver d;
        monitor m;
        scoreboard s;

        event sco_done;

        mailbox #(transaction) gd_mbx;
        mailbox #(transaction) ms_mbx;

        function new(virtual apb_interface vif, int count);
             gd_mbx = new(1);
             ms_mbx = new(1);

             g = new(gd_mbx, sco_done, count);
             d = new(gd_mbx, vif);
             m = new(ms_mbx, vif);
             s = new(ms_mbx, sco_done);

        endfunction

        task pre_test;
            d.pre_reset();
        endtask

        task test;
            fork
                g.run();
                d.run();
                m.run();
                s.run();
            join_none
        endtask

        task post_test;
            wait(g.gen_done.triggered);

            $display("[ENV] : TERMINATING TEST BENCH");
            $display("[ENV] : TOTAL MISMATCHED TRANSACTIONS: %0d", s.err_count);
            $display("[ENV] : Coverage percentage %0f",m.apb_cover.get_coverage());
          $display("CP1 Coverage = %0.2f%%", m.apb_cover.cp1.get_coverage());
          $display("CP2 Coverage = %0.2f%%", m.apb_cover.cp2.get_coverage());
          $display("CP3 Coverage = %0.2f%%", m.apb_cover.cp3.get_coverage());
          $display("CP4 Coverage = %0.2f%%", m.apb_cover.cp4.get_coverage());
          $display("CP5 Coverage = %0.2f%%", m.apb_cover.cp5.get_coverage());

          $display("CP2 x CP5 Coverage = %0.2f%%",
                   m.apb_cover.cp2_X_cp5.get_coverage());

          $display("CP3 x CP5 Coverage = %0.2f%%",
                   m.apb_cover.cp3_X_cp5.get_coverage());  
          $display("CP2 x CP5 =%0.2f%%",m.apb_cover.cp2_X_cp5.get_coverage());
          $finish;
        endtask

        task run;
            pre_test();
            test();
            post_test();
        endtask

    endclass
`endif 