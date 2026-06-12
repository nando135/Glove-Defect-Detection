function [mask, count, displayImg, boundary, isHole, D, skipHole] = detectHole(RGB)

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
        isHole = false;
        D = NaN;
        skipHole = true;
        return
    end

    se = strel('disk', 2);
    BWdil = imdilate(BW, se);
    BWdil = bwareaopen(BWdil, 300);

    if any(BWdil(1,:))
        BWdil(1,:) = 1;
    end
    if any(BWdil(end,:))
        BWdil(end,:) = 1;
    end
    if any(BWdil(:,1))
        BWdil(:,1) = 1;
    end
    if any(BWdil(:,end))
        BWdil(:,end) = 1;
    end

    filled = imfill(BWdil, 'holes');
    BWnobord = filled;

    seD = strel('diamond', 1);
    BWfinal = imerode(BWnobord, seD);
    BWfinal = imerode(BWfinal, seD);

    Tmat = graythresh(I2);
    materialMask = BWfinal & (I2 > Tmat);
    materialMask = imdilate(materialMask, seD);

    BWholes = imfill(materialMask, 'holes') & ~materialMask;
    BWholes = BWholes & BWfinal;
    BWholes = bwareaopen(BWholes, 400);

    bgMask = ~BWfinal;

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

    if nnz(BWholes) == 0 || nnz(bgMask) == 0
        mask = false(size(BWholes));
        count = 0;
        boundary = [];
        displayImg = RGB;
        if size(displayImg,3) == 1
            displayImg = cat(3, displayImg, displayImg, displayImg);
        end
        isHole = false;
        D = NaN;
        skipHole = false;
        return
    end

    defectMean = [
        mean(R(BWholes))
        mean(G(BWholes))
        mean(B(BWholes))
    ];

    bgMean = [
        mean(R(bgMask))
        mean(G(bgMask))
        mean(B(bgMask))
    ];

    D = norm(defectMean - bgMean);

    if D > 0.23
        mask = false(size(BWholes));
        count = 0;
        boundary = [];
        displayImg = RGB;
        if size(displayImg,3) == 1
            displayImg = cat(3, displayImg, displayImg, displayImg);
        end
        isHole = false;
        skipHole = false;
        return
    end

    stats = regionprops(BWholes, 'BoundingBox');

    displayImg = RGB;
    if size(displayImg,3) == 1
        displayImg = cat(3, displayImg, displayImg, displayImg);
    end

    boundary = zeros(length(stats), 4);

    thickness = 7;
    pad = 11;

    for k = 1:length(stats)
        box = round(stats(k).BoundingBox);

        x1 = max(box(1) - pad, 1);
        y1 = max(box(2) - pad, 1);
        x2 = min(box(1) + box(3) - 1 + pad, size(displayImg,2));
        y2 = min(box(2) + box(4) - 1 + pad, size(displayImg,1));

        boundary(k,:) = [x1 y1 x2-x1+1 y2-y1+1];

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

    cc = bwconncomp(BWholes);
    count = cc.NumObjects;
    mask = BWholes;
    isHole = true;
    skipHole = false;

end