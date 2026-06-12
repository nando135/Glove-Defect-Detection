function [glossMask, glossCount, glossImg, glossBoundary, isGloss, glossRatio] = detectGloss(RGB)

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

glossMask = gloveMask & (V > 0.78) & (S >= 0.55);
glossMask = imopen(glossMask,strel('disk',2));
glossMask = bwareaopen(glossMask,20);

glossArea = nnz(glossMask);
gloveArea = nnz(gloveMask);

if gloveArea == 0
    glossRatio = 0;
else
    glossRatio = glossArea / gloveArea;
end

%threshold gloss ratio
if glossRatio > 0.70
    isGloss = true;
else
    isGloss = false;
end

glossImg = RGB;

if size(glossImg,3) == 1
    glossImg = cat(3, glossImg, glossImg, glossImg);
end

stats = regionprops(glossMask,'BoundingBox');
glossBoundary = zeros(length(stats),4);

thickness = 5;
pad = 6;

for k = 1:length(stats)

    box = round(stats(k).BoundingBox);

    x1 = max(box(1)-pad,1);
    y1 = max(box(2)-pad,1);
    x2 = min(box(1)+box(3)-1+pad,size(glossImg,2));
    y2 = min(box(2)+box(4)-1+pad,size(glossImg,1));

    glossBoundary(k,:)=[x1 y1 x2-x1+1 y2-y1+1];

    if isGloss
        for t = 0:thickness-1

            if x1+t <= size(glossImg,2)
                glossImg(y1:y2,x1+t,1)=255;
                glossImg(y1:y2,x1+t,2)=0;
                glossImg(y1:y2,x1+t,3)=0;
            end

            if x2-t >=1
                glossImg(y1:y2,x2-t,1)=255;
                glossImg(y1:y2,x2-t,2)=0;
                glossImg(y1:y2,x2-t,3)=0;
            end

            if y1+t <= size(glossImg,1)
                glossImg(y1+t,x1:x2,1)=255;
                glossImg(y1+t,x1:x2,2)=0;
                glossImg(y1+t,x1:x2,3)=0;
            end

            if y2-t >=1
                glossImg(y2-t,x1:x2,1)=255;
                glossImg(y2-t,x1:x2,2)=0;
                glossImg(y2-t,x1:x2,3)=0;
            end

        end
    end
end

cc = bwconncomp(glossMask);
glossCount = cc.NumObjects;

end