`ifndef APB_TRANSACTION
`define APB_TRANSACTION

package transaction_pkg;
    
class transaction;

rand logic preset;
rand logic pwrite;
rand logic [31:0] paddr;
rand logic [31:0] pwdata;

logic [31:0] prdata;
logic psel = 1'b0;
logic penable = 1'b0;
logic pready;
logic pslverr;
  
  constraint addr_c {
      paddr inside {
          32'h0000_0000,
          32'h0000_0004,
          32'h0000_0008,
          32'h0000_000C,
          [32'h0000_0010 : 32'h0000_0100],
          32'hFFFF_FFFF
      };
   }

/*constraint addr_c {
    paddr == 32'h0 ||
    paddr == 32'h4 ||
    paddr == 32'h8 ||
    paddr == 32'hC;
}*/

function transaction copy();
    copy = new();
    copy.preset = this.preset;
    copy.psel = this.psel;
    copy.penable = this.penable;
    copy.pwrite = this.pwrite;
    copy.paddr = this.paddr;
    copy.pwdata = this.pwdata;
    copy.prdata  = this.prdata;
    copy.pready  = this.pready;
    copy.pslverr = this.pslverr;   
endfunction


endclass

endpackage

`endif 