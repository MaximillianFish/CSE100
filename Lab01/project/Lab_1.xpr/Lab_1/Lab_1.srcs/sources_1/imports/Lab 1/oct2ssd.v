module oct2ssd
  (input d2
  ,input d1
  ,input d0
  ,input btnD

  ,output CA
  ,output CB
  ,output CC
  ,output CD
  ,output CE
  ,output CF
  ,output CG
  ,output DP
  ,output AN0
  ,output AN1
  ,output AN2
  ,output AN3
   );
   
//        Logic of display
        assign DP = btnD;
        assign CA = ~( (d1) | (~d2 & ~d0) | (d2 & d0) );
        assign CB = ~( (~d2) | (~d1 & ~d0) | (d1 & d0));
        assign CC = ~( (d2) | (d0) | (~d2 & ~d1) );
        assign CD = ~( (d1 & ~d0) | (~d2 & ~d0) | (~d2 & d1) | (d2 & ~d1 & d0) );
        assign CE = ~( (~d2 & ~d0) | (d1 & ~d0) );
        assign CF = ~( (d2) | (~d1 & ~d0) );
        assign CG = ~( (~d2 & d1) | (d2 & ~d0) | (d2 & ~d1) );
        
//      Screen segments
        assign AN0 = 0;
        assign AN1 = 1;
        assign AN2 = 1;
        assign AN3 = 1;
        
  

endmodule
