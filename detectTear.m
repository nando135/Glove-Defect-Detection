function [mask, count, displayImg, boundary, isTear, D, skipTear] = detectTear(RGB)

    if size(RGB,3) == 3
        I = rgb2gray(RGB);
    else
        I = RGB;
    end

    cropRows = 300;
    RGB = RGB(1:end-cropRows, :, :);
    I = I(1:end-cropRows, :);

    figure, imshow(RGB), title('Original Image');

    I2 = im2double(I);
    DI = imadjust(I2, [], [0 1]);

    T = graythresh(DI) * 0.1;
    BW = edge(DI, 'sobel', T);
    edgeRatio = nnz(BW) / numel(BW);

    figure, imshow(BW), title('Edge Image');

    disp(['Edge Ratio: ', num2str(edgeRatio)]);

    if edgeRatio > 0.085
        mask = false(size(BW));
        count = 0;
        boundary = [];
        displayImg = RGB;
        if size(displayImg,3) == 1
            displayImg = cat(3, displayImg, displayImg, displayImg);
        end
        isTear = false;
        D = NaN;
        skipTear = true;

        disp(['Threshold T: ', num2str(T)]);
        disp(['D Value: NaN']);
        disp(['Tear Count: ', num2str(count)]);
        disp(['isTear: ', num2str(isTear)]);
        disp(['skipTear: ', num2str(skipTear)]);

        figure, imshow(displayImg), title('Final Result');
        return
    end

    se = strel('disk', 2);

    BWdil = imdilate(BW, se);
    figure, imshow(BWdil), title('Dilated Edge');
    BWdil = bwareaopen(BWdil, 100);
    figure, imshow(BWdil), title('Cleaned Dilated Edge');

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

    figure, imshow(BWfinal), title('Final Glove Region');

    Tmat = graythresh(I2);
    materialMask = BWfinal & (I2 < Tmat);
    materialMask = imdilate(materialMask, seD);
    figure, imshow(materialMask), title('Material Mask');

    BWholes = imfill(materialMask, 'holes') & ~materialMask;
    BWholes = BWholes & BWfinal;

    figure, imshow(BWholes), title('Detected Tear Mask');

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
        isTear = false;
        D = NaN;
        skipTear = false;

        disp(['Threshold T: ', num2str(T)]);
        disp(['Tmat: ', num2str(Tmat)]);
        disp(['D Value: NaN']);
        disp(['Tear Count: ', num2str(count)]);
        disp(['isTear: ', num2str(isTear)]);
        disp(['skipTear: ', num2str(skipTear)]);

        figure, imshow(displayImg), title('Final Result');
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

    disp(['Threshold T: ', num2str(T)]);
    disp(['Tmat: ', num2str(Tmat)]);
    disp(['D Value: ', num2str(D)]);

    if D < 0.515
        mask = false(size(BWholes));
        count = 0;
        boundary = [];
        displayImg = RGB;
        if size(displayImg,3) == 1
            displayImg = cat(3, displayImg, displayImg, displayImg);
        end
        isTear = false;
        skipTear = false;

        disp(['Tear Count: ', num2str(count)]);
        disp(['isTear: ', num2str(isTear)]);
        disp(['skipTear: ', num2str(skipTear)]);

        figure, imshow(displayImg), title('Final Result');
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
    isTear = true;
    skipTear = false;

    disp(['Tear Count: ', num2str(count)]);
    disp(['isTear: ', num2str(isTear)]);
    disp(['skipTear: ', num2str(skipTear)]);

    figure, imshow(displayImg), title('Final Tear Detection Result');

end