`default_nettype none
module processor( input         clk, reset,
                  output [31:0] PC,
                  input  [31:0] instruction,
                  output        WE,
                  output [31:0] address_to_mem,
                  output [31:0] data_to_mem,
                  input  [31:0] data_from_mem
                );
    //description of wires
    wire [31:0] my_pc, pc_next, pc_imm, rs1, rs2, alu_a_src, alu_b_src,
    alu_res, imm_op, branch_target, 
    result, mul1, mul2, mul3, pc_reset;

    wire branch_beq, branch_jal, branch_jalr, branch_blt, branch_bne, branch_outcome, branch_jalx;
    wire mem_write, mem_to_reg, imm_to_reg, my_we;
    wire alu_res_zero, alu_compr, alu_mult, aui_pc;
    wire [2:0] types_code;
    wire [3:0] alu_ctl_op_bits;

    mod_reset res_inst(reset, clk, pc_reset, my_pc);

    assign alu_a_src = rs1;
    assign alu_b_src = alu_mult ? imm_op : rs2;
    assign data_to_mem = rs2;
    assign address_to_mem = alu_res;
    assign WE = mem_write;
    assign pc_next = my_pc + 4;
    assign PC = my_pc;
    assign pc_imm = my_pc + imm_op;
    assign branch_target = branch_jalr ? alu_res : pc_imm;
    assign branch_outcome = branch_jalx || branch_beq && alu_res_zero  || branch_blt && alu_compr  || branch_bne && !alu_res_zero;
    assign branch_jalx = branch_jal || branch_jalr;
    assign pc_reset = branch_outcome ? branch_target : pc_next;
    assign mul1 = branch_jalx ? pc_next : alu_res;
    assign mul2 = aui_pc ? pc_imm : mul1;
    assign mul3 = imm_to_reg ? imm_op : mul2;
    assign result = mem_to_reg ? data_from_mem : mul3;

    wire [6:0] oper_code;
    wire [6:0] func7;
    wire [3:0] func3;
    wire [17:0] out_bits;
    
    mod_opcode_decoder decoder(instruction, oper_code, func3, func7);
    mod_ret_bits ret_bits_inst(func3, oper_code, func7, out_bits); 

    assign types_code = out_bits[17:15];
    assign alu_mult = out_bits[14];
    assign alu_ctl_op_bits = out_bits[13:10];
    assign imm_to_reg = out_bits[9];
    assign my_we  = out_bits[8];
    assign mem_to_reg = out_bits[7];
    assign mem_write  = out_bits[6];
    assign branch_jalr    = out_bits[5];
    assign branch_jal     = out_bits[4];
    assign branch_bne     = out_bits[3];
    assign branch_blt     = out_bits[2];
    assign branch_beq     = out_bits[1];
    assign aui_pc         = out_bits[0];

    mod_init_args init_args(clk, my_we, reset, instruction, result, rs1, rs2);
    mod_typecode_dec mod_typecode_dec_init(types_code, instruction, imm_op);
    mod_alu_block mod_alu_block_init(alu_ctl_op_bits, alu_a_src, alu_b_src, alu_res);
    assign alu_compr = alu_a_src < alu_b_src;
    assign alu_res_zero = alu_res == 0;
endmodule


module mod_reset(input reset, clk, input [31:0] pc_reset, output reg [31:0] out_pc);
  always @(posedge clk) begin
    if (reset) out_pc <= 0;
    else out_pc <= pc_reset;
  end
endmodule


module mod_opcode_decoder(input [31:0] instruction, output [6:0] oper_code,
                        output [3:0] func3_out, output [6:0] func7_out);
  assign oper_code = instruction[6:0];
  assign func3_out = instruction[14:12];
  assign func7_out = instruction[31:25];
endmodule

module mod_init_args(input clk, my_we, reset,  input [31:0] instruction, 
                     input [31:0] res, output reg [31:0] rs1, rs2);

    wire [4:0] rd = instruction[11:7];  
    wire [4:0] arg1 = instruction[19:15];
    wire [4:0] arg2 = instruction[24:20];
    reg  [31:0] abi_name_table [31:0];
    
   always@(*) begin 
    rs1 = abi_name_table[instruction[19:15]];
    rs2 = abi_name_table[instruction[24:20]];
    end

    always @(posedge clk)
    begin

	if(reset == 1) begin 
	abi_name_table[0] = 32'b0;
        abi_name_table[1] = 32'b0;
        abi_name_table[2] = 32'b0;
        abi_name_table[3] = 32'b0;
        abi_name_table[4] = 32'b0;
        abi_name_table[5] = 32'b0;
        abi_name_table[6] = 32'h0;
        abi_name_table[7] = 32'h0;
        abi_name_table[8] = 32'h0;
        abi_name_table[9] = 32'h0;
        abi_name_table[10] = 32'h0;
        abi_name_table[11] = 32'h0;
        abi_name_table[12] = 32'h0;
        abi_name_table[13] = 32'h0;
        abi_name_table[14] = 32'h0;
        abi_name_table[15] = 32'h0;
        abi_name_table[16] = 32'h0;
        abi_name_table[17] = 32'h0;
        abi_name_table[18] = 32'h0;
        abi_name_table[19] = 32'h0;
        abi_name_table[20] = 32'h0;
        abi_name_table[21] = 32'h0;
        abi_name_table[22] = 32'h0;
        abi_name_table[23] = 32'h0;
        abi_name_table[24] = 32'h0;
        abi_name_table[25] = 32'h0;
        abi_name_table[26] = 32'h0;
        abi_name_table[27] = 32'h0;
        abi_name_table[28] = 32'h0;
        abi_name_table[29] = 32'h0;
        abi_name_table[30] = 32'h0;
        abi_name_table[31] = 32'h0;

		end

	end



    always @(posedge clk) begin
    abi_name_table[rd] <= (my_we) ? res : abi_name_table[rd];
    end

endmodule


 /*

types_code[3] alu_mult alu_ctl_op_bits[4], imm_to_reg, my_we(regDst/regWrite), mem_to_reg, mem_write, branch_jalr branch_jal branch_bne branch_blt branch_beq aui_pc        

   bits_add  = 'b000.0.0000.0100.00.000.0; // add
   bits_and  = 'b000.0.0001.0100.00.000.0; // and
   bits_or   = 'b000.0.0010.0100.00.000.0; // or
   bits_xor  = 'b000.0.0011.0100.00.000.0; // xor   
   bits_sub  = 'b000.0.0100.0100.00.000.0; // sub  
   bits_slt  = 'b000.0.0101.0100.00.000.0; // compare, a < b -> 1        
   bits_sltu = 'b000.0.0110.0100.00.000.0; // compare, a < b -> 1       
   bits_div  = 'b000.0.0111.0100.00.000.0; // divide       
   bits_sll  = 'b000.0.1000.0100.00.000.0; // logical left shift              
   bits_srl  = 'b000.0.1001.0100.00.000.0; // logical right shift 
   bits_sra  = 'b000.0.1010.0100.00.000.0; // arithmetic left shift sra
   bits_rem  = 'b000.0.1011.0100.00.000.0; // remainder

   bits_addi  = 'b001.1.0000.0100.00.000.0; // add immediate
   bits_andi  = 'b001.1.0001.0100.00.000.0; // and immediate
   bits_ori   = 'b001.1.0010.0100.00.000.0; // or immediate
   bits_xori  = 'b001.1.0011.0100.00.000.0; // xor immediate
   bits_slti  = 'b001.1.0101.0100.00.000.0; // compare, a < b -> 1 immediate
   bits_sltiu = 'b001.1.0110.0100.00.000.0; // compare, a < b -> 1 immediate
   bits_slli  = 'b110.1.1000.0100.00.000.0; // logical left shift immediate
   bits_srli  = 'b110.1.1001.0100.00.000.0; // logical rigth shift immediate
   bits_srai  = 'b110.1.1010.0100.00.000.0; // arithmetic left shift immediate

   bits_bne  = 'b011.0.0001.0000.00.100.0; // branch not equal
   bits_blt  = 'b011.0.0000.0000.00.010.0; // jump if a < b
   bits_beq  = 'b011.0.0001.0000.00.001.0; // branch equal

   bits_jal  = 'b101.0.0000.0100.01.000.0; // jump relative to PC
   bits_jalr = 'b001.1.0000.0100.10.000.0; // jump relative to rd
   bits_aui  = 'b100.0.0000.0000.00.000.1; // rd <- rn + PC
                
   bits_lw   = 'b010.1.0000.0110.00.000.0; // load word lw
   bits_sw   = 'b010.1.0000.0001.00.000.0; // save word sw
   bits_lui  = 'b100.1.0000.1100.00.000.0; // load immediate lui
  */ 
module mod_ret_bits(input [3:0] func3, 
            input [6:0] oper_code, 
            input [6:0] func7, 
            output reg [17:0] res_bits);
    always @* begin
    if (oper_code == 'b0110011) begin
        if (func3 == 'b000) begin
            if (func7 == 'b0000000)
                res_bits = 18'b000000000100000000; // add
            else if (func7 == 'b0100000)
                res_bits = 18'b000001000100000000; // sub
            else
                res_bits = 0;
        end
        else if (func3 == 'b010) begin
            if (func7 == 'b0000000)
                res_bits = 'b000001010100000000; // slt
            else
                res_bits = 0;
        end else if (func3 == 'b111) begin
            if (func7 == 'b0000000)
                res_bits = 'b000000010100000000; // and
            else
                res_bits = 0;
        end else if (func3 == 'b100) begin
            if (func7 == 'b0000000)
                res_bits = 'b000000110100000000; // xor
            else if (func7 == 'b0000001)
                res_bits = 'b000001110100000000; // div
            else
                res_bits = 0;
        end else if (func3 == 'b110) begin
            if (func7 == 'b0000000)
                res_bits = 'b000000100100000000; // or
            else if (func7 == 'b0000001)
                res_bits = 'b000010110100000000; // remainder
            else
                res_bits = 0;
        end else if (func3 == 'b001) begin
            if (func7 == 'b0000000)
                res_bits = 'b000010000100000000; // sll
            else
                res_bits = 0;
        end else if (func3 == 'b101) begin
            if (func7 == 'b0000000)
                res_bits = 'b000010010100000000; // srl
            else if (func7 == 'b0100000)
                res_bits = 'b000010100100000000; // sra
            else
                res_bits = 0;
        end else if (func3 == 'b011) begin
            if (func7 == 'b0000000)
                res_bits = 'b000001100100000000; // sltu
            else
                res_bits = 0;
    end 
    end else if (oper_code == 'b1100011) begin
        if (func3 == 'b001)
            res_bits = 'b011000010000001000; // bne
        else if (func3 == 'b100)
            res_bits = 'b011000000000000100; // blt
        else if (func3 == 'b000)
            res_bits = 'b011000010000000010; // beq
        else
            res_bits = 0;
    end else if (oper_code == 'b0010011) begin
        if (func3 == 'b000)
            res_bits = 'b001100000100000000; // addi
        else if (func3 == 'b001)
            res_bits = 'b110110000100000000; // slli
        else if (func3 == 'b010)
            res_bits = 'b001101010100000000; // slti
        else if (func3 == 'b011)
            res_bits = 'b001101100100000000; // sltiu
        else if (func3 == 'b100)
            res_bits = 'b001100110100000000; // xori
        else if (func3 == 'b101) begin
            if (func7 == 'b0000000)
                res_bits = 'b110110010100000000; // srli
            else if (func7 == 'b0100000)
                res_bits = 'b110110100100000000; // srai
            else
                res_bits = 0;
        end else if (func3 == 'b110)
            res_bits = 'b001100100100000000; // ori
        else if (func3 == 'b111)
            res_bits = 'b001100010100000000; // andi
        else
            res_bits = 0;
    end else if (oper_code == 'b0000011) begin
        if (func3 == 'b010)
            res_bits = 'b010100000110000000; // lw
        else
            res_bits = 0;
    end else if (oper_code == 'b0100011) begin
        if (func3 == 'b010)
            res_bits = 'b010100000001000000; // sw
        else
            res_bits = 0;
    end else if (oper_code == 'b0110111)
        res_bits = 'b100100001100000000; // lui
    else if (oper_code == 'b1101111)
        res_bits = 'b101000000100010000; // jal
    else if (oper_code == 'b1100111) begin
        if (func3 == 'b000)
            res_bits = 'b001100000100100000; // jalr
        else
            res_bits = 0;
    end else if (oper_code == 'b0010111)
        res_bits = 'b100000000000000001; // auipc
    else
        res_bits = 0;
    end
endmodule

/*
  * 000 -r_type 
  * 001 - i_type
  * 010 - s_type
  * 011 - b-type
  * 100 - u_type
  * 101 - j_type
  * 110 - extra_type (shifts intructions by trimming the 7 starting bits)
  */
module mod_typecode_dec(input [2:0] types_code, input [31:0] instruction, output reg [31:0] imm_op);

  wire [2:0] mode;

  assign mode = types_code;

  reg [31:0] r_type, i_type, s_type, b_type, u_type, j_type, extra_type;

  always @(*)
    case (mode)
      3'b000: imm_op = r_type;
      3'b001: imm_op = i_type;
      3'b010: imm_op = s_type;
      3'b011: imm_op = b_type;
      3'b100: imm_op = u_type;
      3'b101: imm_op = j_type;
      3'b110: imm_op = extra_type;// for auipc
      default: imm_op = 0;
    endcase

  always @(*)
    case (mode)
      3'b000: r_type = 32'b0;
      3'b001: i_type = {{20{instruction[31]}}, instruction[31:20]};
      3'b010: s_type = {{20{instruction[31]}} , instruction[31:25] , instruction[11:7]};
      3'b011: b_type = {{20{instruction[31]}} , instruction[7] , instruction[30:25] , instruction[11:8] , 1'b0};
      3'b100: u_type = {instruction[31:12], 12'b0};
      3'b101: j_type = {{12{instruction[31]}} , instruction[19:12] , instruction[20] , instruction[30:21] , 1'b0};
      3'b110: extra_type = {{27{instruction[24]}} , instruction[24:20]};
      default: ;
    endcase

endmodule


 
/** ALU
  *   0000 - add
  *   0001 - and
  *   0010 - or
  *   0011 - xor
  *   0100 - sub
  *   0101 - slt
  *   0110 - sltu
  *   0111 - div
  *   1000 - sll
  *   1001 - srl
  *   1010 - sra
  *   1011 - remainder
  */

module mod_alu_block(input [3:0] alu_ctl_op_bits,input signed [31:0] alu_a_src, alu_b_src,
                     output [31:0] alu_res);

    wire [31:0] unsigned_a = alu_a_src;
    wire [31:0] unsigned_b = alu_b_src;
    wire [31:0] slt_alu_wire = alu_a_src < alu_b_src ? 1 : 0;
    wire [31:0] sltu_alu_wire = unsigned_a < unsigned_b ? 1 : 0;
    wire [31:0] result;
    
    assign result = (alu_ctl_op_bits == 4'b0000) ? (alu_a_src + alu_b_src) :
                    (alu_ctl_op_bits == 4'b0001) ? (alu_a_src & alu_b_src) :
                    (alu_ctl_op_bits == 4'b0010) ? (alu_a_src | alu_b_src) :
                    (alu_ctl_op_bits == 4'b0011) ? (alu_a_src ^ alu_b_src) :
                    (alu_ctl_op_bits == 4'b0100) ? (alu_a_src - alu_b_src) :
                    (alu_ctl_op_bits == 4'b0101) ? slt_alu_wire :
                    (alu_ctl_op_bits == 4'b0110) ? sltu_alu_wire :
                    (alu_ctl_op_bits == 4'b0111) ? (alu_a_src / alu_b_src) :
                    (alu_ctl_op_bits == 4'b1000) ? (alu_a_src << alu_b_src) :
                    (alu_ctl_op_bits == 4'b1001) ? (alu_a_src >> alu_b_src) :
                    (alu_ctl_op_bits == 4'b1010) ? (alu_a_src >>> alu_b_src) :
                    (alu_ctl_op_bits == 4'b1011) ? (alu_a_src % alu_b_src) :
                    32'b0;
    assign alu_res = result;
endmodule


`default_nettype wire
module top (	input         clk, reset,
		output [31:0] data_to_mem, address_to_mem,
		output        write_enable);

	wire [31:0] pc, instruction, data_from_mem;

	inst_mem  imem(pc[7:2], instruction);
	data_mem  dmem(clk, write_enable, address_to_mem, data_to_mem, data_from_mem);
	processor CPU(clk, reset, pc, instruction, write_enable, address_to_mem, data_to_mem, data_from_mem);
endmodule

//-------------------------------------------------------------------
module data_mem (input clk, we,
		 input  [31:0] address, wd,
		 output [31:0] rd);

	reg [31:0] RAM[63:0];

	initial begin
		$readmemh ("memfile_data.hex",RAM,0,63);
	end

	assign rd=RAM[address[31:2]]; // word aligned

	always @ (posedge clk)
		if (we)
			RAM[address[31:2]]<=wd;
endmodule

//-------------------------------------------------------------------
module inst_mem (input  [5:0]  address,
		 output [31:0] rd);

	reg [31:0] RAM[63:0];
	initial begin
		$readmemh ("Ismoilov_Abdulaziz_prog1.hex",RAM,0,63);
	end
	assign rd=RAM[address]; // word aligned
endmodule