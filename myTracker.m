% =====================================================
% ردیابی چند هواپیما با حذف نواحی دکل‌ها 
% =====================================================

clc; clear; close all;

% --- 1. بارگذاری ویدیو ---

[fileName, filePath] = uigetfile('*.*', 'Select a video file');
if isequal(fileName, 0)
    return;
end
videoFile = fullfile(filePath, fileName);
vid = VideoReader(videoFile);

% ----------------------------
% ویدیو خروجی (VideoWriter)
% ----------------------------
outputFile = 'target_tracking.mp4';  % ویدیوی خروجی
outputVideo = VideoWriter(outputFile, 'MPEG-4'); % یا 'Motion JPEG AVI'
outputVideo.FrameRate = vid.FrameRate; % همان نرخ فریم ویدیوی اصلی
open(outputVideo);


% --- 2. خواندن اولین فریم برای انتخاب نواحی ثابت (دکل‌ها) ---
firstFrame = readFrame(vid);
firstGray = (rgb2gray(firstFrame));
figure; imshow(firstFrame);
title('دور دکل‌ها مستطیل بکشید. وقتی تمام شد، Enter را بزنید.');

mask = false(size(firstGray)); % ماسک اولیه (همه صفر)

% --- 3. انتخاب چند ناحیه ثابت توسط کاربر ---
hold on;
while true
    h = drawrectangle('Color', 'cyan');
    wait(h);
    rect = round(h.Position);
    if isempty(rect)
        break;
    end
    
    mask(rect(2):(rect(2)+rect(4)), rect(1):(rect(1)+rect(3))) = true;
    answer = questdlg('آیا دکل دیگری وجود دارد؟', ...
        'ادامه انتخاب', 'بله', 'خیر', 'خیر');
    if strcmp(answer, 'خیر')
        break;
    end
end
hold off;
close;

% --- 4. نمایش ماسک نهایی ---
figure; imshow(mask);
title('ماسک نواحی دکل‌ها (True = حذف شود)');

% --- 5. شروع پردازش فریم‌ها ---
frame1_gray = firstGray;
frame1_gray(mask)=0;
frame1_gray = mat2gray(frame1_gray);


while hasFrame(vid)
    frame2 = readFrame(vid);
    frame2_gray = (rgb2gray(frame2));
    frame2_gray(mask)=0;
    frame2_gray = mat2gray(frame2_gray);
    % --- 6. تفاضل فریم‌ها ---
    diffFrame = imabsdiff(frame2_gray, frame1_gray);

   
    % --- 8. آستانه‌گذاری و فیلتر ---
    bw = diffFrame > 0.05;
    bw = imgaussfilt(double(bw), 2) > 0.1;
    bw = bwareaopen(bw, 5);

    % --- 9. تشخیص نواحی متحرک ---
    stats = regionprops(bw, 'BoundingBox', 'Centroid');

    % --- 10. رسم مستطیل دور همه اجسام متحرک ---
    frameOut = frame2;
    for k = 1:length(stats)
        frameOut = insertShape(frameOut, 'Rectangle', stats(k).BoundingBox, ...
            'Color', 'green', 'LineWidth', 2);
        frameOut = insertMarker(frameOut, stats(k).Centroid, '+', 'Color', 'yellow');
    end

    % --- 11. نمایش ---
    imshow(frameOut);
    title('ردیابی هواپیماها (با حذف نواحی دکل‌ها)');
    drawnow;
     % ️ذخیره در فایل ویدیو ️
    writeVideo(outputVideo, frameOut);

    % --- 12. فریم بعدی ---
    frame1_gray = frame2_gray;
end

disp('ردیابی پایان یافت.');
close(outputVideo);
disp(['نام فایل خروجی: ', outputFile]);