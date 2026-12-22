`include "transaction.sv"
`include "interface.sv"

`ifndef APB_DRIVER
`define APB_DRIVER

import transaction_pkg::*;

class driver;

    transaction tr;
    mailbox #(transaction) mbx;
    virtual apb_interface vif;

    function new(mailbox #(transaction) mbx, virtual apb_interface vif);
        this.mbx = mbx;
        this.vif = vif;
    endfunction

    task pre_reset;
        $display("[DRV] : APPLYING INITIAL RESET TO THE SYSTEM");
        @(vif.master_cb);
        vif.master_cb.preset <= 1'b0; //Active low
        vif.master_cb.psel <= 1'b0;
        vif.master_cb.penable <= 1'b0;
        vif.master_cb.pwrite <= 1'b0;
        vif.master_cb.paddr <= 32'd0;
        vif.master_cb.pwdata <= 32'd0;
        repeat(5) @(vif.master_cb);
        vif.master_cb.preset <= 1'b1;
        @(vif.master_cb);
        $display("[DRV] : INITIAL RESET APPLIED SUCCESSFULLY");
        $display("------------------------------------------");
    endtask

    task read_wt;
        $display("[DRV] : READ OPERATION");
        vif.master_cb.psel <= 1'b1;
        vif.master_cb.penable <= 1'b0;
        vif.master_cb.pwrite <= tr.pwrite;
        vif.master_cb.paddr <= tr.paddr;
        vif.master_cb.pwdata <= 32'd0;
        @(vif.master_cb);
        vif.master_cb.penable <= 1'b1;
        $display($time,"[DRV] : APPLIED DATA TO STIMULUS");
       // Wait until the ACCESS phase is accepted
        do begin
            @(vif.master_cb);
        end while (vif.master_cb.pready !== 1'b1);
        vif.master_cb.psel <= 1'b0;
        vif.master_cb.penable <= 1'b0;
        repeat(2) @(vif.master_cb);
    endtask

    task read_zero_wt;
        $display("[DRV] : READ OPERATION");
        vif.master_cb.psel <= 1'b1;
        vif.master_cb.penable <= 1'b0;
        vif.master_cb.pwrite <= tr.pwrite;
        vif.master_cb.paddr <= tr.paddr;
        vif.master_cb.pwdata <= 32'd0;
        @(vif.master_cb);
        vif.master_cb.penable <= 1'b1;
        $display($time,"[DRV] : APPLIED DATA TO STIMULUS");
        @(vif.master_cb);
        vif.master_cb.psel <= 1'b0;
        vif.master_cb.penable <= 1'b0;
        @(vif.master_cb);
    endtask

    task write_wt;
        $display("[DRV] : WRITE OPERATION");
        vif.master_cb.psel <= 1'b1;
        vif.master_cb.penable <= 1'b0;
        vif.master_cb.pwrite <= tr.pwrite;
        vif.master_cb.paddr <= tr.paddr;
        vif.master_cb.pwdata <= tr.pwdata;
        @(vif.master_cb);
        vif.master_cb.penable <= 1'b1;
        $display($time,"[DRV] : APPLIED DATA TO STIMULUS");
        // Wait until the ACCESS phase is accepted
        do begin
            @(vif.master_cb);
        end while (vif.master_cb.pready !== 1'b1);
        vif.master_cb.psel <= 1'b0;
        vif.master_cb.penable <= 1'b0;
        repeat(2) @(vif.master_cb);
    endtask

    task write_zero_wt;
        $display("[DRV] : WRITE OPERATION");
        vif.master_cb.psel <= 1'b1;
        vif.master_cb.penable <= 1'b0;
        vif.master_cb.pwrite <= tr.pwrite;
        vif.master_cb.paddr <= tr.paddr;
        vif.master_cb.pwdata <= tr.pwdata;
        @(vif.master_cb);
        vif.master_cb.penable <= 1'b1;
        $display($time,"[DRV] : APPLIED DATA TO STIMULUS");
        @(vif.master_cb);
        vif.master_cb.psel <= 1'b0;
        vif.master_cb.penable <= 1'b0;
        @(vif.master_cb);
    endtask

    task reset;
      $display($time,"[DRV] : APPLYING RESET TO THE SYSTEM");

      vif.master_cb.preset  <= 1'b0;
      $display("[%0t][DRV DEBUG] RESET ASSERTED", $time);
      vif.master_cb.psel    <= 1'b0;
      vif.master_cb.penable <= 1'b0;
      vif.master_cb.pwrite  <= 1'b0;
      vif.master_cb.paddr   <= 'h0;
      vif.master_cb.pwdata  <= 'h0;

      repeat(3)
          @(vif.master_cb);

      vif.master_cb.preset <= 1'b1;

      $display($time,"[DRV] : RESET APPLIED");

      repeat(2)
          @(vif.master_cb);
  endtask

  task display();
    $display($time,"[DRV] : RECEIVED STIMULUS VALUES");
    $display($time,"[DRV] : PRESET: %0d  PSEL: %0d  PENABLE: %0d  PWRITE: %0d  PADDR: %0h  PWDATA: %0h",tr.preset, tr.psel, tr.penable, tr.pwrite, tr.paddr, tr.pwdata);
  endtask

  task run;
    forever begin
      mbx.get(tr);
      display();
      
      if(tr.preset) begin
        if(tr.pwrite) begin
          if($test$plusargs("zerowaitstate"))
          	write_zero_wt();
          else
            write_wt();
        end
        else begin
          if($test$plusargs("zerowaitstate"))
          	read_zero_wt();
          else 
            read_wt();
        end
      end
      else 
        reset();
    end
  endtask

endclass
`endif