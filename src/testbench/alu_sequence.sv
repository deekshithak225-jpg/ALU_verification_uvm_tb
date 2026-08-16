class alu_arith_seq extends uvm_sequence #(alu_seq_item);
    `uvm_object_utils(alu_arith_seq)

    function new(string name="alu_arith_seq");
        super.new(name);
    endfunction

    task body();
        alu_seq_item req;
        for (int i=0;i<=10;i++)
         begin
            req=alu_seq_item::type_id::create("req");
            start_item(req);
            assert(req.randomize()with{ce==1'b1;mode==1'b1;cmd==i;inp_valid==2'b11;});
            finish_item(req);
            if(i==9||i==10)
                #30;
        end
    endtask
endclass

class alu_logic_seq extends uvm_sequence #(alu_seq_item);
    `uvm_object_utils(alu_logic_seq)

    function new(string name="alu_logic_seq");
        super.new(name);
    endfunction

    task body();
        alu_seq_item req;
        for (int i=0;i<=13;i++)
         begin
            req=alu_seq_item::type_id::create("req");
            start_item(req);
            assert(req.randomize()with{ce==1'b1;mode==1'b0;cmd==i;inp_valid==2'b11;});
            finish_item(req);
        end
    endtask
endclass

class in_val extends uvm_sequence #(alu_seq_item);
        `uvm_object_utils(in_val)

 function new(string name="in_val");
        super.new(name);
 endfunction

 task body();
 alu_seq_item req;
       req=alu_seq_item::type_id::create("req");
       for (int i=0;i<3;i++)
         begin
                   start_item(req);
                   assert(req.randomize() with {inp_valid==i;});
                   finish_item(req);
        end
 endtask
 endclass

