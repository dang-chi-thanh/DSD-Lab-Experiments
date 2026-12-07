// maindec (one-hot version, Lab Exercise 9 Exercise 2): main controller = a Moore FSM
//   CHANGED: state register = 12 flip-flops, one-hot codes; 'state' output = binary state number (for tb/LEDs)
//   state register + next-state logic (op) + output logic (state only)
module maindec (input            clk, reset,
                input      [5:0] op,
                output           pcwrite, memwrite, irwrite, regwrite,
                output           alusrca, branch, iord, memtoreg, regdst,
                output     [1:0] alusrcb, pcsrc,
                output     [1:0] aluop,
                output reg [3:0] state);        // binary state number (unchanged port)
  // state encoding
  parameter FETCH   = 12'b000000000001;   // S0  IR <- Mem[PC], PC <- PC + 4
  parameter DECODE  = 12'b000000000010;   // S1  A, B <- R[rs], R[rt]; ALUOut <- BTA
  parameter MEMADR  = 12'b000000000100;   // S2  ALUOut <- A + SignImm
  parameter MEMRD   = 12'b000000001000;   // S3  Data <- Mem[ALUOut]
  parameter MEMWB   = 12'b000000010000;   // S4  R[rt] <- Data
  parameter MEMWR   = 12'b000000100000;   // S5  Mem[ALUOut] <- B
  parameter RTYPEEX = 12'b000001000000;   // S6  ALUOut <- A op B
  parameter RTYPEWB = 12'b000010000000;   // S7  R[rd] <- ALUOut
  parameter BEQEX   = 12'b000100000000;   // S8  if (A == B) PC <- ALUOut
  parameter ADDIEX  = 12'b001000000000;   // S9  ALUOut <- A + SignImm
  parameter ADDIWB  = 12'b010000000000;  // S10 R[rt] <- ALUOut
  parameter JEX     = 12'b100000000000;  // S11 PC <- {PC[31:28], addr, 00}
  // opcodes
  parameter LW = 6'b100011, SW = 6'b101011, RTYPE = 6'b000000;
  parameter BEQ = 6'b000100, ADDI = 6'b001000, J = 6'b000010;

  reg [11:0] onehot, nextstate;   // CHANGED: 12 flip-flops
  reg [14:0] controls;

  // 1) state register
  always @(posedge clk or posedge reset)
    if (reset) onehot <= FETCH;
    else       onehot <= nextstate;

  // 2) next-state logic
  always @(*)
    case (onehot)
      FETCH:   nextstate = DECODE;
      DECODE:  case (op)
                 LW:      nextstate = MEMADR;
                 SW:      nextstate = MEMADR;
                 RTYPE:   nextstate = RTYPEEX;
                 BEQ:     nextstate = BEQEX;
                 ADDI:    nextstate = ADDIEX;
                 J:       nextstate = JEX;
                 default: nextstate = 12'bx;    // illegal opcode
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
      default: nextstate = 12'bx;
    endcase

  // 3) output logic (Moore: depends on the state only)
  assign {pcwrite, memwrite, irwrite, regwrite, alusrca, branch, iord,
          memtoreg, regdst, alusrcb, pcsrc, aluop} = controls;
  always @(*)
    case (onehot)                // pmirabimr  bb pp aa
      FETCH:   controls = 15'b101000000_01_00_00;
      DECODE:  controls = 15'b000000000_11_00_00;
      MEMADR:  controls = 15'b000010000_10_00_00;
      MEMRD:   controls = 15'b000000100_00_00_00;
      MEMWB:   controls = 15'b000100010_00_00_00;
      MEMWR:   controls = 15'b010000100_00_00_00;
      RTYPEEX: controls = 15'b000010000_00_00_10;
      RTYPEWB: controls = 15'b000100001_00_00_00;
      BEQEX:   controls = 15'b000011000_00_01_01;
      ADDIEX:  controls = 15'b000010000_10_00_00;
      ADDIWB:  controls = 15'b000100000_00_00_00;
      JEX:     controls = 15'b100000000_00_10_00;
      default: controls = 15'bx;
    endcase
  // NEW: binary number of the state (S0..S11) for the testbench and the LEDs
  always @(*)
    case (onehot)
      FETCH: state = 4'd0;
      DECODE: state = 4'd1;
      MEMADR: state = 4'd2;
      MEMRD: state = 4'd3;
      MEMWB: state = 4'd4;
      MEMWR: state = 4'd5;
      RTYPEEX: state = 4'd6;
      RTYPEWB: state = 4'd7;
      BEQEX: state = 4'd8;
      ADDIEX: state = 4'd9;
      ADDIWB: state = 4'd10;
      JEX: state = 4'd11;
      default: state = 4'bx;
    endcase
endmodule
