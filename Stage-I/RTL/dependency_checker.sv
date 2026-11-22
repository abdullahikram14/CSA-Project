module dependency_checker(input wire we0,we1,uses_a1,uses_b1,input wire [4:0] rd0,rd1,ra1,rb1,
    output wire raw,waw);
    assign raw=we0&&rd0!=0&&((uses_a1&&rd0==ra1)||(uses_b1&&rd0==rb1));
    assign waw=we0&&we1&&rd0!=0&&rd0==rd1;
endmodule
