module Encrypt(
    input [63:0]  plaintext  ,
    input [63:0]  secretKey  ,
    output [63:0] ciphertext 
);
    wire [63:0] temp[1:11],Key[1:11]; 

    AddRoundKey z (.currentState(plaintext),.roundKey(secretKey),.nextState(temp[1]));
    NextKey y0 (.currentKey(secretKey),.nextKey(Key[1]));

    genvar i;
    generate
    for(i=1;i<10;i=i+1)begin
        Round x (.currentState(temp[i]),.roundKey(Key[i]),.nextState(temp[i+1])); 
        NextKey y (.currentKey(Key[i]),.nextKey(Key[i+1]));
    end
    endgenerate

    Round x1 (.currentState(temp[10]),.roundKey(Key[10]),.nextState(ciphertext));
endmodule

module Round(
    input  [63:0] currentState ,
    input  [63:0] roundKey     ,
    output [63:0] nextState    
);
    wire [63:0] temp1,temp2;

    genvar i; 
    generate 
    for(i=0;i<64;i=i+4)begin
        SBox x (.in(currentState[i+3:i]),.out(temp1[i+3:i]));
    end
    endgenerate

    ShiftRows y (.currentState(temp1),.nextState(temp2));

    AddRoundKey z (.currentState(temp2),.roundKey(roundKey),.nextState(nextState));
endmodule

module SBox(
    input [3:0]in ,
    output [3:0]out
);
    assign out[3]=((in[3]^in[2])&~in[1]&~in[0])|(~(in[3]^in[2])&~in[1]&in[0])|(~in[3]&in[2]&in[1]&~in[0])|((in[3]|in[2])&in[1]&in[0]);
    assign out[2]=((~in[3]|in[2])&~in[1]&~in[0])|(in[3]&in[2]&~in[1]&in[0])|((in[3]^in[2])&in[1]&~in[0])|(~in[2]&in[1]&in[0]);
    assign out[1]=(~in[2]&~in[1]&~in[0])|(~in[1]&in[0])|((in[3]^in[2])&in[1]&~in[0]);
    assign out[0]=(in[2]&~in[1]&~in[0])|(~in[3]&~in[1]&in[0])|((in[3]|in[2])&in[1]&~in[0])|(in[3]&in[2]&in[1]&in[0]);
endmodule

module NextKey(
    input  [63:0] currentKey,
    output [63:0] nextKey
);
    assign nextKey[63:4]=currentKey[59:0];
    assign nextKey[3:0]=currentKey[63:60];
endmodule

module ShiftRows(
    input  [63:0] currentState ,
    output [63:0] nextState    
);
    assign nextState[15:0]=currentState[15:0];

    assign nextState[19:16]=currentState[31:28];
    assign nextState[31:20]=currentState[27:16];

    assign nextState[47:40]=currentState[39:32];
    assign nextState[39:32]=currentState[47:40];
    
    assign nextState[63:60]=currentState[51:48];
    assign nextState[59:48]=currentState[63:52];
endmodule

module AddRoundKey(
    input  [63:0] currentState ,
    input  [63:0] roundKey     ,
    output [63:0] nextState    
);
    assign nextState=currentState^roundKey;
endmodule