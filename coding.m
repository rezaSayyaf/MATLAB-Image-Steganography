
function coded_image = coding(message, image, Mapset)

message = [message, ';'];
message_Bits = [];
for i = 1:length(message)
    for j = 1:32
        if strcmp(Mapset{1, j}, message(i))
            message_Bits = [message_Bits, dec2bin(j-1, 5) - '0']; 
            break;
        end
    end
end


[rows, cols] = size(image);
blockSize = 10;
varThreshold = 20; 

selected_BlocksRows = [];
selected_BlocksCols = [];
selected_BlocksVar = [];

for r = 1:blockSize:(rows - blockSize + 1)
    for c = 1:blockSize:(cols - blockSize + 1)
        blockRaw = image(r:r+blockSize-1, c:c+blockSize-1);
        blockZeroLSB =double(bitand(blockRaw, 254));
        block_Var = var(blockZeroLSB(:));
        
        if block_Var > varThreshold
            selected_BlocksRows = [selected_BlocksRows, r];
            selected_BlocksCols = [selected_BlocksCols, c];
            selected_BlocksVar = [selected_BlocksVar , block_Var];
        end
    end
end

num_Selected_Blocks = length(selected_BlocksRows);
available_Pixels = num_Selected_Blocks * (blockSize * blockSize);

if length(message_Bits) > available_Pixels
    error('The message is longer than the pixel count of the selected blocks.');
end
[~, sort_Indices] = sort(selected_BlocksVar, 'descend');
selected_BlocksRows = selected_BlocksRows(sort_Indices);
selected_BlocksCols = selected_BlocksCols(sort_Indices);

coded_image = image;
bit_Index = 1;
message_Length = length(message_Bits);
for b = 1:num_Selected_Blocks
    r_start = selected_BlocksRows(b);
    c_start = selected_BlocksCols(b);
    
    for i = 0:blockSize-1
        for j = 0:blockSize-1
            if bit_Index <= message_Length
                pixelVal = coded_image(r_start+i, c_start+j);
                
                if message_Bits(bit_Index) == 1
                    pixelVal = bitor(pixelVal, 1);
                else
                    pixelVal = bitand(pixelVal, 254);
                end
                
                coded_image(r_start+i, c_start+j) = pixelVal;
                bit_Index = bit_Index + 1;
            end
        end
    end
end

end