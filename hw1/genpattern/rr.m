function out = rr(a,b)
%cpop
cont_a = dec2bin(a,16);
%b is guaranteed 0 to 16
cont_a = [cont_a,cont_a];
cont_a = reverse(cont_a);
out = '';

for i = 1:16
    out(i) = cont_a(i+b);

end
out = reverse(out);
end