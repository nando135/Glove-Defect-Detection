function [mask, count, displayImg, boundary, isExtra, skipExtra] = detectExtra(RGB)

    if size(RGB,3) == 3
        I = rgb2gray(RGB);
        rgbImg = RGB;
    else
        I = RGB;
        rgbImg = cat(3, RGB, RGB, RGB);
    end

    I2 = im2double(I);
    DI = imadjust(I2, [], [0 1]);

    T = graythresh(DI) * 0.1;
    BW = edge(DI, 'sobel', T);

    edgeRatio = nnz(BW) / numel(BW);

    if edgeRatio > 0.035
        mask = false(size(I));
        count = 0;
        displayImg = rgbImg;
        boundary = [];
        isExtra = false;
        skipExtra = true;
        return
    end

    se90 = strel('line', 3, 90);
    se0  = strel('line', 3, 0);
    BWdil = imdilate(BW, [se90 se0]);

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

    seD = strel('diamond', 1);
    BWfinal = imerode(filled, seD);
    BWfinal = imerode(BWfinal, seD);

    BWfinal = bwareafilt(BWfinal, 1);

    stats = regionprops(BWfinal, 'Centroid', 'Orientation');

    if isempty(stats)
        mask = false(size(BWfinal));
        count = 0;
        displayImg = rgbImg;
        boundary = [];
        isExtra = false;
        skipExtra = false;
        return
    end

    theta = stats(1).Orientation;

    BWrot = imrotate(BWfinal, -theta, 'nearest', 'loose');
    BWrot = bwareafilt(BWrot, 1);

    statsRot = regionprops(BWrot, 'Centroid');
    cxr = statsRot(1).Centroid(1);
    cyr = statsRot(1).Centroid(2);

    boundaryPts = bwboundaries(BWrot);

    minDist = inf;

    for i = 1:length(boundaryPts)
        pts = boundaryPts{i};
        for j = 1:size(pts,1)
            y = pts(j,1);
            x = pts(j,2);

            sqrDist = (cxr - x)^2 + (cyr - y)^2;

            if sqrDist < minDist
                minDist = sqrDist;
            end
        end
    end

    r = max(1, round(sqrt(minDist)/2.5));
    sed = strel('disk', r);

    opened = imerode(BWrot, sed);
    opened = imdilate(opened, sed);

    protrusions = BWrot & ~opened;
    protrusions = bwareaopen(protrusions, 80);

    maskLeft = false(size(protrusions));
    maskLeft(:, 1:round(cxr)) = true;

    maskRight = false(size(protrusions));
    maskRight(:, round(cxr)+1:end) = true;

    leftPart = protrusions & maskLeft;
    rightPart = protrusions & maskRight;

    leftPart = bwareaopen(leftPart, 50);
    rightPart = bwareaopen(rightPart, 50);

    ccL = bwconncomp(leftPart);
    ccR = bwconncomp(rightPart);

    areaL = nnz(leftPart);
    areaR = nnz(rightPart);

    scoreL = areaL + 500 * ccL.NumObjects;
    scoreR = areaR + 500 * ccR.NumObjects;

    if scoreL > scoreR
        fingerSide = leftPart;
    else
        fingerSide = rightPart;
    end

    fingerSide = bwareaopen(fingerSide, 100);

    ccF = bwconncomp(fingerSide);
    count = ccF.NumObjects;

    if count <= 0
        mask = false(size(I));
        count = 0;
        displayImg = rgbImg;
        boundary = [];
        isExtra = false;
        skipExtra = false;
        return
    end

    maskRotBack = imrotate(fingerSide, theta, 'nearest', 'loose');
    maskRotBack = logical(maskRotBack);

    mask = false(size(I));

    h0 = size(I,1);
    w0 = size(I,2);
    h1 = size(maskRotBack,1);
    w1 = size(maskRotBack,2);

    r0 = floor((h0 - h1)/2) + 1;
    c0 = floor((w0 - w1)/2) + 1;
    r1 = 1;
    c1 = 1;

    if r0 < 1
        r1 = 2 - r0;
        r0 = 1;
    end
    if c0 < 1
        c1 = 2 - c0;
        c0 = 1;
    end

    rEnd = min(h0, r0 + (h1 - r1));
    cEnd = min(w0, c0 + (w1 - c1));

    srcREnd = r1 + (rEnd - r0);
    srcCEnd = c1 + (cEnd - c0);

    mask(r0:rEnd, c0:cEnd) = maskRotBack(r1:srcREnd, c1:srcCEnd);

    displayImg = rgbImg;

    statsBox = regionprops(mask, 'BoundingBox');
    boundary = zeros(length(statsBox), 4);

    thickness = 7;
    pad = 11;

    for k = 1:length(statsBox)
        box = round(statsBox(k).BoundingBox);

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

    isExtra = count > 5;
    skipExtra = false;

    if ~isExtra
        boundary = [];
        count = 0;
        displayImg = rgbImg;
    end

end