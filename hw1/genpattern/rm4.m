function result = rm4(bin_x,bin_y)
result = '';
len = length(bin_x);
for i = 1:len
    if(i<=3)
        result(i) = '0';
    elseif(strcmp(bin_x(i-3:i),bin_y(len-i+1:len-i+4)))
        result(i) = '1';
    else
        result(i) = '0';
    end
end
end