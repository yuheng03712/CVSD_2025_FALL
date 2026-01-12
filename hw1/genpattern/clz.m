function result = clz(bin_x)
result = 16;
for i = 1:length(bin_x)
    if bin_x(i) == '1'
        result = i - 1; % Count leading zeros
        break;
    end
end
end