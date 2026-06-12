function [mask, count, displayImg, boundary, isPlastic, ratio, skipPlastic] = detectPlastic(RGB)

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

    disp(['Edge Ratio: ', num2str(edgeRatio)]);

    if edgeRatio > 0.035
        mask = false(size(BW));
        count = 0;
        boundary = [];
        displayImg = RGB;
        if size(displayImg,3) == 1
            displayImg = cat(3, displayImg, displayImg, displayImg);
        end
        isPlastic = false;
        ratio = NaN;
        skipPlastic = true;
        return
    end

    RGBd = im2double(RGB);

    if size(RGBd,3) == 1
        R = RGBd;
        G = RGBd;
        B = RGBd;
    else
        R = RGBd(:,:,1);
        G = RGBd(:,:,2);
        B = RGBd(:,:,3);
    end

    borderPixelsR = [R(1,:) R(end,:) R(:,1)' R(:,end)'];
    borderPixelsG = [G(1,:) G(end,:) G(:,1)' G(:,end)'];
    borderPixelsB = [B(1,:) B(end,:) B(:,1)' B(:,end)'];

    bgMeanR = median(borderPixelsR);
    bgMeanG = median(borderPixelsG);
    bgMeanB = median(borderPixelsB);

    Dbg = sqrt((R - bgMeanR).^2 + (G - bgMeanG).^2 + (B - bgMeanB).^2);

    gloveMask = Dbg > 0.20;
    gloveMask = imfill(gloveMask, 'holes');
    gloveMask = bwareaopen(gloveMask, 3000);
    gloveMask = imclose(gloveMask, strel('disk', 7));
    gloveMask = imfill(gloveMask, 'holes');
    gloveMask = bwareafilt(gloveMask, 1);

    if nnz(gloveMask) == 0
        mask = false(size(BW));
        count = 0;
        boundary = [];
        displayImg = RGB;
        if size(displayImg,3) == 1
            displayImg = cat(3, displayImg, displayImg, displayImg);
        end
        isPlastic = false;
        ratio = NaN;
        skipPlastic = false;
        return
    end

    gloveRatio = nnz(gloveMask) / numel(gloveMask);
    disp(['Glove Ratio: ', num2str(gloveRatio)]);

    if gloveRatio < 0.21
        mask = false(size(gloveMask));
        count = 0;
        boundary = [];
        displayImg = RGB;
        if size(displayImg,3) == 1
            displayImg = cat(3, displayImg, displayImg, displayImg);
        end
        isPlastic = false;
        ratio = NaN;
        skipPlastic = true;
        disp('Plastic skipped: glove ratio too small.');
        return
    end

    HSV = rgb2hsv(RGBd);
    H = HSV(:,:,1);
    S = HSV(:,:,2);
    V = HSV(:,:,3);

    plasticMask = (H > 0.52 & H < 0.68) & (S > 0.35) & (V > 0.25);
    plasticMask = plasticMask & gloveMask;
    plasticMask = imopen(plasticMask, strel('disk', 3));
    plasticMask = imclose(plasticMask, strel('disk', 9));
    plasticMask = imfill(plasticMask, 'holes');
    plasticMask = bwareaopen(plasticMask, 1000);

    ratio = nnz(plasticMask) / nnz(gloveMask);

    disp(['Plastic Ratio: ', num2str(ratio)]);

    if ~(ratio > 0.2 && ratio <= 0.5)
        mask = false(size(gloveMask));
        count = 0;
        boundary = [];
        displayImg = RGB;
        if size(displayImg,3) == 1
            displayImg = cat(3, displayImg, displayImg, displayImg);
        end
        isPlastic = false;
        skipPlastic = false;
        return
    end

    isPlastic = true;
    mask = plasticMask;

    cc = bwconncomp(plasticMask);
    count = cc.NumObjects;

    stats = regionprops(plasticMask, 'BoundingBox');

    if ~isempty(stats)
        boundary = round(stats(1).BoundingBox);
    else
        boundary = [];
    end

    displayImg = RGB;
    if size(displayImg,3) == 1
        displayImg = cat(3, displayImg, displayImg, displayImg);
    end

    skipPlastic = false;

end