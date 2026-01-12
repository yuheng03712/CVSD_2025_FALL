function result = xor_u(bin_a,bin_b)
result = '';
for i = 1:length(bin_a)
    if(bin_a(i) == bin_b(i))
        result(i) = '0';
    else
        result(i) = '1';
    end

end
end