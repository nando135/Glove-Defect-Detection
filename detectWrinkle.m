function [wrinkleMask, wrinkleCount, displayImg, wrinkleBoundary, isWrinkle, wrinkleRatio] = detectWrinkle(RGB)

    rgbImg = RGB;
    I = rgb2gray(RGB);
    I2 = im2double(I);

    RGBd = im2double(rgbImg);
    R = RGBd(:,:,1);
    G = RGBd(:,:,2);
    B = RGBd(:,:,3);

    gloveMask = (B > 0.35) & (B > G + 0.08) & (B > R + 0.08);
    gloveMask = bwareaopen(gloveMask, 5000);
    gloveMask = imclose(gloveMask, strel('disk', 11));
    gloveMask = imfill(gloveMask, 'holes');
    gloveMask = bwareafilt(gloveMask, 1);
    gloveMask = imerode(gloveMask, strel('disk', 3));

    Iglove = I2;
    Iglove(~gloveMask) = 1;

    avgI = mean(I2(gloveMask));

    darkMask = gloveMask & (Iglove < avgI - 0.05);
    darkMask = bwareaopen(darkMask, 25);

    line0 = imopen(darkMask, strel('line', 9, 0));
    line45 = imopen(darkMask, strel('line', 9, 45));
    line90 = imopen(darkMask, strel('line', 9, 90));
    line135 = imopen(darkMask, strel('line', 9, 135));

    wrinkleMask = line0 | line45 | line90 | line135;
    wrinkleMask = wrinkleMask & gloveMask;
    wrinkleMask = bwareaopen(wrinkleMask, 20);

    wrinkleRatio = nnz(wrinkleMask) / nnz(gloveMask);

    %threshold wrinkle ratio
    if wrinkleRatio > 0.05 && wrinkleRatio < 0.12
        isWrinkle = true;
    else
        isWrinkle = false;
    end

    displayImg = rgbImg;

    statsBox = regionprops(wrinkleMask, 'BoundingBox');
    statsBoundary = bwboundaries(wrinkleMask);
    wrinkleCount = length(statsBox);
    wrinkleBoundary = statsBoundary;

    thickness = 7;
    pad = 11;

    for k = 1:length(statsBox)

        box = round(statsBox(k).BoundingBox);

        x1 = max(box(1) - pad, 1);
        y1 = max(box(2) - pad, 1);
        x2 = min(box(1) + box(3) - 1 + pad, size(displayImg,2));
        y2 = min(box(2) + box(4) - 1 + pad, size(displayImg,1));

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

end