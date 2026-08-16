class alu_subscriber extends uvm_subscriber #(alu_seq_item);
 `uvm_component_utils(alu_subscriber)
alu_seq_item tr;
covergroup alu_cg;
alu_OPA:coverpoint tr.OPA
{
 bins inOPA={[0:255]};
}
alu_OPB:coverpoint tr.OPB
{
 bins inOPB={[0:255]};
}
alu_mode:coverpoint tr.mode
{
 bins mode0={0};
 bins mode1={1};
}
alu_cmd:coverpoint tr.cmd
{
bins arith[]={[4'd0:4'd10]};
bins logical[]={[4'd0:4'd13]};
}
alu_inp_valid: coverpoint tr.inp_valid
{
 bins valid_operands[]={0,1,2,3};
}
alu_cin:coverpoint tr.cin
{
 bins cin0={0};
 bins cin1={1};
}
alu_err:coverpoint tr.err;
alu_oflow:coverpoint tr.oflow;
alu_cout:coverpoint tr.cout;
cp_g:coverpoint tr.G
{
   bins g0={0};
   bins g1={1};
}
cp_l:coverpoint tr.L
{
 bins l0={0};
 bins l1={1};
}
cp_e:coverpoint tr.E
{
 bins e0={0};
 bins e1={1};
}
endgroup

function new(string name="ALU_subscriber",uvm_component parent);
super.new(name,parent);
alu_cg=new();
`uvm_info(get_name,"[MONITOR]:INPUT RECIEVED",UVM_HIGH)
endfunction

function void report_phase(uvm_phase phase);
super.report_phase(phase);
    `uvm_info(get_name,$sformatf(" COVERAGE = %0f",alu_cg.get_coverage()),UVM_NONE);
endfunction

function void write(alu_seq_item t);
tr=t;
alu_cg.sample();
endfunction
endclass

