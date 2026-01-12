function out = lrcw(a,b)
%cpop
a_bin = dec2bin(a,16);
b_bin = dec2bin(b,16);
%b_bin_inv = b_bin;
cnt = 0;
for i = 1 :length(a_bin)
    if(a_bin(i) == '1')
        cnt = cnt + 1;
    end
end
cont_b = [b_bin,b_bin];
for i = 17:32
    if(cont_b(i) == '1')
        cont_b(i) = '0';
    else
        cont_b(i) = '1';
    end

end
%cont_b
out = '';
for i = 1:16
    out(i) = cont_b(i+cnt);
end

end