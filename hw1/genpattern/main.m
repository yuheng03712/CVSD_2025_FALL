clc;
clear;
format short;
I_0 = 'MY_INST0_I.dat';
O_0 = 'MY_INST0_O.dat';
I_1 = 'MY_INST1_I.dat';
O_1 = 'MY_INST1_O.dat';
I_2 = 'MY_INST2_I.dat';
O_2 = 'MY_INST2_O.dat';
I_3 = 'MY_INST3_I.dat';
O_3 = 'MY_INST3_O.dat';
I_4 = 'MY_INST4_I.dat';
O_4 = 'MY_INST4_O.dat';
I_5 = 'MY_INST5_I.dat';
O_5 = 'MY_INST5_O.dat';
I_6 = 'MY_INST6_I.dat';
O_6 = 'MY_INST6_O.dat';
I_7 = 'MY_INST7_I.dat';
O_7 = 'MY_INST7_O.dat';
I_8 = 'MY_INST8_I.dat';
O_8 = 'MY_INST8_O.dat';
I_MIX = 'MY_INSTMIX_I.dat';
O_MIX = 'MY_INSTMIX_O.dat';

PATCOUNT = 1000;
SEQ_LEN = 1500;
valid = fopen("./pattern/MY_VALID.dat","w");
valid_seq = ones(1,SEQ_LEN);
for i = 1:(SEQ_LEN - PATCOUNT)
    idx = 1;
    while(valid_seq(idx) == 0)
        idx = randi([1,SEQ_LEN]);
    end
    valid_seq(idx) = 0;
end
fprintf(valid,"%d\n",valid_seq);
fclose(valid);
genpt(I_0,O_0,repmat([0],1,PATCOUNT),PATCOUNT);
genpt(I_1,O_1,repmat([1],1,PATCOUNT),PATCOUNT);
genpt(I_2,O_2,repmat([2],1,PATCOUNT),PATCOUNT);
genpt(I_3,O_3,repmat([3],1,PATCOUNT),PATCOUNT);
genpt(I_4,O_4,repmat([4],1,PATCOUNT),PATCOUNT);
genpt(I_5,O_5,repmat([5],1,PATCOUNT),PATCOUNT);
genpt(I_6,O_6,repmat([6],1,PATCOUNT),PATCOUNT);
genpt(I_7,O_7,repmat([7],1,PATCOUNT),PATCOUNT);
genpt(I_8,O_8,repmat([8],1,PATCOUNT),PATCOUNT);
genpt(I_MIX,O_MIX,randi([0,8],1,PATCOUNT),PATCOUNT);

I_9 = fopen("./pattern/MY_INST9_I.dat","w");
O_9 = fopen("./pattern/MY_INST9_O.dat","w");
for p = 1:PATCOUNT
    matrix = zeros(8,8);
    for i = 1:8
        for j = 1:8
            matrix(i,j) = randi([0,3]);
        end
    end
    for i = 1:8
        fprintf(I_9,"%s",dec2bin(9,4));
        for j = 1:8
            fprintf(I_9,"%s",dec2bin(matrix(j,i),2));

        end
        fprintf(I_9,"%s\n",dec2bin(0,16));
    end
    matrix = matrix';
    for i = 1:8
        for j = 1:8
            fprintf(O_9,"%s",dec2bin(matrix(j,i),2));

        end
        fprintf(O_9,"\n");
    end
end
fclose(I_9);
fclose(O_9);