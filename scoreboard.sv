`include "transaction.sv"

`ifndef APB_SCOREBOARD
`define APB_SCOREBOARD

import transaction_pkg::*;

class scoreboard;

    transaction tr;
    mailbox #(transaction) mbx;
    event sco_done;

    // Reference memory
    logic [31:0] arr[];

    // Expected register values
    logic [31:0] ctl_exp;
    logic [31:0] stat_exp;
    logic [31:0] timer0_exp;
    logic [31:0] timer1_exp;

    int err_count;
    logic [31:0] temp_rdata;

    function new(mailbox #(transaction) mbx, event sco_done);

        this.mbx = mbx;
        this.sco_done = sco_done;

        // Allocate 257 memory locations
        arr = new[257];

        // Initialize memory exactly like the DUT
        foreach(arr[i])
            arr[i] = 0;

        for(int i = 0; i < 256; i++)
            arr[i] = i;

        // Initialize expected registers
        ctl_exp    = 32'h0000_0000;
        stat_exp   = 32'h0000_0000;
        timer0_exp = 32'hcafe_1234;
        timer1_exp = 32'hface_5678;

        err_count = 0;

    endfunction 

    
    task error;
        if ((tr.paddr == 32'hFFFF_FFFF) && (tr.pslverr == 1'b1)) begin
            $display("[SCO] : SLAVE ERROR CONDITION MATCHED");
            $display("[SCO] : ERROR RESPONSE VERIFIED");
        end
        else begin
            $display("[SCO] : ERROR RESPONSE MISMATCHED");
            err_count++;
        end
    endtask
 

    task write;

        $display($time,"[SCO] : WRITE OPERATION TO DUT");
        $display("[SCO] : WRITTEN DATA: %0h TO ADDRESS: %0h",
                tr.pwdata, tr.paddr);

        case(tr.paddr)

            32'h0: begin
                ctl_exp = tr.pwdata;
                $display("[SCO] : CONTROL REGISTER UPDATED");
            end

            32'h4: begin
                stat_exp = tr.pwdata;
                $display("[SCO] : STATUS REGISTER UPDATED");
            end

            32'h8: begin
                timer0_exp = tr.pwdata;
                $display("[SCO] : TIMER 0 UPDATED");
            end

            32'hC: begin
                timer1_exp = tr.pwdata;
                $display("[SCO] : TIMER 1 UPDATED");
            end

            default: begin
                if(tr.paddr <= 256) begin
                    arr[tr.paddr] = tr.pwdata;
                    $display("[SCO] : MEMORY LOCATION UPDATED");
                end
                else begin
                    $display("[SCO] : INVALID MEMORY ADDRESS");
                    err_count++;
                end
            end

        endcase

    endtask

    task read;

        $display($time,"[SCO] : READ OPERATION FROM DUT");
        $display("[SCO] : READ FROM ADDRESS: %0h", tr.paddr);

        case(tr.paddr)

            32'h0: begin
                temp_rdata = ctl_exp;
                $display("[SCO] : READING CONTROL REGISTER");
            end

            32'h4: begin
                temp_rdata = stat_exp;
                $display("[SCO] : READING STATUS REGISTER");
            end

            32'h8: begin
                temp_rdata = timer0_exp;
                $display("[SCO] : READING TIMER 0");
            end

            32'hC: begin
                temp_rdata = timer1_exp;
                $display("[SCO] : READING TIMER 1");
            end

            default: begin
                if(tr.paddr <= 256) begin
                    temp_rdata = arr[tr.paddr];
                    $display("[SCO] : READING MEMORY LOCATION");
                end
                else begin
                    $display("[SCO] : INVALID MEMORY ADDRESS");
                    temp_rdata = 'x;
                    err_count++;
                end
            end

        endcase

        $display("[SCO] : EXPECTED READ DATA: %0h", temp_rdata);
        $display("[SCO] : ACTUAL READ DATA:   %0h", tr.prdata);

    endtask

    task compare;
        if(temp_rdata == tr.prdata)
            $display("[SCO] : DATA READ MATCHED");
        else begin
            $display("[SCO] : DATA MISMATCHED");
            err_count++;
        end
    endtask

    task reset;

        $display("[SCO] : RESET DETECTED");

        // Reset expected registers
        ctl_exp    = 32'h0000_0000;
        stat_exp   = 32'h0000_0000;
        timer0_exp = 32'hcafe_1234;
        timer1_exp = 32'hface_5678;

        // Reset expected memory
        for(int i = 0; i < 256; i++)
            arr[i] = i;

        $display("[SCO] : REFERENCE MODEL RESET COMPLETE");

    endtask

    task run;
        forever begin
            mbx.get(tr);
          #5;
          if(tr.preset) begin
            if(tr.pslverr)
                error;
            else begin
                if(tr.pwrite)
                    write;
                else begin
                    read;
                    compare;
                end
            end
          end
          else begin
            reset;
          end
          $display("--------------------------------------------------------------------");
            ->sco_done;
        end
    endtask
endclass
`endif 