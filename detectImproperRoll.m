function [mask, count, displayImg, boundary, isImproperRoll, score, skipImproperRoll] = detectImproperRoll(RGB)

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
    disp(['Threshold T: ', num2str(T)]);

    if edgeRatio > 0.035
        mask = false(size(BW));
        count = 0;
        boundary = [];
        displayImg = RGB;
        if size(displayImg,3) == 1
            displayImg = cat(3, displayImg, displayImg, displayImg);
        end
        isImproperRoll = false;
        score = 0;
        skipImproperRoll = true;
        disp('Improper roll detection skipped because edge ratio is too high.');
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

    seD = strel('diamond', 1);
    BWfinal = imerode(filled, seD);
    BWfinal = imerode(BWfinal, seD);
    BWfinal = bwareafilt(BWfinal, 1);

    imgD = im2double(RGB);
    imgSmooth = imgaussfilt(imgD, 2.0);
    hsvImg = rgb2hsv(imgSmooth);
    H = hsvImg(:,:,1);
    S = hsvImg(:,:,2);
    V = hsvImg(:,:,3);

    gloveMask = BWfinal & (H > 0.15 & H < 0.55) & (S > 0.06) & (V > 0.15);
    gloveMask = imfill(gloveMask, 'holes');
    gloveMask = bwareaopen(gloveMask, 1000);

    seMask = strel('disk', 10);
    gloveMask = imopen(gloveMask, seMask);
    gloveMask = imclose(gloveMask, seMask);
    gloveMask = bwareafilt(gloveMask, 1);

    gloveArea = nnz(gloveMask);
    totalArea = numel(gloveMask);
    gloveRatio = gloveArea / totalArea;

    disp(['Glove Pixel Ratio: ', num2str(gloveRatio)]);

    if gloveRatio < 0.21
        disp('Glove ratio too small -> detection terminated.');

        mask = false(size(gloveMask));
        count = 0;
        boundary = [];
        displayImg = RGB;

        if size(displayImg,3) == 1
            displayImg = cat(3, displayImg, displayImg, displayImg);
        end

        isImproperRoll = false;
        score = 0;
        skipImproperRoll = true;
        return
    end

    [rows, cols] = size(gloveMask);
    props = regionprops(gloveMask, 'BoundingBox');

    if isempty(props)
        mask = false(size(gloveMask));
        count = 0;
        boundary = [];
        displayImg = RGB;
        if size(displayImg,3) == 1
            displayImg = cat(3, displayImg, displayImg, displayImg);
        end
        isImproperRoll = false;
        score = 0;
        skipImproperRoll = false;
        disp('No glove region detected.');
        return
    end

    bb = round(props(1).BoundingBox);
    bbX1 = max(bb(1),1);
    bbY1 = max(bb(2),1);
    bbX2 = min(bb(1)+bb(3)-1, cols);
    bbY2 = min(bb(2)+bb(4)-1, rows);
    bbW = bbX2 - bbX1 + 1;
    bbH = bbY2 - bbY1 + 1;

    isVertical = (bbH >= bbW);

    grayImg = rgb2gray(im2uint8(imgSmooth));

    if isVertical
        searchTop = round(bbY2 - bbH*0.40);
        searchBot = bbY2;
        searchL = bbX1;
        searchR = bbX2;

        regionGray = grayImg(searchTop:searchBot, searchL:searchR);
        regionMask = gloveMask(searchTop:searchBot, searchL:searchR);
        regionEdge = edge(regionGray, 'Canny', [0.05 0.15]) & regionMask;

        edgeSum = sum(regionEdge, 2);
        kernel = ones(15,1)/15;
        edgeSmooth = conv(double(edgeSum), kernel, 'same');

        upLim = round(length(edgeSmooth)*0.75);
        [~, pkIdx] = max(edgeSmooth(1:upLim));
        seamLine = searchTop + pkIdx - 1;

        cuffTop = max(seamLine-10,1);
        cuffBottom = bbY2;
        cuffLeft = bbX1;
        cuffRight = bbX2;

        searchDim = bbW;

        seamBand = regionEdge(max(seamLine-8,searchTop)-searchTop+1:min(seamLine+8,searchBot)-searchTop+1, :);

        seamPos = zeros(1,bbW);
        for c = 1:bbW
            idx = find(regionEdge(:,c));
            if ~isempty(idx)
                [~, cl] = min(abs(idx - (seamLine-searchTop+1)));
                seamPos(c) = idx(cl);
            else
                seamPos(c) = NaN;
            end
        end

        thick = zeros(1,bbW);
        for c = 1:bbW
            cm = gloveMask(seamLine:bbY2, bbX1+c-1);
            idx = find(cm);
            if ~isempty(idx)
                thick(c) = length(idx);
            end
        end

    else
        lReg = gloveMask(bbY1:bbY2, bbX1:round(bbX1+bbW*0.35));
        rReg = gloveMask(bbY1:bbY2, round(bbX2-bbW*0.35):bbX2);

        lS = sum(sum(edge(double(lReg), 'Canny', [0.05 0.15])));
        rS = sum(sum(edge(double(rReg), 'Canny', [0.05 0.15])));

        if lS <= rS
            searchL = bbX1;
            searchR = round(bbX1+bbW*0.40);
        else
            searchL = round(bbX2-bbW*0.40);
            searchR = bbX2;
        end

        searchTop = bbY1;
        searchBot = bbY2;

        regionGray = grayImg(searchTop:searchBot, searchL:searchR);
        regionMask = gloveMask(searchTop:searchBot, searchL:searchR);
        regionEdge = edge(regionGray, 'Canny', [0.05 0.15]) & regionMask;
        regionEdge = bwareaopen(regionEdge, 50);
        se2 = strel('line', 5, 90);
        regionEdge = imdilate(regionEdge, se2);

        edgeSum = sum(regionEdge, 1);
        kernel = ones(1,15)/15;
        edgeSmooth = conv(double(edgeSum), kernel, 'same');

        if lS <= rS
            [~, pkIdx] = max(edgeSmooth(1:round(length(edgeSmooth)*0.75)));
        else
            lLim = round(length(edgeSmooth)*0.25);
            [~, pkIdx] = max(edgeSmooth(lLim:end));
            pkIdx = pkIdx + lLim - 1;
        end

        seamLine = searchL + pkIdx - 1;

        cuffTop = bbY1;
        cuffBottom = bbY2;

        if lS <= rS
            cuffLeft = bbX1;
            cuffRight = min(seamLine+10, bbX2);
        else
            cuffLeft = max(seamLine-10, bbX1);
            cuffRight = bbX2;
        end

        searchDim = bbH;

        seamBand = regionEdge(:, max(seamLine-8,searchL)-searchL+1:min(seamLine+8,searchR)-searchL+1);

        seamPos = zeros(1,bbH);
        for r = 1:bbH
            idx = find(regionEdge(r,:));
            if ~isempty(idx)
                [~, cl] = min(abs(idx - (seamLine-searchL+1)));
                seamPos(r) = idx(cl);
            else
                seamPos(r) = NaN;
            end
        end

        thick = zeros(1,bbH);
        for r = 1:bbH
            ra = bbY1 + r - 1;
            if lS <= rS
                rm = gloveMask(ra, bbX1:seamLine);
            else
                rm = gloveMask(ra, seamLine:bbX2);
            end
            idx = find(rm);
            if ~isempty(idx)
                thick(r) = length(idx);
            end
        end
    end

    cuffMask = false(rows, cols);
    cuffMask(cuffTop:cuffBottom, cuffLeft:cuffRight) = gloveMask(cuffTop:cuffBottom, cuffLeft:cuffRight);
    boundary = [cuffLeft, cuffTop, cuffRight-cuffLeft+1, cuffBottom-cuffTop+1];
    mask = cuffMask;

    seamDensity = sum(seamBand(:)) / searchDim;
    validSeam = seamPos(~isnan(seamPos));
    seamCoverage = length(validSeam) / searchDim;

    if isempty(validSeam)
        seamStd = inf;
        seamRange = inf;
    else
        seamStd = std(validSeam);
        seamRange = max(validSeam) - min(validSeam);
    end

    if isVertical
        seamStdN = seamStd / bbH;
        seamRangeN = seamRange / bbH;
    else
        seamStdN = seamStd / bbW;
        seamRangeN = seamRange / bbW;
    end

    validThick = thick(thick > 5);

    if isempty(validThick)
        thickCV = inf;
    else
        thickCV = std(validThick) / max(mean(validThick),1);
    end

    thickCov = length(validThick) / searchDim;

    score = 0;
    if seamStdN > 0.02
        score = score + 1;
    end
    if seamRangeN > 0.06
        score = score + 1;
    end
    if seamCoverage < 0.60
        score = score + 1;
    end
    if thickCV > 0.25
        score = score + 1;
    end
    if thickCov < 0.70
        score = score + 1;
    end
    if seamDensity < 0.15
        score = score + 1;
    end

    isImproperRoll = (score >= 2);
    count = double(isImproperRoll);
    skipImproperRoll = false;

    displayImg = RGB;
    if size(displayImg,3) == 1
        displayImg = cat(3, displayImg, displayImg, displayImg);
    end

    if isImproperRoll && ~isempty(boundary)
        x = boundary(1);
        y = boundary(2);
        w = boundary(3);
        h = boundary(4);

        x2b = min(x+w-1, size(displayImg,2));
        y2b = min(y+h-1, size(displayImg,1));

        for t = 0:4
            if x+t <= size(displayImg,2)
                displayImg(y:y2b, x+t, 1) = 255;
                displayImg(y:y2b, x+t, 2) = 0;
                displayImg(y:y2b, x+t, 3) = 0;
            end
            if x2b-t >= 1
                displayImg(y:y2b, x2b-t, 1) = 255;
                displayImg(y:y2b, x2b-t, 2) = 0;
                displayImg(y:y2b, x2b-t, 3) = 0;
            end
            if y+t <= size(displayImg,1)
                displayImg(y+t, x:x2b, 1) = 255;
                displayImg(y+t, x:x2b, 2) = 0;
                displayImg(y+t, x:x2b, 3) = 0;
            end
            if y2b-t >= 1
                displayImg(y2b-t, x:x2b, 1) = 255;
                displayImg(y2b-t, x:x2b, 2) = 0;
                displayImg(y2b-t, x:x2b, 3) = 0;
            end
        end
    end

    disp(['Seam Density: ', num2str(seamDensity)]);
    disp(['Seam Coverage: ', num2str(seamCoverage)]);
    disp(['Seam StdN: ', num2str(seamStdN)]);
    disp(['Seam RangeN: ', num2str(seamRangeN)]);
    disp(['Thick CV: ', num2str(thickCV)]);
    disp(['Thick Coverage: ', num2str(thickCov)]);
    disp(['Score: ', num2str(score), '/6']);
    disp(['isImproperRoll: ', num2str(isImproperRoll)]);

end