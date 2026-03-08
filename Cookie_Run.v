`timescale 1ns / 1ps

module final (clk, rst, hsync, vsync, vga_r, vga_g, vga_b, ps2_clk, ps2_data, s1, s4, switch1, switch8, led, segleft, segright, enleft, enright);

input  clk, rst, ps2_clk, ps2_data, s1, s4, switch1, switch8;
output  hsync,vsync;
output  [3:0] vga_r, vga_g, vga_b;
output  reg  [15:0] led;
output  reg  [7:0]  segleft, segright;
output  reg  [3:0]  enleft, enright;
   
wire  pclk,valid;
wire  [9:0] h_cnt,v_cnt;
reg   [11:0] vga_data;

wire  [13:0] rom_dout_14;  // brick3
reg   [13:0] rom_addr_14;  
wire  [12:0] rom_dout_13 [5:0];  // run*2 bone*4
reg   [12:0] rom_addr_13 [5:0]; 
wire  [11:0] rom_dout_12 [6:0];  // slide*2  brick1  brick2*3  pill 
reg   [11:0] rom_addr_12 [6:0]; 
wire  [10:0] rom_dout_11 [7:0];  // money
reg   [10:0] rom_addr_11 [9:0]; 


// logo
reg   [9:0] logo_x_man_run,logo_y_man_run,logo_x_man_slide,logo_y_man_slide;
reg   [9:0] logo_x_ghost_run,logo_y_ghost_run,logo_x_ghost_slide,logo_y_ghost_slide;
reg   [11:0] logo_x1_brick1,logo_y1_brick1;
reg   [9:0] logo_x1_brick2,logo_y1_brick2,logo_x2_brick2,logo_y2_brick2,logo_x3_brick2,logo_y3_brick2,logo_x_brick3,logo_y_brick3;   
reg   [11:0] logo_x1_money,logo_y1_money; ///*****
reg   [9:0] logo_x2_money,logo_y2_money,logo_x3_money,logo_y3_money,logo_x4_money,logo_y4_money,logo_x5_money,logo_y5_money,logo_x6_money,logo_y6_money,logo_x7_money,logo_y7_money;
reg   [9:0] logo_x_pill,logo_y_pill,logo_x1_bone,logo_y1_bone,logo_x2_bone,logo_y2_bone,logo_x3_bone,logo_y3_bone,logo_x4_bone,logo_y4_bone;   

// xy
reg   [9:0] man_x, man_y;
reg   [9:0] ghost_run_x, ghost_run_y, ghost_slide_x, ghost_slide_y;
reg   [11:0] brick1_x1,brick1_y1;               
reg   [9:0] brick2_x1,brick2_y1,brick2_x2,brick2_y2,brick2_x3,brick2_y3;  
reg   [9:0] brick3_x,brick3_y; 
reg   [11:0] money_x1,money_y1; ////**
reg   [9:0] money_x2,money_y2,money_x3,money_y3,pill_x,pill_y;
reg   [9:0] bone_x1,bone_y1,bone_x2,bone_y2,bone_x3,bone_y3,bone_x4,bone_y4;
reg   bone1,bone2,bone3,bone4;
reg   [4:0] count_bone, count_attack;

wire  [3:0] x; // J=3'b001 S=3'b010 E=3'b011 A=3'b100
reg   touch,fall,touch_pill,pill_timeup;
reg   touch_money1,touch_money2,touch_money3,touch_money4,touch_money5,touch_money6,touch_money7;
reg   show_money1,show_money2,show_money3,show_money4,show_money5,show_money6,show_money7;
reg   show_pill,show_bone1,show_bone2,show_bone3,show_bone4;
reg   [2:0] life;
reg   [6:0] score;
reg   [3:0] m,n; // score m十位 n個位
reg   [5:0] step;
reg   [2:0] count_jump;
reg   [2:0] jump_cc;
reg   clk_select;
reg   [2:0] win_x;
reg   [2:0] die_x;

reg   [3:0] state,nextstate;
parameter [3:0] stop=4'd0, run=4'd1, slide=4'd2, jump=4'd3, die_man_run=4'd4, die_man_slide=4'd5, win_man_run=4'd6, win_man_slide=4'd7, 
                ghost_run=4'd8, ghost_slide=4'd9, ghost_jump=4'd10, die_ghost_run=4'd11, die_ghost_slide=4'd12, win_ghost_run=4'd13, win_ghost_slide=4'd14; 


SyncGeneration  U1 (.pclk(pclk), .reset(rst), .hSync(hsync), .vSync(vsync), .dataValid(valid), .hDataCnt(h_cnt), .vDataCnt(v_cnt));
dcm_25M  U0(.clk_in1(clk), .clk_out1(pclk), .reset(!rst)); 


logo_rom_brick3  uu0 (.clka(pclk), .addra(rom_addr_14), .douta(rom_dout_14));

logo_rom_man_run  uu1 (.clka(pclk), .addra(rom_addr_13[0]), .douta(rom_dout_13[0])); 
logo_rom_ghost_run  uu2 (.clka(pclk), .addra(rom_addr_13[1]), .douta(rom_dout_13[1])); 
logo_rom_bone  uu3 (.clka(pclk), .addra(rom_addr_13[2]), .douta(rom_dout_13[2])); 
logo_rom_bone  uu4 (.clka(pclk), .addra(rom_addr_13[3]), .douta(rom_dout_13[3]));   
logo_rom_bone  uu5 (.clka(pclk), .addra(rom_addr_13[4]), .douta(rom_dout_13[4]));  
logo_rom_bone  uu6 (.clka(pclk), .addra(rom_addr_13[5]), .douta(rom_dout_13[5]));    

logo_rom_man_slide_1  uu7 (.clka(pclk), .addra(rom_addr_12[0]), .douta(rom_dout_12[0])); 
logo_rom_ghost_slide  uu8 (.clka(pclk), .addra(rom_addr_12[1]), .douta(rom_dout_12[1])); 
logo_rom_brick2  uu9 (.clka(pclk), .addra(rom_addr_12[2]), .douta(rom_dout_12[2]));
logo_rom_brick2  uu10 (.clka(pclk), .addra(rom_addr_12[3]), .douta(rom_dout_12[3]));
logo_rom_brick2  uu11 (.clka(pclk), .addra(rom_addr_12[4]), .douta(rom_dout_12[4]));
logo_rom_pill  uu12 (.clka(pclk), .addra(rom_addr_12[5]), .douta(rom_dout_12[5]));
logo_rom_brick1  uu13 (.clka(pclk), .addra(rom_addr_12[6]), .douta(rom_dout_12[6]));

logo_rom_money  uu14 (.clka(pclk), .addra(rom_addr_11[0]), .douta(rom_dout_11[0])); 
logo_rom_money  uu15 (.clka(pclk), .addra(rom_addr_11[1]), .douta(rom_dout_11[1])); 
logo_rom_money  uu16 (.clka(pclk), .addra(rom_addr_11[2]), .douta(rom_dout_11[2])); 
logo_rom_money  uu17 (.clka(pclk), .addra(rom_addr_11[3]), .douta(rom_dout_11[3])); 
logo_rom_money  uu18 (.clka(pclk), .addra(rom_addr_11[4]), .douta(rom_dout_11[4])); 
logo_rom_money  uu19 (.clka(pclk), .addra(rom_addr_11[5]), .douta(rom_dout_11[5])); 
logo_rom_money  uu20 (.clka(pclk), .addra(rom_addr_11[6]), .douta(rom_dout_11[6])); 

keyboard  K1 (.ps2_clk(ps2_clk), .ps2_data(ps2_data), .rst(rst), .x(x));

debounce_acc D1 (.clk_debounce2(clk_debounce2), .rst(rst), .sig_in(s1), .sig_out(down));
debounce D4 (.clk_debounce1(clk_debounce1), .sig_in(s4), .sig_out(up));
//debounce D1 (.clk_debounce1(clk_debounce1), .sig_in(s1), .sig_out(down));

//seg (clk_seg, rst, switch1, life, m, n, segleft, segright, enleft, enright);
//led (.clk_select(clk_select), .rst(rst), .switch1(switch1), .life(life), .state(state), .led(led));

// logo area
assign logo_area_floor = ((v_cnt>=10'd360) & (v_cnt<10'd360+10'd40) & (h_cnt>=10'd80) & (h_cnt<10'd80+10'd480) 
                    & (state==ghost_run || state==ghost_slide || state==ghost_jump || state==die_ghost_run || state==die_ghost_slide || state==win_ghost_run|| state==win_ghost_slide)) ? 1'b1 : 1'b0;
assign logo_area_man_run = ((v_cnt>=logo_y_man_run) & (v_cnt<logo_y_man_run+10'd80) & (h_cnt>=logo_x_man_run) & (h_cnt<logo_x_man_run+10'd80)
                   & (state==run || state==stop || state==jump || state==win_man_run || state==die_man_run)) ? 1'b1 : 1'b0; 
assign logo_area_man_slide =((v_cnt>=logo_y_man_slide) & (v_cnt<logo_y_man_slide+10'd40) & (h_cnt>=logo_x_man_slide) & (h_cnt<logo_x_man_slide+10'd80) 
                   & (state==slide || state==win_man_slide || state==die_man_slide)) ? 1'b1 : 1'b0; 
assign logo_area_ghost_run = ((v_cnt>=logo_y_ghost_run) & (v_cnt<logo_y_ghost_run+10'd80) & (h_cnt>=logo_x_ghost_run) & (h_cnt<logo_x_ghost_run+10'd80)
                    & (state==ghost_run || state==ghost_jump || state==win_ghost_run || state==die_ghost_run)) ? 1'b1 : 1'b0; 
assign logo_area_ghost_slide =((v_cnt>=logo_y_ghost_slide) & (v_cnt<logo_y_ghost_slide+10'd40) & (h_cnt>=logo_x_ghost_slide) & (h_cnt<logo_x_ghost_slide+10'd80) 
                   & (state==ghost_slide || state==win_ghost_slide || state==die_ghost_slide)) ? 1'b1 : 1'b0;  
                                                   
assign logo_area_brick1_1 = ((v_cnt>=logo_y1_brick1) & (v_cnt<logo_y1_brick1+10'd80) & (h_cnt>=logo_x1_brick1) & (h_cnt<logo_x1_brick1+10'd40)) ? 1'b1 : 1'b0;
assign logo_area_brick2_1 = ((v_cnt>=logo_y1_brick2) & (v_cnt<logo_y1_brick2+10'd40) & (h_cnt>=logo_x1_brick2) & (h_cnt<logo_x1_brick2+10'd80))? 1'b1 : 1'b0;
assign logo_area_brick2_2 = ((v_cnt>=logo_y2_brick2) & (v_cnt<logo_y2_brick2+10'd40) & (h_cnt>=logo_x2_brick2) & (h_cnt<logo_x2_brick2+10'd80)) ? 1'b1 : 1'b0;
assign logo_area_brick2_3 = ((v_cnt>=logo_y3_brick2) & (v_cnt<logo_y3_brick2+10'd40) & (h_cnt>=logo_x3_brick2) & (h_cnt<logo_x3_brick2+10'd80)) ? 1'b1 : 1'b0;
assign logo_area_brick3 = ((v_cnt>=logo_y_brick3) & (v_cnt<logo_y_brick3+10'd240) & (h_cnt>=logo_x_brick3) & (h_cnt<logo_x_brick3+10'd120)) ? 1'b1 : 1'b0;

assign logo_area_bone_1 = ((v_cnt>=logo_y1_bone) & (v_cnt<logo_y1_bone+10'd80) & (h_cnt>=logo_x1_bone) & (h_cnt<logo_x1_bone+10'd80) & (show_bone1==0)) ? 1'b1 : 1'b0;
assign logo_area_bone_2 = ((v_cnt>=logo_y2_bone) & (v_cnt<logo_y2_bone+10'd80) & (h_cnt>=logo_x2_bone) & (h_cnt<logo_x2_bone+10'd80) & (show_bone2==0)) ? 1'b1 : 1'b0;
assign logo_area_bone_3 = ((v_cnt>=logo_y3_bone) & (v_cnt<logo_y3_bone+10'd80) & (h_cnt>=logo_x3_bone) & (h_cnt<logo_x3_bone+10'd80) & (show_bone3==0)) ? 1'b1 : 1'b0;
assign logo_area_bone_4 = ((v_cnt>=logo_y4_bone) & (v_cnt<logo_y4_bone+10'd80) & (h_cnt>=logo_x4_bone) & (h_cnt<logo_x4_bone+10'd80) & (show_bone4==0)) ? 1'b1 : 1'b0;
assign logo_area_pill = ((v_cnt>=logo_y_pill) & (v_cnt<logo_y_pill+10'd40) & (h_cnt>=logo_x_pill) & (h_cnt<logo_x_pill+10'd80) & (show_pill==0)) ? 1'b1 : 1'b0;

assign logo_area_money_1 = ((v_cnt>=logo_y1_money) & (v_cnt<logo_y1_money+10'd40) & (h_cnt>=logo_x1_money) & (h_cnt<logo_x1_money+10'd40) & (show_money1==0)) ? 1'b1 : 1'b0;
assign logo_area_money_2 = ((v_cnt>=logo_y2_money) & (v_cnt<logo_y2_money+10'd40) & (h_cnt>=logo_x2_money) & (h_cnt<logo_x2_money+10'd40) & (show_money2==0)) ? 1'b1 : 1'b0;
assign logo_area_money_3 = ((v_cnt>=logo_y3_money) & (v_cnt<logo_y3_money+10'd40) & (h_cnt>=logo_x3_money) & (h_cnt<logo_x3_money+10'd40) & (show_money3==0)) ? 1'b1 : 1'b0;
assign logo_area_money_4 = ((v_cnt>=logo_y4_money) & (v_cnt<logo_y4_money+10'd40) & (h_cnt>=logo_x4_money) & (h_cnt<logo_x4_money+10'd40) & (show_money4==0)) ? 1'b1 : 1'b0;
assign logo_area_money_5 = ((v_cnt>=logo_y5_money) & (v_cnt<logo_y5_money+10'd40) & (h_cnt>=logo_x5_money) & (h_cnt<logo_x5_money+10'd40) & (show_money5==0)) ? 1'b1 : 1'b0;
assign logo_area_money_6 = ((v_cnt>=logo_y6_money) & (v_cnt<logo_y6_money+10'd40) & (h_cnt>=logo_x6_money) & (h_cnt<logo_x6_money+10'd40) & (show_money6==0)) ? 1'b1 : 1'b0;
assign logo_area_money_7 = ((v_cnt>=logo_y7_money) & (v_cnt<logo_y7_money+10'd40) & (h_cnt>=logo_x7_money) & (h_cnt<logo_x7_money+10'd40) & (show_money7==0)) ? 1'b1 : 1'b0;

// rom_addr 
always @ (posedge pclk or negedge rst)   
begin
    if (!rst) 
    begin
        rom_addr_14<=0; 
        rom_addr_13[0]<=0; rom_addr_13[1]<=0; rom_addr_13[2]<=0; rom_addr_13[3]<=0; rom_addr_13[4]<=0; rom_addr_13[5]<=0;
        rom_addr_12[0]<=0; rom_addr_12[1]<=0; rom_addr_12[2]<=0; rom_addr_12[3]<=0; rom_addr_12[4]<=0; rom_addr_12[5]<=0; 
        rom_addr_11[0]<=0; rom_addr_11[1]<=0; rom_addr_11[2]<=0; rom_addr_11[3]<=0; rom_addr_11[4]<=0; rom_addr_11[5]<=0; rom_addr_11[6]<=0; 
        vga_data <= 12'h000;
    end 
    else 
    begin
        if (valid==1)
        begin
//            if (logo_area_total==1) vga_data <= 12'h000;
//            else if (logo_area_floor==1) vga_data <= 12'hfff; 
            if( h_cnt<=80 || h_cnt>560 || v_cnt<=80 || v_cnt>360) begin vga_data <= 12'h000; end  // 背景白色
            else if(h_cnt>=81 && h_cnt<120 && v_cnt>=81 && v_cnt<240) begin vga_data <= 12'hfff; end
            
            else if (logo_area_brick3==1) begin rom_addr_14 <= rom_addr_14 + 1; vga_data <= rom_dout_14; end
            
            else if (logo_area_man_run==1) begin rom_addr_13[0] <= rom_addr_13[0] + 1; vga_data <= rom_dout_13[0]; end 
            else if (logo_area_ghost_run==1) begin rom_addr_13[1] <= rom_addr_13[1] + 1; vga_data <= rom_dout_13[1]; end 
            else if (logo_area_bone_1==1) begin rom_addr_13[2] <= rom_addr_13[2] + 1; vga_data <= rom_dout_13[2]; end 
            else if (logo_area_bone_2==1) begin rom_addr_13[3] <= rom_addr_13[3] + 1; vga_data <= rom_dout_13[3]; end
            else if (logo_area_bone_3==1) begin rom_addr_13[4] <= rom_addr_13[4] + 1; vga_data <= rom_dout_13[4]; end  
            else if (logo_area_bone_4==1) begin rom_addr_13[5] <= rom_addr_13[5] + 1; vga_data <= rom_dout_13[5]; end 
                        
            else if (logo_area_man_slide==1) begin rom_addr_12[0] <= rom_addr_12[0] + 1; vga_data <= rom_dout_12[0]; end
            else if (logo_area_ghost_slide==1) begin rom_addr_12[1] <= rom_addr_12[1] + 1; vga_data <= rom_dout_12[1]; end
            else if (logo_area_brick2_1==1) begin rom_addr_12[2] <= rom_addr_12[2] + 1; vga_data <= rom_dout_12[2]; end
            else if (logo_area_brick2_2==1) begin rom_addr_12[3] <= rom_addr_12[3] + 1; vga_data <= rom_dout_12[3]; end
            else if (logo_area_brick2_3==1) begin rom_addr_12[4] <= rom_addr_12[4] + 1; vga_data <= rom_dout_12[4]; end
            else if (logo_area_pill==1) begin rom_addr_12[5] <= rom_addr_12[5] + 1; vga_data <= rom_dout_12[5]; end
                      
            else if (logo_area_money_1==1) begin rom_addr_11[0] <= rom_addr_11[0] + 1; vga_data <= rom_dout_11[0]; end
            else if (logo_area_money_2==1) begin rom_addr_11[1] <= rom_addr_11[1] + 1; vga_data <= rom_dout_11[1]; end
            else if (logo_area_money_3==1) begin rom_addr_11[2] <= rom_addr_11[2] + 1; vga_data <= rom_dout_11[2]; end
            else if (logo_area_money_4==1) begin rom_addr_11[3] <= rom_addr_11[3] + 1; vga_data <= rom_dout_11[3]; end
            else if (logo_area_money_5==1) begin rom_addr_11[4] <= rom_addr_11[4] + 1; vga_data <= rom_dout_11[4]; end
            else if (logo_area_money_6==1) begin rom_addr_11[5] <= rom_addr_11[5] + 1; vga_data <= rom_dout_11[5]; end
            
            else if (logo_area_brick1_1==1) begin rom_addr_12[6]<= rom_addr_12[6] + 1; vga_data <= 12'hd75; end  
            else if (logo_area_floor==1) vga_data <= 12'h828;    
            
            else  
            begin 
                rom_addr_14<=rom_addr_14; 
                rom_addr_13[0]<=rom_addr_13[0]; rom_addr_13[1]<=rom_addr_13[1]; rom_addr_13[2]<=rom_addr_13[2]; rom_addr_13[3]<=rom_addr_13[3]; rom_addr_13[4]<=rom_addr_13[4]; rom_addr_13[5]<=rom_addr_13[5];
                rom_addr_12[0]<=rom_addr_12[0]; rom_addr_12[1]<=rom_addr_12[1]; rom_addr_12[2]<=rom_addr_12[2]; rom_addr_12[3]<=rom_addr_12[3]; rom_addr_12[4]<=rom_addr_12[4]; rom_addr_12[5]<=rom_addr_12[5]; rom_addr_12[6]<= rom_addr_12[6];  
                rom_addr_11[0]<=rom_addr_11[0]; rom_addr_11[1]<=rom_addr_11[1]; rom_addr_11[2]<=rom_addr_11[2]; rom_addr_11[3]<=rom_addr_11[3]; rom_addr_11[4]<=rom_addr_11[4]; rom_addr_11[5]<=rom_addr_11[5]; rom_addr_11[6]<=rom_addr_11[6]; 
                vga_data <= 12'hfff;
            end
         end
         else 
         begin
            if (v_cnt == 0) 
            begin
                rom_addr_14<=0; 
                rom_addr_13[0]<=0; rom_addr_13[1]<=0; rom_addr_13[2]<=0; rom_addr_13[3]<=0; rom_addr_13[4]<=0; rom_addr_13[5]<=0;
                rom_addr_12[0]<=0; rom_addr_12[1]<=0; rom_addr_12[2]<=0; rom_addr_12[3]<=0; rom_addr_12[4]<=0; rom_addr_12[5]<=0; rom_addr_12[6]<=0; 
                rom_addr_11[0]<=0; rom_addr_11[1]<=0; rom_addr_11[2]<=0; rom_addr_11[3]<=0; rom_addr_11[4]<=0; rom_addr_11[5]<=0; rom_addr_11[6]<=0; 
                vga_data <= 12'h000;
            end 
            else 
            begin 
                rom_addr_14<=rom_addr_14; 
                rom_addr_13[0]<=rom_addr_13[0]; rom_addr_13[1]<=rom_addr_13[1]; rom_addr_13[2]<=rom_addr_13[2]; rom_addr_13[3]<=rom_addr_13[3]; rom_addr_13[4]<=rom_addr_13[4]; rom_addr_13[5]<=rom_addr_13[5];
                rom_addr_12[0]<=rom_addr_12[0]; rom_addr_12[1]<=rom_addr_12[1]; rom_addr_12[2]<=rom_addr_12[2]; rom_addr_12[3]<=rom_addr_12[3]; rom_addr_12[4]<=rom_addr_12[4]; rom_addr_12[5]<=rom_addr_12[5]; rom_addr_12[6]<= rom_addr_12[6]; 
                rom_addr_11[0]<=rom_addr_11[0]; rom_addr_11[1]<=rom_addr_11[1]; rom_addr_11[2]<=rom_addr_11[2]; rom_addr_11[3]<=rom_addr_11[3]; rom_addr_11[4]<=rom_addr_11[4]; rom_addr_11[5]<=rom_addr_11[5]; rom_addr_11[6]<=rom_addr_11[6]; 
                vga_data <= 12'h000;
            end
         end
    end
end

//always @ (posedge pclk or negedge rst)
//begin
//    if(!rst) begin vga_data <= 12'h000; end
//    else 
//    begin
//        if(valid==1)
//        begin
//            if (logo_area_floor==1) vga_data <= 12'hfff; 
//            else if (logo_area_man_run==1) vga_data <= rom_dout[0];
//            else if (logo_area_man_slide==1) vga_data <= rom_dout[1];
//            else if (logo_area_brick1_1==1) vga_data <= 12'ha55;
//            else if (logo_area_brick2_1==1) vga_data <= rom_dout[2];
//            else if (logo_area_brick2_2==1) vga_data <= rom_dout[3];
//            else if (logo_area_brick2_3==1) vga_data <= rom_dout[4];
//            else if (logo_area_money_1==1) vga_data <= rom_dout[5];
//            else if (logo_area_money_2==1) vga_data <= rom_dout[6];
//            else  vga_data <= 12'h000;
//        end
//    else vga_data <= 12'h000;
//    end
//end

assign {vga_r,vga_g,vga_b} = vga_data;

////////////////////////////////////////////////////////////////////////////////////////

// 座標轉換

always @ (*) 
begin
    logo_x_man_run = 80+40*(man_x);
    logo_y_man_run = 400-40*(man_y)-80;
    logo_x_man_slide = 80+40*(man_x);
    logo_y_man_slide = 400-40*(man_y)-40;
    logo_x_ghost_run = 80+40*(man_x);
    logo_y_ghost_run = 400-40*(man_y)-80;
    logo_x_ghost_slide = 80+40*(man_x);
    logo_y_ghost_slide= 400-40*(man_y)-40;
    logo_x1_brick1 = 80+40*(brick1_x1);
    logo_y1_brick1 = 400-120;
    logo_x1_brick2 = 80+40*(brick2_x1);
    logo_y1_brick2 = 400-120;
    logo_x2_brick2 = 80+40*(brick2_x2);
    logo_y2_brick2 = 400-120;  
    logo_x3_brick2 = 80+40*(brick2_x3);
    logo_y3_brick2 = 400-120;  
    logo_x1_money = 80+40*(money_x1);
    logo_y1_money = 400-40*(money_y1)-40;
    logo_x2_money = 80+40*(money_x2);
    logo_y2_money = 400-40*(money_y2)-40;
    logo_x3_money = 80+40*(money_x3);
    logo_y3_money = 400-40*(money_y3)-40;
   // logo_x_pill,logo_y_pill,logo_x_bone,logo_y_bone;  
end

//////////////////////////////////////////////////////////////////////////////////////////////
// frequency divider

reg  [29:0] counter30;
reg  [5:0]  counterclk1,counterclk2;

//reg  clk_1hz,clk_2hz;

always @ (posedge clk or negedge rst)
begin
    if(!rst) counter30 <= 30'd0;
    else counter30 <= counter30 + 1'b1;
end

//assign clk_100hz = counter30[19]; // 計算  1hz 和 2hz clk

assign clk_seg = counter30[15]; 
assign clk_debounce1 = counter30[13]; 
assign clk_debounce2 = counter30[15]; 
assign clk_add_score = counter30[24];
assign clk_1hz = counter30[25];
assign clk_2hz = counter30[24]; 

//always @ (posedge clk_100hz or negedge rst)
//begin    
//    if(!rst) begin counterclk1 <= 30'd0;  clk_1hz<=0; end
//    else if(counterclk1==30'd25) begin clk_1hz<= ~ clk_1hz; counterclk1 <= 0; end
//    else counterclk1 <= counterclk1 + 1'b1;
//end

//always @ (posedge clk_100hz or negedge rst)
//begin    
//    if(!rst) begin counterclk2 <= 30'd0; clk_2hz<=0; end
//    else if(counterclk2==30'd50) begin clk_2hz<= ~ clk_2hz; counterclk2 <= 0; end
//    else counterclk2 <= counterclk2 + 1'b1;
//end

always @ (*)
begin
    if(state==die_man_run || state==die_man_slide) clk_select = clk_2hz;
    else if(switch1==0) clk_select = clk_1hz;
    else if(switch1==1) 
    begin 
         if(step>=30) clk_select = clk_2hz;
         else clk_select = clk_1hz;
    end
    else clk_select = 0;


end

//////////////////////////////////////////////////////////////////////////////////

// FSM
always @ (posedge clk or negedge rst)
begin
    if(!rst) state <= stop;
    else begin state <= nextstate; end
end

always @ (*)
begin
    
    case(state)
        stop: 
        begin 
            if(switch8==1) nextstate =  run;
            else  nextstate =  stop;
        end
        
        run: 
        begin 
            if((switch1==0 && up==1) || (switch1==1 && x==3'b001)) nextstate = jump;
            else if((switch1==0 && down==1) || (switch1==1 && x==3'b010)) nextstate = slide;
            else if(touch==1) begin nextstate = die_man_run; end
            else if((switch1==0 && step>=46) || (switch1==1 && step>=90)) begin nextstate = win_man_run; end
            else if(switch1==1 && touch_pill==1) begin nextstate = ghost_run; end
            else  nextstate = run;
        end
        
        slide:
        begin 
            if((switch1==0 && down==0) || (switch1==1 && x!=3'b010)) nextstate = run;             
            else if(touch==1) begin nextstate = die_man_slide; end 
            else if((switch1==0 && step>=46) || (switch1==1 && step>=90)) begin nextstate = win_man_slide; end
            else if(switch1==1 && touch_pill==1) begin nextstate = ghost_slide; end
            else  nextstate = slide; 
        end 
        
        jump:  
        begin 
            if(fall==1) nextstate = run;
            else if(touch==1) begin nextstate = die_man_run; end  
            else if((switch1==0 && step>=46) || (switch1==1 && step>=90)) begin nextstate = win_man_run; end 
            else if(switch1==1 && touch_pill==1) begin nextstate = ghost_jump; end
            else  nextstate = jump; 
        end 
               
        ghost_run: 
        begin
            if(switch1==1 && pill_timeup==1) begin nextstate = run; end
            else if(switch1==1 && x==3'b001) nextstate = ghost_jump;
            else if(switch1==1 && x==3'b010) nextstate = ghost_slide;
            else if(touch==1) begin nextstate = die_ghost_run; end
            else if(switch1==1 && step>=90) begin nextstate = win_ghost_run; end            
            else  nextstate = ghost_run;
        end
        
        ghost_slide:
        begin
            if(switch1==1 && pill_timeup==1) begin nextstate = slide; end  
            else if(switch1==1 && x!=3'b010) nextstate = ghost_run;             
            else if(touch==1) begin nextstate = die_ghost_slide; end 
            else if(switch1==1 && step>=90) begin nextstate = win_ghost_slide;  end            
            else  nextstate = ghost_slide; 
        end
        
        ghost_jump:
        begin
            if(switch1==1 && pill_timeup==1) begin nextstate = jump; end
            else if(fall==1) nextstate = ghost_run;
            else if(touch==1) begin nextstate = die_ghost_run; end  
            else if(switch1==1 && step>=90) begin nextstate = win_ghost_run; end 
            else  nextstate = ghost_jump; 
               
        end
        
        win_man_run: begin  nextstate = (rst==0) ? stop : win_man_run; end 
        win_man_slide: begin  nextstate = (rst==0) ? stop : win_man_slide; end 
        die_man_run: begin  nextstate = (rst==0) ? stop : die_man_run; end 
        die_man_slide: begin  nextstate = (rst==0) ? stop : die_man_slide; end
        win_ghost_run: begin  nextstate = (rst==0) ? stop : win_ghost_run; end 
        win_ghost_slide: begin  nextstate = (rst==0) ? stop : win_ghost_slide; end 
        die_ghost_run: begin  nextstate = (rst==0) ? stop : die_ghost_run; end 
        die_ghost_slide: begin  nextstate = (rst==0) ? stop : die_ghost_slide; end 
        
    endcase   
end

/////////////////////////////////////////////////////////////////

// touch touch_money

always @ (posedge clk, negedge rst) 
begin
    if(!rst)
    begin
        touch_money1<=0; touch_money2<=0; touch_money3<=0; touch<=0; show_money1<=0; show_money2<=0; show_money3<=0;
    end

    else 
    begin
    
    if(state==run|state==jump)  
    begin
            if(money_x1==11) show_money1<=0;
            else if(money_x2==11) show_money2<=0;
            else if(money_x3==11) show_money3<=0;
            else 
            begin 
            
            if((man_x+1==money_x1 && man_y-1==money_y1) || (man_x+1==money_x1 && man_y+1==money_y1))  
            begin
                        if((man_x+1==money_x1||man_x==money_x1) && (man_y==money_y1 || man_y+1==money_y1)) begin touch_money1<=1; show_money1<=1; end
                        else begin touch_money1<=0; show_money1<=show_money1; end
            end       
            else 
            begin
                        if((man_x+1==money_x1) && (man_y==money_y1 || man_y+1==money_y1))  begin touch_money1<=1; show_money1<=1; end
                        else begin touch_money1<=0; show_money1<=show_money1; end
             end
             end
            
//            if(man_x+1==money_x2 && man_y-1==money_y2) 
//                begin
//                        if((man_x+1==money_x2||man_x==money_x2) && (man_y==money_y2 || man_y+1==money_y2)) begin touch_money2<=1; show_money2<=1; end
//                        else begin touch_money2<=0; show_money2<=show_money2; end
//                end       
//            else 
//                begin
//                        if((man_x+1==money_x2) && (man_y==money_y2 || man_y+1==money_y2))  begin touch_money2<=1; show_money2<=1; end
//                        else begin touch_money2<=0; show_money2<=show_money2; end
//                end
                
//            if(man_x+1==money_x3 && man_y-1==money_y3) 
//                begin
//                        if((man_x+1==money_x3||man_x==money_x3) && (man_y==money_y3 || man_y+1==money_y3)) begin touch_money3<=1; show_money3<=1; end
//                        else begin touch_money3<=0; show_money3<=show_money3; end
//                end       
//            else 
//                begin
//                        if((man_x+1==money_x3) && (man_y==money_y3 || man_y+1==money_y3))  begin touch_money3<=1; show_money3<=1; end
//                        else begin touch_money3<=0; show_money3<=show_money3; end
//                end
    end 
    
    else if(state==slide)
    begin
                        if(money_x1==11) show_money1<=0;
                        else if(money_x2==11) show_money2<=0;
                        else if(money_x3==11) show_money3<=0;
                        else 
                        begin 
                        
                            if((man_x+1==money_x1) && (man_y==money_y1 ))  begin touch_money1<=1; show_money1<=1; end
                            else begin touch_money1<=0; show_money1<=show_money1; end
                            if((man_x+1==money_x2) && (man_y==money_y2 ))  begin touch_money2<=1; show_money2<=1; end
                            else begin touch_money2<=0; show_money2<=show_money2; end
                            if((man_x+1==money_x3) && (man_y==money_y3 ))  begin touch_money3<=1; show_money3<=1; end
                            else begin touch_money3<=0; show_money3<=show_money3; end
                        end
            
    end
    else if (state==win_man_run || state==win_man_slide || state==die_man_run || state==die_man_slide)  
    begin 
        touch_money1<=0; show_money1<=show_money1; touch_money2<=0; show_money2<=show_money2;touch_money3<=0; show_money3<=show_money3; 
    end
    else begin touch_money1<=0; show_money1<=show_money1; touch_money2<=0; show_money2<=show_money2;touch_money3<=0; show_money3<=show_money3; end
    
    
    if(state==run|state==jump)
        if((man_x+1==brick1_x1 || man_x==brick1_x1) && ( man_y==brick1_y1 || man_y==brick1_y1+1 || man_y+1==brick1_y1 || man_y+1==brick1_y1+1 )) touch<=1;
        else if((man_x==brick2_x1 || man_x==brick2_x1+1 || man_x+1==brick2_x1 || man_x+1==brick2_x1+1) && ( man_y==brick2_y1 || man_y+1==brick2_y1 )) touch<=1;
        else if((man_x==brick2_x2 || man_x==brick2_x2+1 || man_x+1==brick2_x2 || man_x+1==brick2_x2+1) && ( man_y==brick2_y2 || man_y+1==brick2_y2 )) touch<=1;
        else if((man_x==brick2_x3 || man_x==brick2_x3+1 || man_x+1==brick2_x3 || man_x+1==brick2_x3+1) && ( man_y==brick2_y3 || man_y+1==brick2_y3 )) touch<=1;
        else touch<=0;
    else if(state==slide)
        if((man_x+1==brick1_x1 || man_x==brick1_x1) && ( man_y==brick1_y1 || man_y==brick1_y1+1 )) touch<=1;
        else if((man_x==brick2_x1 || man_x==brick2_x1+1 || man_x+1==brick2_x1 || man_x+1==brick2_x1+1) && ( man_y==brick2_y1  )) touch<=1;
        else if((man_x==brick2_x2 || man_x==brick2_x2+1 || man_x+1==brick2_x2 || man_x+1==brick2_x2+1) && ( man_y==brick2_y2  )) touch<=1;
        else if((man_x==brick2_x3 || man_x==brick2_x3+1 || man_x+1==brick2_x3 || man_x+1==brick2_x3+1) && ( man_y==brick2_y3  )) touch<=1;
        else touch<=0;
    else touch<=0;
    end
end
/////////////////////////////////////////////////////////////////////////

//   life

always @ (posedge clk_select  or negedge rst)
begin
    if(!rst) 
            if(switch1==0)life<=1;
            else life<=3;
    else if (state==die_man_run || state==die_man_slide) life<=0;
    else 
    begin
        life<=1;
//        if (switch1==0 && touch==1) begin life<=life-1; end
//        else if (switch1==0 && touch==0) life<=life;
//        else life<=life;

    end
end

////////////////////////////////////////////////////////////////////////////////////////
//score
always @ (posedge clk_select, negedge rst) begin 
    if(rst==0 || nextstate==stop) 
        begin score <= 0; end 
    else if (nextstate==die_man_run || nextstate==die_man_slide || nextstate==win_man_run || nextstate==win_man_slide) score <= score;
    else
        begin
            if(touch_money1) score <= score + 2 ;
           
            else if(touch_money2) score <= score + 2 ;
           
            else if(touch_money3) score <= score + 2 ;
            else score <= score;
        end
end

////score
//always @ (*) 
//begin 
//    if(rst==0 || nextstate==stop) 
//        begin score = 0; end 
//    else
//        begin
//            if(touch_money1==1 ||touch_money2==1 || touch_money3==1) 
//            begin
//                case(score)
//                0: score=2;
//                2: score=4;
//                4: score=6;
//                6: score=8;
//                8: score=10;
//                10: score=12;
//                12: score=14;
//                14: score=16;
//                16: score=18;
//                18: score=20;
//                default: score=99;
//                endcase            
//            end
//            else
//            begin
//                case(score)
//                0: score=0;
//                2: score=2;
//                4: score=4;
//                6: score=6;
//                8: score=8;
//                10: score=10;
//                12: score=12;
//                14: score=14;
//                16: score=16;
//                18: score=18;
//                default: score=89;
//                endcase            
//            end
//    end
//end

/////////////////////////////////////////////////

// 分數轉換
always @ (*)
begin
    if(score<10) begin m=0; n=score; end
    else if( score >= 10 && score < 20 ) begin m=1; n=score-10; end
    else if( score >= 20 && score < 30 ) begin m=2; n=score-20; end 
    else if( score >= 30 && score < 40 ) begin m=3; n=score-30; end 
    else if( score >= 40 && score < 50 ) begin m=4; n=score-40; end 
    else if( score >= 50 && score < 60 ) begin m=5; n=score-50; end 
    else if( score >= 60 && score < 70 ) begin m=6; n=score-60; end
    else if( score >= 70 && score < 80 ) begin m=7; n=score-70; end 
    else if( score >= 80 && score < 90 ) begin m=8; n=score-80; end
    else if( score >= 90 && score < 100 ) begin m=9; n=score-90; end 
    else begin m=0; n=0; end //error    
end

///////////////////////////////////////////////////////////////////////////////////////

// move
always @ (posedge clk_select, negedge rst) 
begin  
    if(!rst) 
    begin
        if(switch1==0)
        begin
            man_x<=3; man_y<=1; 
            money_x1<=8;money_y1<=2;money_x2<=17;money_y2<=1;money_x3<=19;money_y3<=1;
            brick1_x1<=11;brick1_y1<=1;
            brick2_x1<=17;brick2_y1<=2;brick2_x2<=20;brick2_y2<=2;brick2_x3<=23;brick2_y3<=2;
            count_jump<=0;fall<=0; step <= 0;
        end
        else 
        begin
           // pill_x pill_y 
            man_x<=3; man_y<=1; 
            money_x1<=8;money_y1<=1;money_x2<=12;money_y2<=1;
            money_x3<=16;money_y2<=1;
            brick1_x1<=18;brick1_y1<=1;
            brick2_x1<=16;brick2_y1<=2;brick2_x2<=19;brick2_y2<=2;brick2_x3<=22;brick2_y3<=2;
            count_jump<=0;fall<=0; step <= 0;
        end
    end
    
    else
    if(switch1==0)
    begin
            if(state==stop ||state==die_man_run || state==die_man_slide || state==win_man_run || state==win_man_slide)
            begin
                        money_x1<=money_x1;money_y1<=money_y1;money_x2<=money_x2;money_y2<=money_y2;money_x3<=money_x3;money_y3<=money_y3;
                        brick1_x1<=brick1_x1;brick1_y1<=brick1_y1;
                        brick2_x1<=brick2_x1;brick2_y1<=brick2_y1;brick2_x2<=brick2_x2;brick2_y2<=brick2_y2;brick2_x3<=brick2_x3;brick2_y3<=brick2_y3;
            end
            else
            begin
                        money_x1<=(money_x1==0)?60:money_x1-1;
                        money_x2<=(money_x2==0)?13:money_x2-1;
                        money_x3<=(money_x3==0)?13:money_x3-1;
                        
                        brick1_x1<=(brick1_x1==0)?60:brick1_x1-1;
                        brick2_x1<=(brick2_x1==0)?13:brick2_x1-1;
                        brick2_x2<=(brick2_x2==0)?13:brick2_x2-1;
                        brick2_x3<=(brick2_x3==0)?13:brick2_x3-1;
                        if(switch1==0&step==46) step<=0;
                        else if (switch1==0 & step<46 & state!=win_man_run & state!=win_man_slide & state!=die_man_run & state!=die_man_slide) step<=step+1;
                        else if (switch1==1&step==56) step<=step;
                        else if (switch1==1 & step<56 & state!=win_man_run & state!=win_man_slide & state!=die_man_run & state!=die_man_slide) step<=step+1;
                        else step<=step;
                        
             end
            
            case(state)
                stop:
                begin
                        man_x<=3; man_y<=1; //man_slide_x<=12; man_slide_y<=1;
                        //ghost_run_x<=12; ghost_run_y<=1; ghost_slide_x<=12; ghost_slide_y<=1;
                end
                run:
                begin
                        man_x<=man_x;
                        man_y<=man_y;
                        fall<=0;count_jump<=0;
                end
                slide:
                begin
                        man_x<=man_x;man_y<=man_y;
                end
                jump:
                begin
                        man_x<=man_x;
                        if(count_jump<3) begin man_y<=man_y+1; count_jump<=count_jump+1; end
                        else if ((count_jump>=3) && (count_jump<6)) begin man_y<=man_y-1; count_jump<=count_jump+1; end
                        else if (count_jump==6) begin man_y<=man_y; count_jump<=0; fall<=1;end
                        else begin man_y<=man_y; count_jump<=count_jump; man_x<=man_x+2;end      //////* 
//                        if(jump_cc!=0) 
//                        begin
//                            if(count_jump<3) begin man_y<=man_y+1; count_jump<=count_jump+1; end
//                            else if ((count_jump>=3) && (count_jump<6)) begin man_y<=man_y-1; count_jump<=count_jump+1; end
//                            else if (count_jump==6) begin man_y<=man_y; count_jump<=0; fall<=1; jump_cc<=jump_cc+1;end
//                            else begin man_y<=man_y; count_jump<=count_jump; man_x<=man_x+1;end      //////* 
//                        end 
//                        else                
                end
                win_man_run: begin man_x<=man_x; man_y<=man_y; end 
                win_man_slide: begin man_x<=man_x; man_y<=man_y; end 
                die_man_run: begin man_x<=man_x; man_y<=man_y; end
                die_man_slide: begin man_x<=man_x; man_y<=man_y; end   
                    
                default: begin man_x<=man_x; man_y<=man_y; end 
            endcase
        end
    else
        
        begin
            if(state==stop)
                begin
                        money_x1<=8;money_y1<=1;money_x2<=12;money_y2<=1;money_x3<=16;money_y2<=1;
                        brick1_x1<=18;brick1_y1<=1;
                        brick2_x1<=7;brick2_y1<=2;brick2_x2<=10;brick2_y2<=2;brick2_x3<=13;brick2_y3<=2;
                end
            else
                begin
                        money_x1<=(money_x1==0)?16:money_x1-1;
                        money_x2<=(money_x2==0)?16:money_x2-1;
                        money_x3<=(money_x3==0)?16:money_x3-1;
                        
                        brick1_x1<=(brick1_x1==0)?16:brick1_x1-1;
                        brick2_x1<=(brick2_x1==0)?16:brick2_x1-1;
                        brick2_x2<=(brick2_x2==0)?16:brick2_x2-1;
                        brick2_x3<=(brick2_x3==0)?16:brick2_x3-1;
                        if(switch1==0&step==30) step<=0;
                        else if (switch1==0 & step<30 & state!=win_man_run  & state!=win_man_slide & state!=die_man_run  & state!=die_man_slide ) step<=step+1;
                        else if (switch1==1&step==60) step<=step;
                        else if (switch1==1 & step<60 & state!=win_man_run  & state!=win_man_slide & state!=die_man_run  & state!=die_man_slide) step<=step+1;
                        else step<=step;
                        
                end
            
            case(state)
                stop:
                    begin
                        man_x<=3; man_y<=1; //man_slide_x<=12; man_slide_y<=1;
                        //ghost_run_x<=12; ghost_run_y<=1; ghost_slide_x<=12; ghost_slide_y<=1;
                    end
                run:
                    begin
                        man_x<=man_x;
                        man_y<=man_y;
                    end
                slide:
                    begin
                        man_x<=man_x; 
                        man_y<=man_y;
                    end
                jump:
                    begin
                        man_x<=man_x;
                        if(count_jump<3) begin man_y<=man_y+1; count_jump<=count_jump+1; end
                        else if(count_jump>=3 && count_jump<6) begin man_y<=man_y-1; count_jump<=count_jump+1; end
                        else if (count_jump==6) begin man_y<=man_y; count_jump<=0; fall<=1; end
                        else  man_x<=man_x+1;                //////////////////////////////////        
                    end
                ghost_run:
                    begin
                        man_x<=man_x;
                        man_y<=man_y;
                        if(bone1) bone_x1<=bone_x1+1; 
                        if(bone2 & (bone_x1-bone_x2>=2)) bone_x2<=bone_x2+1;
                    end
                ghost_slide:
                    begin
                        man_x<=man_x; 
                        man_y<=man_y;
                    end
                ghost_jump:
                    begin
                        man_x<=man_x;
                        if(count_jump<3) begin man_y<=man_y+1; count_jump<=count_jump+1; end
                        else if(count_jump>=3 && count_jump<6) begin man_y<=man_y-1; count_jump<=count_jump+1; end
                        else begin man_y<=man_y; count_jump<=0; fall<=1; end                        
                    end
                win_man_run: begin man_x<=man_x; man_y<=man_y; end 
                win_man_slide: begin man_x<=man_x; man_y<=man_y; end 
                die_man_run: begin man_x<=man_x; man_y<=man_y; end
                die_man_slide: begin man_x<=man_x; man_y<=man_y; end       
                default:begin man_x<=man_x; man_y<=man_y; end 
                endcase
        end    
end
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// segleft
always @ (posedge clk_seg or negedge rst)  
begin
    if(rst==0 || state==stop)
    begin
        enleft <= 4'b1000;
        segleft <= 8'b0;   
    end
    else
    begin
        if (enleft==4'b1000) enleft <= 4'b0001;
        else if (enleft==4'b0001) enleft <= 4'b1000;
        else enleft <= enleft; //error
        
        if(enleft==4'b1000) // 第一顆 個位數字
        begin
                case(life) 
                    4'b0000: segleft <= 8'b1111_1100;  // 0
                    4'b0001: segleft <= 8'b0110_0000;  // 1
                    4'b0010: segleft <= 8'b1101_1010;  // 2
                    4'b0011: segleft <= 8'b1111_0010;  // 3
                    4'b0100: segleft <= 8'b0110_0110;  // 4
                    4'b0101: segleft <= 8'b1011_0110;  // 5
                    4'b0110: segleft <= 8'b1011_1110;  // 6
                    4'b0111: segleft <= 8'b1110_0100;  // 7
                    4'b1000: segleft <= 8'b1111_1110;  // 8
                    4'b1001: segleft <= 8'b1111_0110;  // 9
                    default: segleft <= 8'b0000_0000;  //error
                endcase

        end

        
        else if(enleft==4'b0001) // 第四顆
        begin
            if(switch1==0) segleft <=  8'b0110_0000;  //  levvel 1     
            else segleft <= 8'b1101_1010;  //  levvel 2
        end  
        else segleft <= 8'b0000_0000;  //error     
    end       
 end
 
// segright 
 always @ (posedge clk_seg or negedge rst)  
begin
    if(rst==0 || state==stop)
    begin
        enright <= 4'b0001;
        segright <= 8'b0;   
    end
    else
    begin
        if (enright==4'b0010) enright <= 4'b0001;
        else if (enright==4'b0001) enright <= 4'b0010;
        else enright <= enright; //error
        
        if(enright==4'b0001) // 第二顆 
        begin
                case(m) 
                    4'b0000: segright <= 8'b1111_1100;  // 0
                    4'b0001: segright <= 8'b0110_0000;  // 1
                    4'b0010: segright <= 8'b1101_1010;  // 2
                    4'b0011: segright <= 8'b1111_0010;  // 3
                    4'b0100: segright <= 8'b0110_0110;  // 4
                    4'b0101: segright <= 8'b1011_0110;  // 5
                    4'b0110: segright <= 8'b1011_1110;  // 6
                    4'b0111: segright <= 8'b1110_0100;  // 7
                    4'b1000: segright <= 8'b1111_1110;  // 8
                    4'b1001: segright <= 8'b1111_0110;  // 9
                    default: segright <= 8'b0000_0000;  //error
                endcase
        end
        
        else if(enright==4'b0010) // 第一顆 
        begin
                case(n) 
                    4'b0000: segright <= 8'b1111_1100;  // 0
                    4'b0001: segright <= 8'b0110_0000;  // 1
                    4'b0010: segright <= 8'b1101_1010;  // 2
                    4'b0011: segright <= 8'b1111_0010;  // 3
                    4'b0100: segright <= 8'b0110_0110;  // 4
                    4'b0101: segright <= 8'b1011_0110;  // 5
                    4'b0110: segright <= 8'b1011_1110;  // 6
                    4'b0111: segright <= 8'b1110_0100;  // 7
                    4'b1000: segright <= 8'b1111_1110;  // 8
                    4'b1001: segright <= 8'b1111_0110;  // 9
                    default: segright <= 8'b0000_0000;  //error
                endcase
        end
        else segright <= 8'b0000_0000;  //error          
    end       
 end

///////////////////////////////////////////////////////

// led
reg  [5:0] counter_led;
reg a;

//led
always @ (posedge clk_select, negedge rst) 
begin
    if(rst==0 || state==stop)
    begin
        led <= 16'b0;
        counter_led <= 1;
        a <= 0;
    end
    else if((switch1==0) && (state==run || state==slide || state==jump))
    begin
        
        if(counter_led==1) begin led=16'b1000_0000_0000_0000; counter_led <= counter_led+1; end
        else if(counter_led==2) begin  led=16'b0100_0000_0000_0000; counter_led <= counter_led+1; end
        else if(counter_led==3)  begin led=16'b0010_0000_0000_0000; counter_led <= counter_led+1; end
        else if(counter_led==4) begin  led=16'b0001_0000_0000_0000; counter_led <= counter_led+1; end
        else if(counter_led==5) begin  led=16'b0000_1000_0000_0000; counter_led <= counter_led+1; end
        else if(counter_led==6)  begin led=16'b0000_0100_0000_0000; counter_led <= counter_led+1; end
        else if(counter_led==7)  begin led=16'b0000_0010_0000_0000; counter_led <= counter_led+1; end
        else if(counter_led==8) begin  led=16'b0000_0001_0000_0000;  counter_led <= counter_led+1; end
        else if(counter_led==9)  begin led=16'b0000_0000_1000_0000;  counter_led <= counter_led+1; end
        else if(counter_led==10) begin  led=16'b0000_0000_0100_0000;  counter_led <= counter_led+1; end
        else if(counter_led==11) begin  led=16'b0000_0000_0010_0000;  counter_led <= counter_led+1; end
        else if(counter_led==12)  begin led=16'b0000_0000_0001_0000;  counter_led <= counter_led+1; end
        else if(counter_led==13)  begin led=16'b0000_0000_0000_1000;  counter_led <= counter_led+1; end
        else if(counter_led==14) begin  led=16'b0000_0000_0000_0100; counter_led <= counter_led+1; end 
        else if(counter_led==15)  begin led=16'b0000_0000_0000_0010;  counter_led <= counter_led+1; end
        else if(counter_led==16) begin  led=16'b0000_0000_0000_0001;   counter_led <= counter_led+1; end      
        else if(counter_led==17)  begin led=16'b0000_0000_0000_0010;  counter_led <= counter_led+1; end
        else if(counter_led==18) begin  led=16'b0000_0000_0000_0100;  counter_led <= counter_led+1; end
        else if(counter_led==19)  begin led=16'b0000_0000_0000_1000;  counter_led <= counter_led+1; end
        else if(counter_led==20) begin  led=16'b0000_0000_0001_0000;  counter_led <= counter_led+1; end
        else if(counter_led==21)  begin led=16'b0000_0000_0010_0000; counter_led <= counter_led+1; end
        else if(counter_led==22)  begin led=16'b0000_0000_0100_0000;  counter_led <= counter_led+1; end
        else if(counter_led==23) begin  led=16'b0000_0000_1000_0000; counter_led <= counter_led+1; end
        else if(counter_led==24) begin  led=16'b0000_0001_0000_0000; counter_led <= counter_led+1; end
        else if(counter_led==25) begin  led=16'b0000_0010_0000_0000; counter_led <= counter_led+1; end
        else if(counter_led==26) begin  led=16'b0000_0100_0000_0000; counter_led <= counter_led+1; end
        else if(counter_led==27) begin  led=16'b0000_1000_0000_0000; counter_led <= counter_led+1; end
        else if(counter_led==28) begin  led=16'b0001_0000_0000_0000; counter_led <= counter_led+1; end
        else if(counter_led==29) begin led=16'b0010_0000_0000_0000; counter_led <= counter_led+1; end
        else if(counter_led==30) begin led=16'b0100_0000_0000_0000; counter_led <= 1;end
        else led <= 16'b0;
    end    
    else if(state==die_man_run || state==die_man_slide)
    begin
        a <= ~ a;
        if(a==1)  led <= 16'b1111_1111_1111_1111;
        else led <= 16'b0;
    end
    else if(state==win_man_run || state==win_man_slide)
    begin
        led <= 16'b1111_1111_1111_1111;
    end
    
    else led <= 16'b0;
end

///////////////////////////////////////////////////////////////////////////////////////////////////


endmodule


