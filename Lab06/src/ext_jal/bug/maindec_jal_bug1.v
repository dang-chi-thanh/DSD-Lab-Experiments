// maindec (Lab Exercise 12 - jal extension): main controller of the multicycle MIPS
//   = a Moore FSM: state register + next-state logic (op) + output logic (state only)
//   NEW: opcode JAL = 000011, state S12 JAL:  R[31] <- PC (= PC+4), PC <- {PC[31:28], addr, 00}
//        MemtoReg and RegDst are now 2 bits wide (mux3): 10 selects PC / register 31
module maindec (input            clk, reset,
                input      [5:0] op,
                output           pcwrite, memwrite, irwrite, regwrite,
                output           alusrca, branch, iord,
                output     [1:0] memtoreg, regdst,       // NEW: 2 bits (was 1)
                output     [1:0] alusrcb, pcsrc,
                output     [1:0] aluop,
                output reg [3:0] state);
  // state encoding
  parameter FETCH   = 4'd0;   // S0  IR <- Mem[PC], PC <- PC + 4
  parameter DECODE  = 4'd1;   // S1  A, B <- R[rs], R[rt]; ALUOut <- BTA
  parameter MEMADR  = 4'd2;   // S2  ALUOut <- A + SignImm
  parameter MEMRD   = 4'd3;   // S3  Data <- Mem[ALUOut]
  parameter MEMWB   = 4'd4;   // S4  R[rt] <- Data
  parameter MEMWR   = 4'd5;   // S5  Mem[ALUOut] <- B
  parameter RTYPEEX = 4'd6;   // S6  ALUOut <- A op B
  parameter RTYPEWB = 4'd7;   // S7  R[rd] <- ALUOut
  parameter BEQEX   = 4'd8;   // S8  if (A == B) PC <- ALUOut
  parameter ADDIEX  = 4'd9;   // S9  ALUOut <- A + SignImm
  parameter ADDIWB  = 4'd10;  // S10 R[rt] <- ALUOut
  parameter JEX     = 4'd11;  // S11 PC <- {PC[31:28], addr, 00}
  parameter JALEX   = 4'd12;  // S12 NEW: R[31] <- PC (= PC+4); PC <- {PC[31:28], addr, 00}
  // opcodes
  parameter LW = 6'b100011, SW = 6'b101011, RTYPE = 6'b000000;
  parameter BEQ = 6'b000100, ADDI = 6'b001000, J = 6'b000010;
  parameter JAL = 6'b000011;                            // NEW

  reg [3:0]  nextstate;
  reg [16:0] controls;                                  // 17 bits (was 15)

  // 1) state register
  always @(posedge clk or posedge reset)
    if (reset) state <= FETCH;
    else       state <= nextstate;

  // 2) next-state logic
  always @(*)
    case (state)
      FETCH:   nextstate = DECODE;
      DECODE:  case (op)
                 LW:      nextstate = MEMADR;
                 SW:      nextstate = MEMADR;
                 RTYPE:   nextstate = RTYPEEX;
                 BEQ:     nextstate = BEQEX;
                 ADDI:    nextstate = ADDIEX;
                 J:       nextstate = JEX;
                 JAL:     nextstate = JALEX;            // NEW
                 default: nextstate = 4'bx;     // illegal opcode
               endcase
      MEMADR:  nextstate = (op == LW) ? MEMRD : MEMWR;
      MEMRD:   nextstate = MEMWB;
      MEMWB:   nextstate = FETCH;
      MEMWR:   nextstate = FETCH;
      RTYPEEX: nextstate = RTYPEWB;
      RTYPEWB: nextstate = FETCH;
      BEQEX:   nextstate = FETCH;
      ADDIEX:  nextstate = ADDIWB;
      ADDIWB:  nextstate = FETCH;
      JEX:     nextstate = FETCH;
      JALEX:   nextstate = FETCH;                       // NEW
      default: nextstate = 4'bx;
    endcase

  // 3) output logic (Moore: depends on the state only)
  //    {PCWrite, MemWrite, IRWrite, RegWrite, ALUSrcA, Branch, IorD,
  //     MemtoReg[1:0], RegDst[1:0], ALUSrcB[1:0], PCSrc[1:0], ALUOp[1:0]}
  assign {pcwrite, memwrite, irwrite, regwrite, alusrca, branch, iord,
          memtoreg, regdst, alusrcb, pcsrc, aluop} = controls;
  always @(*)
    case (state)                 // pmirabi mm rr  bb pp aa
      FETCH:   controls = 17'b1010000_00_00_01_00_00;
      DECODE:  controls = 17'b0000000_00_00_11_00_00;
      MEMADR:  controls = 17'b0000100_00_00_10_00_00;
      MEMRD:   controls = 17'b0000001_00_00_00_00_00;
      MEMWB:   controls = 17'b0001000_01_00_00_00_00;
      MEMWR:   controls = 17'b0100001_00_00_00_00_00;
      RTYPEEX: controls = 17'b0000100_00_00_00_00_10;
      RTYPEWB: controls = 17'b0001000_00_01_00_00_00;
      BEQEX:   controls = 17'b0000110_00_00_00_01_01;
      ADDIEX:  controls = 17'b0000100_00_00_10_00_00;
      ADDIWB:  controls = 17'b0001000_00_00_00_00_00;
      JEX:     controls = 17'b1000000_00_00_00_10_00;
      JALEX:   controls = 17'b1001000_10_00_00_10_00;   // BUG 1: RegDst = 00 (writes rt, not $31)   // NEW: PCWrite, RegWrite, WD3=PC, A3=31, PCSrc=10
      default: controls = 17'bx;
    endcase
endmodule
