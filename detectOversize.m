function [mask, count, displayImg, boundary, isOversize, z, skipOversize] = detectOversize(RGB)

if size(RGB,3) == 3
    I = rgb2gray(RGB);
else
    I = RGB;
end

I2 = im2double(I);
DI = imadjust(I2, [], [0 1]);

T = graythresh(DI) * 0.1;
BW = edge(DI, 'sobel', T);

edgeRatio = nnz(BW) / numel(BW);

if edgeRatio > 0.035
    mask = false(size(BW));
    count = 0;
    boundary = [];
    displayImg = RGB;
    if size(displayImg,3) == 1
        displayImg = cat(3, displayImg, displayImg, displayImg);
    end
    isOversize = false;
    z = NaN;
    skipOversize = true;
    return
end

se = strel('disk', 2);
BWdil = imdilate(BW, se);
BWdil = bwareaopen(BWdil, 300);

if any(BWdil(1,:)), BWdil(1,:) = 1; end
if any(BWdil(end,:)), BWdil(end,:) = 1; end
if any(BWdil(:,1)), BWdil(:,1) = 1; end
if any(BWdil(:,end)), BWdil(:,end) = 1; end

filled = imfill(BWdil, 'holes');

stats = regionprops(filled, 'Area', 'BoundingBox');

displayImg = RGB;
if size(displayImg,3) == 1
    displayImg = cat(3, displayImg, displayImg, displayImg);
end

if isempty(stats)
    mask = false(size(filled));
    count = 0;
    boundary = [];
    isOversize = false;
    z = NaN;
    skipOversize = false;
    return
end

areas = [stats.Area];
[~, idx] = max(areas);
box = stats(idx).BoundingBox;

bboxWidth = box(3);

widths = [583 656 704];

mu = mean(widths);
sigma = std(widths);

if sigma == 0
    sigma = 1;
end

z = (bboxWidth - mu) / sigma;

threshold = 1.1;

isOversize = abs(z) > threshold;

mask = filled;
skipOversize = false;

if ~isOversize
    count = 0;
    boundary = [];
    return
end

x1 = max(round(box(1)), 1);
y1 = max(round(box(2)), 1);
x2 = min(round(box(1) + box(3) - 1), size(displayImg,2));
y2 = min(round(box(2) + box(4) - 1), size(displayImg,1));

pad = 10;
thickness = 6;

x1 = max(x1 - pad, 1);
y1 = max(y1 - pad, 1);
x2 = min(x2 + pad, size(displayImg,2));
y2 = min(y2 + pad, size(displayImg,1));

boundary = [x1 y1 x2-x1+1 y2-y1+1];
count = 1;

for t = 0:thickness-1
    if x1+t <= size(displayImg,2)
        displayImg(y1:y2, x1+t, 1) = 255;
        displayImg(y1:y2, x1+t, 2) = 0;
        displayImg(y1:y2, x1+t, 3) = 0;
    end
    if x2-t >= 1
        displayImg(y1:y2, x2-t, 1) = 255;
        displayImg(y1:y2, x2-t, 2) = 0;
        displayImg(y1:y2, x2-t, 3) = 0;
    end
    if y1+t <= size(displayImg,1)
        displayImg(y1+t, x1:x2, 1) = 255;
        displayImg(y1+t, x1:x2, 2) = 0;
        displayImg(y1+t, x1:x2, 3) = 0;
    end
    if y2-t >= 1
        displayImg(y2-t, x1:x2, 1) = 255;
        displayImg(y2-t, x1:x2, 2) = 0;
        displayImg(y2-t, x1:x2, 3) = 0;
    end
end

end