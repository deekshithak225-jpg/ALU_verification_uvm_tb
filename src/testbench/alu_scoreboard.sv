class alu_scoreboard extends uvm_scoreboard;
`uvm_component_utils(alu_scoreboard)
uvm_tlm_analysis_fifo #(alu_seq_item) input_fifo;
uvm_tlm_analysis_fifo #(alu_seq_item) output_fifo;

alu_seq_item in_txn;
alu_seq_item act_txn;
alu_seq_item exp_txn;

bit [DATA_WIDTH-1:0] oprd1;
bit [DATA_WIDTH-1:0] oprd2;
bit [CMD_WIDTH-1:0] r_cmd;
bit opa_valid;
bit opb_valid;
int wait_count;
alu_seq_item exp_q[$];

function new(string name="alu_scoreboard", uvm_component parent);
  super.new(name, parent);
endfunction

function void build_phase(uvm_phase phase);
  super.build_phase(phase);
  input_fifo = new("input_fifo", this);
  output_fifo = new("output_fifo", this);
  in_txn = alu_seq_item::type_id::create("in_txn", this);
  act_txn = alu_seq_item::type_id::create("act_txn", this);
  exp_txn = alu_seq_item::type_id::create("exp_txn", this);
endfunction

task run_phase(uvm_phase phase);
  fork
    forever begin
      input_fifo.get(in_txn);
      ref_model(in_txn);
    end
    forever begin
      output_fifo.get(act_txn);
      check_data(act_txn);
    end
  join
endtask

virtual task ref_model(alu_seq_item tr);
  if (tr.rst) begin
    oprd1 = '0;
    oprd2 = '0;
    opa_valid = 0;
    opb_valid = 0;
    r_cmd = '0;
    wait_count = 0;
    exp_q.delete();
    return;
  end

  case (tr.inp_valid)
    2'b01: begin
      oprd1 = tr.OPA;
      opa_valid = 1;
      r_cmd = tr.cmd;
    end
    2'b10: begin
      oprd2 = tr.OPB;
      opb_valid = 1;
      r_cmd = tr.cmd;
    end
    2'b11: begin
      oprd1 = tr.OPA;
      oprd2 = tr.OPB;
      opa_valid = 1;
      opb_valid = 1;
      r_cmd = tr.cmd;
    end
    2'b00: begin
      oprd1 = '0;
      oprd2 = '0;
      opa_valid = 0;
      opb_valid = 0;
    end
  endcase

  if (opa_valid || opb_valid) begin
    if (tr.inp_valid == 2'b01 || tr.inp_valid == 2'b10) begin
      wait_count++;
    end
    if (wait_count > 16) begin
      exp_txn = alu_seq_item::type_id::create("exp_txn", this);
      exp_txn.res = '0;
      exp_txn.cout = 0;
      exp_txn.oflow = 0;
      exp_txn.G = 0;
      exp_txn.L = 0;
      exp_txn.E = 0;
      exp_txn.err = 1;
      exp_q.push_back(exp_txn);
      opa_valid = 0;
      opb_valid = 0;
      wait_count = 0;
    end
  end

  if (opa_valid && opb_valid && tr.ce) begin
    exp_txn = alu_seq_item::type_id::create("exp_txn", this);
    exp_txn.res = '0;
    exp_txn.cout = 0;
    exp_txn.oflow = 0;
    exp_txn.G = 0;
    exp_txn.L = 0;
    exp_txn.E = 0;
    exp_txn.err = 0;

    if (tr.mode) begin
      case (r_cmd)
        4'b0000: begin
          exp_txn.res = oprd1 + oprd2;
          exp_txn.cout = (oprd1 + oprd2) > 8'hFF;
        end
        4'b0001: begin
          exp_txn.res = oprd1 - oprd2;
          exp_txn.oflow = oprd1 < oprd2;
        end
        4'b0010: begin
          exp_txn.res = oprd1 + oprd2 + tr.cin;
          exp_txn.cout = (oprd1 + oprd2 + tr.cin) > 8'hFF;
        end
        4'b0011: begin
          exp_txn.res = oprd1 - oprd2 - tr.cin;
          exp_txn.oflow = oprd1 < (oprd2 + tr.cin);
        end
        4'b0100: begin
          exp_txn.res = oprd1 + 1;
        end
        4'b0101: begin
          exp_txn.res = oprd1 - 1;
        end
        4'b0110: begin
          exp_txn.res = oprd2 + 1;
        end
        4'b0111: begin
          exp_txn.res = oprd2 - 1;
        end
        4'b1000: begin
          if (oprd1 > oprd2) begin
            exp_txn.G = 1;
          end
          else if (oprd1 < oprd2) begin
            exp_txn.L = 1;
          end
          else begin
            exp_txn.E = 1;
          end
        end
        4'b1001: begin
          exp_txn.res = (oprd1 + 1) * (oprd2 + 1);
        end
        4'b1010: begin
          exp_txn.res = (oprd1 << 1) * oprd2;
        end
        default: begin
          exp_txn.err = 1;
        end
      endcase
    end
    else begin
      case (r_cmd)
        4'h0: begin
          exp_txn.res = {1'b0, oprd1 & oprd2};
        end
        4'h1: begin
          exp_txn.res = {1'b0, ~(oprd1 & oprd2)};
        end
        4'h2: begin
          exp_txn.res = {1'b0, oprd1 | oprd2};
        end
        4'h3: begin
          exp_txn.res = {1'b0, ~(oprd1 | oprd2)};
        end
        4'h4: begin
          exp_txn.res = {1'b0, oprd1 ^ oprd2};
        end
        4'h5: begin
          exp_txn.res = {1'b0, ~(oprd1 ^ oprd2)};
        end
        4'h6: begin
          exp_txn.res = {1'b0, ~oprd1};
        end
        4'h7: begin
          exp_txn.res = {1'b0, ~oprd2};
        end
        4'h8: begin
          exp_txn.res = {1'b0, oprd1 >> 1};
        end
        4'h9: begin
          exp_txn.res = {1'b0, oprd1 << 1};
        end
        4'hA: begin
          exp_txn.res = {1'b0, oprd2 >> 1};
        end
        4'hB: begin
          exp_txn.res = {1'b0, oprd2 << 1};
        end
        4'hC: begin
          if (oprd2[7:4] != 0) begin
            exp_txn.err = 1;
            exp_txn.res = '0;
          end
          if (oprd2[2:0] == 0) begin
            exp_txn.res = {1'b0, oprd1};
          end
          else begin
            exp_txn.res = {1'b0, (oprd1 << oprd2[2:0]) | (oprd1 >> (DATA_WIDTH - oprd2[2:0]))};
          end
        end
        4'hD: begin
          if (oprd2[7:4] != 0) begin
            exp_txn.err = 1;
            exp_txn.res = '0;
          end
          if (oprd2[2:0] == 0) begin
            exp_txn.res = {1'b0, oprd1};
          end
          else begin
            exp_txn.res = {1'b0, (oprd1 >> oprd2[2:0]) | (oprd1 << (DATA_WIDTH - oprd2[2:0]))};
          end
        end
        default: begin
          exp_txn.err = 1;
        end
      endcase
    end
    exp_q.push_back(exp_txn);
    opa_valid = 0;
    opb_valid = 0;
    wait_count = 0;
  end
endtask

task check_data(alu_seq_item act_txn);
  if (exp_q.size() > 0) begin
    exp_txn = exp_q.pop_front();
    if ((act_txn.res === exp_txn.res) &&
        (act_txn.cout === exp_txn.cout) &&
        (act_txn.oflow === exp_txn.oflow) &&
        (act_txn.err === exp_txn.err) &&
        (act_txn.G === exp_txn.G) &&
        (act_txn.L === exp_txn.L) &&
        (act_txn.E === exp_txn.E)) begin
      `uvm_info(
        "SCOREBOARD|DATA MATCH",
        $sformatf("Expected RES=0x%0h COUT=0x%0h OFLOW=0x%0h ERR=%0b E=%0b L=%0b G=%0b\nActual RES=0x%0h COUT=0x%0h OFLOW=%0b ERR=%0b E=%0b L=%0b G=%0b",
          exp_txn.res, exp_txn.cout, exp_txn.oflow, exp_txn.err, exp_txn.E, exp_txn.L, exp_txn.G,
          act_txn.res, act_txn.cout, act_txn.oflow, act_txn.err, act_txn.E, act_txn.L, act_txn.G
        ),
        UVM_MEDIUM
      )
    end
    else begin
      `uvm_info(
        "SCOREBOARD|DATA MISMATCH",
        $sformatf("Expected RES=0x%0h COUT=%0b OFLOW=0x%0h ERR=%0b E=%0b L=%0b G=%0b\nActual RES=0x%0h COUT=%0b OFLOW=%0b ERR=%0b E=%0b L=%0b G=%0b",
          exp_txn.res, exp_txn.cout, exp_txn.oflow, exp_txn.err, exp_txn.E, exp_txn.L, exp_txn.G,
          act_txn.res, act_txn.cout, act_txn.oflow, act_txn.err, act_txn.E, act_txn.L, act_txn.G
        ),
        UVM_MEDIUM
      )
    end
  end
  else begin
    `uvm_info(
      get_type_name(),
      "Waiting for expected transaction",
      UVM_MEDIUM
    )
  end
endtask

endclass
