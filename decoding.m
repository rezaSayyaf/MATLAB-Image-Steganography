function decoded_message = decoding(coded_image, Mapset, blockSize, varThreshold)

[rows, cols] = size(coded_image);

selected_BlocksRows = [];
selected_BlocksCols = [];
selected_BlocksVar = [];

for r = 1:blockSize:(rows - blockSize + 1)
    for c = 1:blockSize:(cols - blockSize + 1)
        block_copy = coded_image(r:r+blockSize-1, c:c+blockSize-1);
        blockZeroLSB = double(bitand(block_copy, 254));
        block_Var = var(blockZeroLSB(:));
        
        if block_Var > varThreshold
            selected_BlocksRows = [selected_BlocksRows, r];
            selected_BlocksCols = [selected_BlocksCols, c];
            selected_BlocksVar = [selected_BlocksVar , block_Var];
        end
    end
end

[~, sort_Indices] = sort(selected_BlocksVar, 'descend');
selected_BlocksRows = selected_BlocksRows(sort_Indices);
selected_BlocksCols = selected_BlocksCols(sort_Indices);

decoded_Bits = [];

for b = 1:length(selected_BlocksRows)
    r_start = selected_BlocksRows(b);
    c_start = selected_BlocksCols(b);
    
    block_copy = coded_image(r_start:r_start+blockSize-1, c_start:c_start+blockSize-1);
    
    for i = 1:blockSize
        for j = 1:blockSize
            pixelVal = block_copy(i, j);
            decoded_Bits = [decoded_Bits, bitand(pixelVal, 1)];
        end
    end
end

decoded_message = '';
num_Bits = length(decoded_Bits);

for i = 1:5:(num_Bits - 4)
    char_Bits = decoded_Bits(i:i+4);
    
    char_Value = char_Bits(1)*16 + char_Bits(2)*8 + char_Bits(3)*4 + char_Bits(4)*2 + char_Bits(5)*1;
    
    char_Found = '';
    for j = 1:32
        if (j-1) == char_Value
            char_Found = Mapset{1, j}; 
            break;
        end
    end
    
    if strcmp(char_Found, ';')
        break;
    end
    
    decoded_message = [decoded_message, char_Found];
end

end
