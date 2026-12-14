// signext: sign extension of a 16-bit immediate
module signext (input  [15:0] a,
                output [31:0] y);
  assign y = {16'b0, a};          // MUTATION (Lab 2, step 4): zero extension
endmodule
