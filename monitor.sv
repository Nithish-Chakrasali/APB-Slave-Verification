`include "transaction.sv"
`include "interface.sv"

`ifndef APB_MONITOR
`define APB_MONITOR

import transaction_pkg::*;

class monitor;
  
  transaction tr;
  virtual apb_interface vif;
  mailbox #(transaction) mbx;
  bit reset_seen = 0;
  
  covergroup apb_cover;			// Defining the cover group
    
    option.per_instance = 1;
    
    cp1 : coverpoint vif.paddr {
      bins b1 = {[0:256]};
      bins b2 = {32'hffff_ffff};
      illegal_bins ibin = default;
    		}
    
    cp2 : coverpoint vif.pwdata {
      bins b3 = {[0:255]};
    		}
    
    cp3 : coverpoint vif.prdata {
      bins b4 = {[0:255]};
    		}
    
    cp4: coverpoint vif.psel {ignore_bins b5 = {0};  bins b6 = {1};}
    
    cp5: coverpoint vif.pwrite {bins b7 = {0};  bins b8 = {1};}
    
    cp2_X_cp5: cross cp2 ,cp5{ bins b8 = binsof(cp2.b3)&&binsof(cp5.b8); }
    cp3_X_cp5: cross cp3 ,cp5{ bins b9 = binsof(cp3.b4)&&binsof(cp5.b7); }
    
  endgroup

  
  function new(mailbox #(transaction) mbx, virtual apb_interface vif);
    tr = new; 
    this.mbx = mbx;
    this.vif = vif;
    apb_cover = new;
  endfunction
  
  task read_op;
    tr.preset  = vif.preset;
    tr.psel    = vif.psel;
    tr.penable = vif.penable;
    tr.pready  = vif.master_cb.pready;
    tr.pwrite  = vif.pwrite;
    tr.paddr   = vif.paddr;
    tr.pwdata  = vif.pwdata;
    tr.prdata  = vif.master_cb.prdata;
    tr.pslverr = vif.master_cb.pslverr;
    $display($time,"[MON] : SAMPLED RDATA FROM DUT");
    $display("[MON] : PSEL: %0d  PENABLE: %0d  PWRITE: %0d  PADDR: %0h  PRDATA: %0h", tr.psel, tr.penable, tr.pwrite, tr.paddr, tr.prdata);
    mbx.put(tr.copy());
  endtask
  
  task write_op;
    tr.preset  = vif.preset;
    tr.psel    = vif.psel;
    tr.penable = vif.penable;
    tr.pready  = vif.master_cb.pready;
    tr.pwrite  = vif.pwrite;
    tr.paddr   = vif.paddr;
    tr.pwdata  = vif.pwdata;
    tr.prdata  = vif.master_cb.prdata;
    tr.pslverr = vif.master_cb.pslverr;
    $display($time,"[MON] : SAMPLED WDATA FROM DUT");
    $display("[MON] : PSEL: %0d  PENABLE: %0d  PWRITE: %0d  PADDR: %0h  PWDATA: %0h", tr.psel, tr.penable, tr.pwrite, tr.paddr, tr.pwdata);
    mbx.put(tr.copy());
  endtask
  
  task reset_sample;
    tr.preset  = vif.preset;
    tr.psel    = vif.psel;
    tr.penable = vif.penable;
    tr.pready  = vif.master_cb.pready;
    tr.pwrite  = vif.pwrite;
    tr.paddr   = vif.paddr;
    tr.pwdata  = vif.pwdata;
    tr.prdata  = vif.master_cb.prdata;
    tr.pslverr = vif.master_cb.pslverr;
    $display($time,"[MON] : SYSTEM RESET ENCOUNTERED");
    $display("[MON] : PRESET: %0d  PREADY: %0d  PSLVERR: %0d", tr.preset, tr.pready, tr.pslverr);
    mbx.put(tr.copy());
  endtask
  
  
  
  /*task run;
    forever begin
        @(vif.master_cb);

        if (!vif.preset) begin

            if (!reset_seen) begin
                reset_sample();
                reset_seen = 1;
            end

        end
        else begin

            reset_seen = 0;

            do begin
                @(vif.master_cb);
            end while (!(vif.psel &&
                         vif.penable &&
                         vif.pready));

            apb_cover.sample();

            if (vif.pwrite)
                write_op();
            else
                read_op();

            $display($time, "[MON] : SAMPLED DATA SENT TO SCOREBOARD");

        end
    end
endtask*/
  
  task run;
      forever begin
          @(vif.master_cb);

          if (!vif.preset) begin
              if (!reset_seen) begin
                  reset_sample();
                  reset_seen = 1;
              end
          end
          else begin
              reset_seen = 0;

              // Wait for transfer completion OR reset assertion.
              do begin
                  @(vif.master_cb);
              end while (vif.preset &&
                         !(vif.psel &&
                           vif.penable &&
                           vif.master_cb.pready));

              // Check whether reset interrupted the transaction.
              if (!vif.preset) begin
                  if (!reset_seen) begin
                      reset_sample();
                      reset_seen = 1;
                  end
              end
              else begin
                  // A valid APB transfer has completed.
                  apb_cover.sample();

                  if (vif.pwrite)
                      write_op();
                  else
                      read_op();

                  $display($time,
                           "[MON] : SAMPLED DATA SENT TO SCOREBOARD");
              end
          end
      end
  endtask

    
endclass

`endif