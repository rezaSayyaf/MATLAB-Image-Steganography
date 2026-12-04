
%%1_1

chars = ['a':'z', ' ', '.', ',', '!', '"', ';'];
Mapset = cell(2, 32);
for i = 1:32
    Mapset{1, i} = chars(i);
    Mapset{2, i} = dec2bin(i-1, 5);
end

%%1_3
original_image = imread('image_1.jpg');

original_image = rgb2gray(original_image);


message = 'signal';

coded_image = coding(message, original_image, Mapset);

figure;
subplot(1, 2, 1);
imshow(original_image);
title('main image');

subplot(1, 2, 2);
imshow(coded_image);
title('coded image');

%%1_4
blockSize = 10;
varThreshold = 20; 
decoded_message = decoding(coded_image, Mapset, blockSize, varThreshold);

disp('Decoded Message:');
disp(decoded_message);