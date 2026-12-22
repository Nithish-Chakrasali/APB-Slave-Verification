`include "transaction.sv"

`ifndef APB_GENERATOR
`define APB_GENERATOR

import transaction_pkg::*;

class generator;

transaction tr;
mailbox #(transaction) mbx;
event gen_done,sco_done;
int count;

function new(mailbox #(transaction) mbx, event sco_done, int count);
    tr = new();
    this.mbx = mbx;
    this.sco_done = sco_done;
    this.count = count;
endfunction

task display();
    $display("[%0t][GEN] GENERATED VALUES",$time);
  $display("[%0t][GEN] : PRESET: %b  PSEL: %b  PENABLE: %b  PWRITE: %b  PADDR: %0h  PWDATA: %0h",$time,tr.preset,tr.psel,tr.penable,tr.pwrite,tr.paddr,tr.pwdata);
endtask 


task run();
    repeat(count)begin
        assert (tr.randomize()) 
        else   $display("[GEN]: RANDOMIZATION FAILED");
        display();
        mbx.put(tr.copy());
      $display("[%0t][GEN] : DATA SENT TO DRIVER",$time);
        @(sco_done);
    end
    // Directed error-address transaction
    tr.preset = 1'b1;
    tr.pwrite = 1'b0;
    tr.paddr  = 32'hFFFF_FFFF;
    tr.pwdata = 32'h0000_0000;

    $display("[GEN] : GENERATING DIRECTED ERROR TRANSACTION");

    display();
    mbx.put(tr.copy());

    @(sco_done);

    ->gen_done;
endtask

endclass

`endif