module SMC(
	// Input Ports
	mode,
	W_0, V_GS_0, V_DS_0,
	W_1, V_GS_1, V_DS_1,
	W_2, V_GS_2, V_DS_2,
	W_3, V_GS_3, V_DS_3,
	W_4, V_GS_4, V_DS_4,
	W_5, V_GS_5, V_DS_5,
	// Output Ports
	out_n
);

input [2:0] W_0, V_GS_0, V_DS_0;
input [2:0] W_1, V_GS_1, V_DS_1;
input [2:0] W_2, V_GS_2, V_DS_2;
input [2:0] W_3, V_GS_3, V_DS_3;
input [2:0] W_4, V_GS_4, V_DS_4;
input [2:0] W_5, V_GS_5, V_DS_5;
input [1:0] mode;
output reg [7:0] out_n; 	
  
  
wire [2:0] W_arr   [0:5];
wire [2:0] VGS_arr [0:5];
wire [2:0] VDS_arr [0:5];

assign W_arr[0] = W_0; 
assign W_arr[1] = W_1; 
assign W_arr[2] = W_2;
assign W_arr[3] = W_3;
assign W_arr[4] = W_4; 
assign W_arr[5] = W_5;

assign VGS_arr[0] = V_GS_0; assign VGS_arr[1] = V_GS_1; assign VGS_arr[2] = V_GS_2;
assign VGS_arr[3] = V_GS_3; assign VGS_arr[4] = V_GS_4; assign VGS_arr[5] = V_GS_5;

assign VDS_arr[0] = V_DS_0; assign VDS_arr[1] = V_DS_1; assign VDS_arr[2] = V_DS_2;
assign VDS_arr[3] = V_DS_3; assign VDS_arr[4] = V_DS_4; assign VDS_arr[5] = V_DS_5;

wire [9:0] calc_results [0:5]; 

genvar i;
generate
    for (i = 0; i < 6; i = i + 1) begin : G_CALC
        
        wire [2:0] A = (VGS_arr[i] > 0) ? (VGS_arr[i] - 1) : 3'd0;
        wire [2:0] B = VDS_arr[i];
        
        wire [3:0] A_x2 = {A, 1'b0};     
        wire [3:0] B_x2 = {B, 1'b0};    
        wire [4:0] val_mixed = A_x2 - B; 
        wire is_saturation = (A <= B);

        reg [4:0] mult_X;
        reg [4:0] mult_Y;
        reg [9:0] term;

        always @(*) begin
            mult_X = 0;
            mult_Y = 0;
            term   = 0;

            if (mode[0] == 1'b1) begin 
                if (is_saturation) begin
                    mult_X = A;
                    mult_Y = A;
                end else begin
                    mult_X = B;
                    mult_Y = val_mixed; // B * (2A - B)
                end
                term = mult_X * mult_Y;
            end 
            else begin 
                if (is_saturation) begin
                    term = A_x2; // 2A
                end else begin
                    term = B_x2; // 2B
                end
            end
        end

        wire [12:0] numerator = W_arr[i] * term;
        assign calc_results[i] = numerator / 3;

    end
endgenerate

  
  reg [9:0] n0, n1, n2, n3, n4, n5; 
  reg [9:0] t;
  
  always @(*) begin
    n0 = calc_results[0]; 
    n1 = calc_results[1]; 
    n2 = calc_results[2]; 
    n3 = calc_results[3]; 
    n4 = calc_results[4]; 
    n5 = calc_results[5];

    
    if(n0 < n1) begin t=n0; n0=n1; n1=t; end
    if(n2 < n3) begin t=n2; n2=n3; n3=t; end
    if(n4 < n5) begin t=n4; n4=n5; n5=t; end

    if(n0 < n2) begin t=n0; n0=n2; n2=t; end
    if(n1 < n3) begin t=n1; n1=n3; n3=t; end
    
    if(n2 < n4) begin t=n2; n2=n4; n4=t; end
    if(n3 < n5) begin t=n3; n3=n5; n5=t; end
    
    if(n0 < n1) begin t=n0; n0=n1; n1=t; end 
    if(n2 < n3) begin t=n2; n2=n3; n3=t; end
    if(n4 < n5) begin t=n4; n4=n5; n5=t; end
    
    if(n1 < n2) begin t=n1; n1=n2; n2=t; end
    if(n3 < n4) begin t=n3; n3=n4; n4=t; end
    if(n1 < n2) begin t=n1; n1=n2; n2=t; end
  end
  always @(*) begin
    
    case(mode)
        2'b00: out_n = (n3 + n4 + n5) / 3;
        2'b01: out_n = (3*n3 + 4*n4 + 5*n5) / 12;
        2'b10: out_n = (n0 + n1 + n2) / 3;
        2'b11: out_n = (3*n0 + 4*n1 + 5*n2) / 12;
        default : out_n = 0;
    endcase
  end
  
  
endmodule
