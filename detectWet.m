function [wetMask, wetCount, wetImg, wetBoundary, isWet, wetRatio] = detectWet(RGB)

RGBd = im2double(RGB);
HSV = rgb2hsv(RGBd);

H = HSV(:,:,1);
S = HSV(:,:,2);
V = HSV(:,:,3);

gloveMask = (H > 0.50 & H < 0.72) & (S > 0.25) & (V > 0.15);
gloveMask = imfill(gloveMask,'holes');
gloveMask = bwareaopen(gloveMask,5000);
gloveMask = imclose(gloveMask,strel('disk',7));
gloveMask = imfill(gloveMask,'holes');
gloveMask = bwareafilt(gloveMask,1);

wetMask = gloveMask & (V > 0.72) & (S < 0.55);
wetMask = imopen(wetMask,strel('disk',2));
wetMask = bwareaopen(wetMask,20);

wetArea = nnz(wetMask);
gloveArea = nnz(gloveMask);

if gloveArea == 0
    wetRatio = 0;
else
    wetRatio = wetArea / gloveArea;
end

%threshold wet ratio
if wetRatio > 0.002 && wetRatio < 0.02
    isWet = true;
else
    isWet = false;
end

wetImg = RGB;

if size(wetImg,3) == 1
    wetImg = cat(3, wetImg, wetImg, wetImg);
end

stats = regionprops(wetMask,'BoundingBox');
wetBoundary = zeros(length(stats),4);

thickness = 5;
pad = 6;

for k = 1:length(stats)

    box = round(stats(k).BoundingBox);

    x1 = max(box(1) - pad,1);
    y1 = max(box(2) - pad,1);
    x2 = min(box(1)+box(3)-1 + pad, size(wetImg,2));
    y2 = min(box(2)+box(4)-1 + pad, size(wetImg,1));

    wetBoundary(k,:) = [x1 y1 x2-x1+1 y2-y1+1];

    if isWet
        for t = 0:thickness-1

            if x1+t <= size(wetImg,2)
                wetImg(y1:y2,x1+t,1)=255;
                wetImg(y1:y2,x1+t,2)=0;
                wetImg(y1:y2,x1+t,3)=0;
            end

            if x2-t >=1
                wetImg(y1:y2,x2-t,1)=255;
                wetImg(y1:y2,x2-t,2)=0;
                wetImg(y1:y2,x2-t,3)=0;
            end

            if y1+t <= size(wetImg,1)
                wetImg(y1+t,x1:x2,1)=255;
                wetImg(y1+t,x1:x2,2)=0;
                wetImg(y1+t,x1:x2,3)=0;
            end

            if y2-t >=1
                wetImg(y2-t,x1:x2,1)=255;
                wetImg(y2-t,x1:x2,2)=0;
                wetImg(y2-t,x1:x2,3)=0;
            end

        end
    end
end

cc = bwconncomp(wetMask);
wetCount = cc.NumObjects;

end