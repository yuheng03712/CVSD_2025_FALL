%clc;
%clear;
%format long;
function [] = genpt(in_file,out_file,inst_seq,PATCOUNT)
    ZERO = 0;
    %For Q6.10 coner input
    POS_MIN = 2^-10;
    NEG_MAX = -2^-10;
    POS_MAX = 2^5 - (2^-10);%for Q6.10
    NEG_MIN = -2^5;%for Q6.10
    %%FUNCT
    ADD = 0;
    SUB = 1;
    MAC = 2;
    SIN = 3;
    BGC = 4;
    LRCW = 5;
    RR = 6;%corner case when i_data_b = 0,16
    CLZ = 7; %corner case when i_data_b = 0,16
    RM4 = 8; %corner case When i_data_a = 0,0xff
    MT = 9;
   
    pattern = fopen(strcat('./pattern/',in_file),"w");
    golden_out = fopen(strcat('./pattern/',out_file),"w");
    
    %%Generate INPUT accordinhg to instruction
    i_data_a = zeros(1,PATCOUNT);
    i_data_b = zeros(1,PATCOUNT);
    
    for i = 1:PATCOUNT
        inst = inst_seq(i);
        fprintf(pattern,"%s",dec2bin(inst,4));
        if(inst == ADD)
            SPEICAL_IN = [POS_MAX,POS_MIN,ZERO,NEG_MAX,NEG_MIN];
            if(i<=length(SPEICAL_IN))
                x = fi(SPEICAL_IN(i),1,16,10,"RoundingMethod","Nearest");
                y = fi(SPEICAL_IN(i),1,16,10,"RoundingMethod","Nearest");
            else
                x = fi(randn,1,16,10,"RoundingMethod","Nearest");
                y = fi(randn,1,16,10,"RoundingMethod","Nearest");
            end
            i_data_a(i) = double(x);
            i_data_b(i) = double(y);
            fprintf(pattern,"%s%s\n",x.bin,y.bin);
        elseif(inst == SUB)
            SPEICAL_IN = [POS_MAX,POS_MIN,ZERO,NEG_MAX,POS_MIN,NEG_MIN,NEG_MAX];
            SPEICAL_IN2 = [NEG_MIN,POS_MAX,NEG_MAX,NEG_MIN,POS_MAX,NEG_MIN,POS_MAX];
            if(i<=length(SPEICAL_IN))
                x = fi(SPEICAL_IN(i),1,16,10,"RoundingMethod","Nearest");
                y = fi(SPEICAL_IN2(i),1,16,10,"RoundingMethod","Nearest");
            else
                x = fi(randn,1,16,10,"RoundingMethod","Nearest");
                y = fi(randn,1,16,10,"RoundingMethod","Nearest");
            end
            i_data_a(i) = double(x);
            i_data_b(i) = double(y);
            fprintf(pattern,"%s%s\n",x.bin,y.bin);
        elseif(inst == MAC)
            if(i <= PATCOUNT/2)
                x = fi((POS_MIN + (POS_MAX - POS_MIN)*rand)*0.1,1,16,10,"RoundingMethod","Nearest");
                y = fi((POS_MIN + (POS_MAX - POS_MIN)*rand)*0.1,1,16,10,"RoundingMethod","Nearest");
            else
                x = fi((POS_MIN + (POS_MAX - POS_MIN)*rand)*0.1,1,16,10,"RoundingMethod","Nearest");
                y = fi((NEG_MIN+ (NEG_MAX - NEG_MIN)*rand)*0.1,1,16,10,"RoundingMethod","Nearest");
            end
            i_data_a(i) = double(x);
            i_data_b(i) = double(y);
            fprintf(pattern,"%s%s\n",x.bin,y.bin);
        elseif(inst == SIN)
            SPECIAL_IN = [-1,0,+1,POS_MIN,NEG_MAX];
            if(i<=length( SPECIAL_IN))
                x = SPECIAL_IN(i);
            else
                x = -1 + (1 - -1)*rand;
            end
            x = fi(x,1,16,10,"RoundingMethod","Nearest");
            i_data_a(i) = double(x);
            i_data_b(i) = 0;
            fprintf(pattern,"%s%s\n",x.bin,dec2bin(0,16));
        elseif(inst == BGC)
            i_data_a(i) = randi([0,2^16-1]);
            i_data_b(i) = 0;
            fprintf(pattern,"%s%s\n",dec2bin(i_data_a(i),16),dec2bin(i_data_b(i),16));
        elseif(inst == LRCW)
            SPECAIL_IN = [0,2^16-1];
            if(i <= length(SPECAIL_IN))
                i_data_a(i) = SPECAIL_IN(i);
            else
                i_data_a(i) = randi([0,2^16-1]);
            end
            i_data_b(i) = randi([0,2^16-1]);
            fprintf(pattern,"%s%s\n",dec2bin(i_data_a(i),16),dec2bin(i_data_b(i),16));
         elseif(inst == RR)
            SPECAIL_IN = [0,16];
            if(i <= length(SPECAIL_IN))
                i_data_b(i) = SPECAIL_IN(i);
            else
                i_data_b(i) = randi([0,16]);
            end
            i_data_a(i) = randi([0,2^16-1]);
            fprintf(pattern,"%s%s\n",dec2bin(i_data_a(i),16),dec2bin(i_data_b(i),16));
        elseif(inst == CLZ)
            SPECAIL_IN = [0,2^16-1];
            if(i <= length(SPECAIL_IN))
                i_data_a(i) = SPECAIL_IN(i);
            else
                i_data_a(i) = randi([0,2^16-1]);
            end
            i_data_b(i) = 0;
            fprintf(pattern,"%s%s\n",dec2bin(i_data_a(i),16),dec2bin(0,16));
        elseif(inst == RM4)
            i_data_a(i) = randi([0,2^16-1]);
            i_data_b(i) = randi([0,2^16-1]);
            fprintf(pattern,"%s%s\n",dec2bin(i_data_a(i),16),dec2bin(i_data_b(i),16));
        end
    end
    %operation
    mac_reg  = 0; %Q16.20
    FIX_1_6 = fi(-1/6,1,16,10,"RoundingMethod","Nearest");
    FIX_1_6 = double(FIX_1_6);
    FIX_1_120 = fi(1/120,1,16,10,"RoundingMethod","Nearest");
    FIX_1_120 = double(FIX_1_120);
    for i = 1:PATCOUNT
        inst = inst_seq(i);
        x = i_data_a(i);
        y = i_data_b(i);
        if(inst == ADD)
            out = fi(x+y,1,16,10,"OverflowAction","Saturate");
            out = out.bin;
        elseif(inst == SUB)
            out = fi(x-y,1,16,10,"OverflowAction","Saturate");
            out = out.bin;
        elseif(inst == MAC)
            tmp = x*y + mac_reg;
            mac_reg = fi(tmp,1,36,20,"OverflowAction","Saturate");
            out = fi(tmp,1,16,10,"RoundingMethod","Nearest","OverflowAction","Saturate");
            out = out.bin;
        elseif(inst == SIN)
            out = fi(x + FIX_1_6*x^3 + FIX_1_120*x^5,1,16,10,"RoundingMethod","Nearest","OverflowAction","Saturate");
            %out = softplus(x);
            out = out.bin;
        elseif(inst == BGC)
            %dec2bin(x)
            x_shifted = bitshift(x,-1);
            
            %dec2bin(x)
            out = xor_u(dec2bin(x,16),dec2bin(x_shifted,16));
        elseif(inst == LRCW)
            out = lrcw(x,y);
        elseif(inst == RR)
            out = rr(x,y);
        elseif(inst == CLZ)
            x = dec2bin(x,16);
            out = clz(x);
            out = dec2bin(out,16);
        elseif(inst == RM4)
            x = dec2bin(x,16);
            y = dec2bin(y,16);
            out = rm4(x,y); 
        end
        %fprintf(pattern,"%s%s\n",i_data_a,i_data_b);
        fprintf(golden_out,"%s\n",out);
    end
    fclose(pattern);
    fclose(golden_out);
end