`timescale 1ns / 1ps


module Box_on_screen();

wire [3:0] vgaRed, vgaGreen, vgaBlue;
wire [9:0] V, H; //10 wide for same reason as below
wire [9:0] box_left, box_right, box_top, box_bottom, box_size; //10 wide since that fits decimal 800 and 525, which are screen size 
wire [11:0] box_color, background_color;
wire box;

wire Vsync, Hsync;
wire VsyncTop, VsyncBottom, HsyncLeft, HsyncRight;

assign box_color = 12'hFF0; // RED = F, GREEN = F, BLUE = 0 ==> YELLOW
assign background_color = 12'h000; // RED = 0, GREEN = 0, BLUE = 0 ==> BLACK
assign box_left = 10'd100; //100 px in
assign box_top = 10'd30; // 100 px down
assign box_size = 10'd5; // 5x5 box
assign box_right = box_left + box_size; //left start plus box width
assign box_bottom = box_top + box_size; //top start plus box height

//checks if current position is within box bounds, then sets the color corospondingly if its box or if its background
assign box = (H >= box_left) & (H <= box_right) & (V >= box_top) & (V <= box_bottom);
assign {vgaRed, vgaGreen, vgaBlue} = (box)? box_color : background_color;


//Vsync and Hsync implementation for drawing a box
// Vsync be low only from 490 to 491 vertical (starting at 1, not 0)
// Hsync be low only from 656 to 725 horozntal (starting at 1, not 0)
assign VsyncTop = 489;
assign VsyncBottom = 490;
assign HsyncLeft = 655;
assign HsyncRight = 750;
assign Vsync = ~( (V>=VsyncTop) & (V<=VsyncBottom) );
assign Hsync = ~( (H>=HsyncLeft) & (H<=HsyncRight) );



endmodule
