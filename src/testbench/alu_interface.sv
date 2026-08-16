`include "alu_defines.sv"
interface alu_if(input bit clk);
logic [DATA_WIDTH-1:0]OPA;
logic [DATA_WIDTH-1:0]OPB;
logic [1:0]inp_valid;
logic [CMD_WIDTH-1:0]cmd;
logic [2*DATA_WIDTH-1:0]res;
logic rst,mode,ce,cin,err,oflow,cout,G,E,L;

clocking drv_cb@(posedge clk);
default output #0;
output OPA,OPB,inp_valid,cmd,mode,cin,ce,rst;
endclocking

clocking in_mon_cb@(posedge clk);
default input #0;
input OPA,OPB,inp_valid,cmd,mode,cin,ce,rst;
endclocking

clocking out_mon_cb@(posedge clk);
default input #0;
input err,res,oflow,cout,G,E,L;
endclocking



property p1;
@(posedge clk)disable iff (rst)
ce&&(inp_valid==1'b01 || inp_valid==2'b10)|->##[1:16]inp_valid==2'b11;
endproperty
a1:assert property(p1);

property p2;
@(posedge clk)disable iff (rst)
ce&&(inp_valid==1'b01 || inp_valid==2'b10)|->$stable(res);
endproperty
a2:assert property(p2);




modport INP_DRV(clocking drv_cb);
modport INP_MON(clocking in_mon_cb);
modport OUT_MON(clocking out_mon_cb);
endinterface







