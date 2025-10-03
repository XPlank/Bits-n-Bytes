module adder (
    input a,
    input b,
    input cin,
    output sum,
    output cout
);
    // Fill in the logic for the adder
    assign cout = a&b | a&!b&cin | !a&b&cin;
    assign sum = a^b^cin;
endmodule
