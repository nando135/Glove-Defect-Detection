function result = classifyDefect(RGB)

    fprintf('\n===== CLASSIFY DEFECT DEBUG START =====\n');

    [holeMask, holeCount, holeImg, holeBoundary, isHole, D, skipHole] = detectHole(RGB);
    fprintf('Hole -> count: %d, isHole: %d, skipHole: %d, D: %.4f\n', holeCount, isHole, skipHole, D);

    if isHole && holeCount > 0
        fprintf('Result: HOLE\n');
        result.Type = 'Hole';
        result.Count = holeCount;
        result.Mask = holeMask;
        result.Image = holeImg;
        result.Description = sprintf('Detected %d hole(s).', holeCount);
        result.HoleCount = holeCount;
        result.StainCount = 0;
        result.FingerCount = 0;
        result.DiscolorationCount = 0;
        result.PlasticCount = 0;
        result.ImproperRollCount = 0;
        result.WetCount = 0;
        result.WrinkleCount = 0;
        result.GlossCount = 0;
        result.Boundary = holeBoundary;
        result.D = D;
        result.DiscolorationRatio = NaN;
        result.PlasticRatio = NaN;
        result.ImproperRollScore = NaN;
        result.WetRatio = NaN;
        result.WrinkleRatio = NaN;
        result.GlossRatio = NaN;
        fprintf('===== CLASSIFY DEFECT DEBUG END =====\n');
        return
    end

    [stainMask, stainCount, stainImg, stainBoundary, isStain, D] = detectStain(RGB);
    fprintf('Stain -> count: %d, isStain: %d, D: %.4f\n', stainCount, isStain, D);

    if isStain && stainCount > 0
        fprintf('Result: STAIN\n');
        result.Type = 'Stain';
        result.Count = stainCount;
        result.Mask = stainMask;
        result.Image = stainImg;
        result.Description = sprintf('Detected %d stain region(s).', stainCount);
        result.HoleCount = 0;
        result.StainCount = stainCount;
        result.FingerCount = 0;
        result.DiscolorationCount = 0;
        result.PlasticCount = 0;
        result.ImproperRollCount = 0;
        result.WetCount = 0;
        result.WrinkleCount = 0;
        result.GlossCount = 0;
        result.Boundary = stainBoundary;
        result.D = D;
        result.DiscolorationRatio = NaN;
        result.PlasticRatio = NaN;
        result.ImproperRollScore = NaN;
        result.WetRatio = NaN;
        result.WrinkleRatio = NaN;
        result.GlossRatio = NaN;
        fprintf('===== CLASSIFY DEFECT DEBUG END =====\n');
        return
    end
     [tearMask, tearCount, tearImg, tearBoundary, isTear, tearD, skipTear] = detectTear(RGB);
    fprintf('Tear -> count: %d, isTear: %d, skipTear: %d, D: %.4f\n', tearCount, isTear, skipTear, tearD);

    if isTear && tearCount > 0
        fprintf('Result: TEAR\n');
        result.Type = 'Tear';
        result.Count = tearCount;
        result.Mask = tearMask;
        result.Image = tearImg;
        result.Description = sprintf('Detected %d tear region(s).', tearCount);
        result.HoleCount = 0;
        result.StainCount = 0;
        result.TearCount = tearCount;
        result.FingerCount = 0;
        result.DiscolorationCount = 0;
        result.PlasticCount = 0;
        result.ImproperRollCount = 0;
        result.WetCount = 0;
        result.WrinkleCount = 0;
        result.GlossCount = 0;
        result.Boundary = tearBoundary;
        result.D = NaN;
        result.TearD = tearD;
        result.DiscolorationRatio = NaN;
        result.PlasticRatio = NaN;
        result.ImproperRollScore = NaN;
        result.WetRatio = NaN;
        result.WrinkleRatio = NaN;
        result.GlossRatio = NaN;
        result.OversizeZ = NaN;
        fprintf('===== CLASSIFY DEFECT DEBUG END =====\n');
        return
    end

    [fingerMask, fingerCount, fingerImg, fingerBoundary, isFinger, skipFinger] = detectFinger(RGB);
    fprintf('Finger -> count: %d, isFinger: %d, skipFinger: %d\n', fingerCount, isFinger, skipFinger);

    if isFinger && fingerCount < 5
        fprintf('Result: MISSING FINGER\n');
        result.Type = 'Missing Finger';
        result.Count = fingerCount;
        result.Mask = fingerMask;
        result.Image = fingerImg;
        result.Description = sprintf('Detected %d finger(s). Missing finger defect found.', fingerCount);
        result.HoleCount = 0;
        result.StainCount = 0;
        result.FingerCount = fingerCount;
        result.DiscolorationCount = 0;
        result.PlasticCount = 0;
        result.ImproperRollCount = 0;
        result.WetCount = 0;
        result.WrinkleCount = 0;
        result.GlossCount = 0;
        result.Boundary = fingerBoundary;
        result.D = NaN;
        result.DiscolorationRatio = NaN;
        result.PlasticRatio = NaN;
        result.ImproperRollScore = NaN;
        result.WetRatio = NaN;
        result.WrinkleRatio = NaN;
        result.GlossRatio = NaN;
        fprintf('===== CLASSIFY DEFECT DEBUG END =====\n');
        return
    end
        [extraMask, extraCount, extraImg, extraBoundary, isExtra, skipExtra] = detectExtra(RGB);
    fprintf('Extra Finger -> count: %d, isExtra: %d, skipExtra: %d\n', extraCount, isExtra, skipExtra);

    if isExtra && extraCount > 5
        fprintf('Result: EXTRA FINGER\n');
        result.Type = 'Extra Finger';
        result.Count = extraCount;
        result.Mask = extraMask;
        result.Image = extraImg;
        result.Description = sprintf('Detected %d finger(s). Extra finger defect found.', extraCount);
        result.HoleCount = 0;
        result.StainCount = 0;
        result.FingerCount = extraCount;
        result.DiscolorationCount = 0;
        result.PlasticCount = 0;
        result.ImproperRollCount = 0;
        result.WetCount = 0;
        result.WrinkleCount = 0;
        result.GlossCount = 0;
        result.Boundary = extraBoundary;
        result.D = NaN;
        result.DiscolorationRatio = NaN;
        result.PlasticRatio = NaN;
        result.ImproperRollScore = NaN;
        result.WetRatio = NaN;
        result.WrinkleRatio = NaN;
        result.GlossRatio = NaN;
        fprintf('===== CLASSIFY DEFECT DEBUG END =====\n');
        return
    end

    [rollMask, rollCount, rollImg, rollBoundary, isImproperRoll, rollScore, skipImproperRoll] = detectImproperRoll(RGB);
    fprintf('Improper Roll -> count: %d, isImproperRoll: %d, skipImproperRoll: %d, score: %.4f\n', rollCount, isImproperRoll, skipImproperRoll, rollScore);

    if isImproperRoll && rollCount > 0
        fprintf('Result: IMPROPER ROLL\n');
        result.Type = 'Improper Roll';
        result.Count = rollCount;
        result.Mask = rollMask;
        result.Image = rollImg;
        result.Description = sprintf('Detected improper roll defect. Score = %.0f.', rollScore);
        result.HoleCount = 0;
        result.StainCount = 0;
        result.FingerCount = 0;
        result.DiscolorationCount = 0;
        result.PlasticCount = 0;
        result.ImproperRollCount = rollCount;
        result.WetCount = 0;
        result.WrinkleCount = 0;
        result.GlossCount = 0;
        result.Boundary = rollBoundary;
        result.D = NaN;
        result.DiscolorationRatio = NaN;
        result.PlasticRatio = NaN;
        result.ImproperRollScore = rollScore;
        result.WetRatio = NaN;
        result.WrinkleRatio = NaN;
        result.GlossRatio = NaN;
        fprintf('===== CLASSIFY DEFECT DEBUG END =====\n');
        return
    end

    [plasticMask, plasticCount, plasticImg, plasticBoundary, isPlastic, plasticRatio, skipPlastic] = detectPlastic(RGB);
    fprintf('Plastic -> count: %d, isPlastic: %d, skipPlastic: %d, ratio: %.4f\n', plasticCount, isPlastic, skipPlastic, plasticRatio);

    if isPlastic && plasticCount > 0
        fprintf('Result: PLASTIC\n');
        result.Type = 'Plastic';
        result.Count = plasticCount;
        result.Mask = plasticMask;
        result.Image = plasticImg;
        result.Description = sprintf('Detected %d plastic region(s).', plasticCount);
        result.HoleCount = 0;
        result.StainCount = 0;
        result.FingerCount = 0;
        result.DiscolorationCount = 0;
        result.PlasticCount = plasticCount;
        result.ImproperRollCount = 0;
        result.WetCount = 0;
        result.WrinkleCount = 0;
        result.GlossCount = 0;
        result.Boundary = plasticBoundary;
        result.D = NaN;
        result.DiscolorationRatio = NaN;
        result.PlasticRatio = plasticRatio;
        result.ImproperRollScore = NaN;
        result.WetRatio = NaN;
        result.WrinkleRatio = NaN;
        result.GlossRatio = NaN;
        fprintf('===== CLASSIFY DEFECT DEBUG END =====\n');
        return
    end

    [discMask, discCount, discImg, discBoundary, isDiscoloration, discRatio, skipDiscoloration] = detectDiscoloration(RGB);
    fprintf('Discoloration -> count: %d, isDiscoloration: %d, skipDiscoloration: %d, ratio: %.4f\n', discCount, isDiscoloration, skipDiscoloration, discRatio);

    if isDiscoloration && discCount > 0
        fprintf('Result: DISCOLORATION\n');
        result.Type = 'Discoloration';
        result.Count = discCount;
        result.Mask = discMask;
        result.Image = discImg;
        result.Description = sprintf('Detected %d discoloration region(s).', discCount);
        result.HoleCount = 0;
        result.StainCount = 0;
        result.FingerCount = 0;
        result.DiscolorationCount = discCount;
        result.PlasticCount = 0;
        result.ImproperRollCount = 0;
        result.WetCount = 0;
        result.WrinkleCount = 0;
        result.GlossCount = 0;
        result.Boundary = discBoundary;
        result.D = NaN;
        result.DiscolorationRatio = discRatio;
        result.PlasticRatio = NaN;
        result.ImproperRollScore = NaN;
        result.WetRatio = NaN;
        result.WrinkleRatio = NaN;
        result.GlossRatio = NaN;
        fprintf('===== CLASSIFY DEFECT DEBUG END =====\n');
        return
    end
     [overMask, overCount, overImg, overBoundary, isOversize, z, skipOversize] = detectOversize(RGB);
    fprintf('Oversize -> count: %d, isOversize: %d, skipOversize: %d, z: %.4f\n', overCount, isOversize, skipOversize, z);

    if isOversize && overCount > 0
        fprintf('Result: OVERSIZE\n');
        result.Type = 'Oversize';
        result.Count = overCount;
        result.Mask = overMask;
        result.Image = overImg;
        result.Description = sprintf('Detected oversize glove. Z = %.4f.', z);
        result.HoleCount = 0;
        result.StainCount = 0;
        result.FingerCount = 0;
        result.DiscolorationCount = 0;
        result.PlasticCount = 0;
        result.ImproperRollCount = 0;
        result.WetCount = 0;
        result.WrinkleCount = 0;
        result.GlossCount = 0;
        result.Boundary = overBoundary;
        result.D = NaN;
        result.DiscolorationRatio = NaN;
        result.PlasticRatio = NaN;
        result.ImproperRollScore = NaN;
        result.WetRatio = NaN;
        result.WrinkleRatio = NaN;
        result.GlossRatio = NaN;
        fprintf('===== CLASSIFY DEFECT DEBUG END =====\n');
        return
    end

    [wetMask, wetCount, wetImg, wetBoundary, isWet, wetRatio] = detectWet(RGB);
    fprintf('Wet -> count: %d, isWet: %d, wetRatio: %.4f\n', wetCount, isWet, wetRatio);

    if isWet && wetCount > 0
        fprintf('Result: WET\n');
        result.Type = 'Wet';
        result.Count = wetCount;
        result.Mask = wetMask;
        result.Image = wetImg;
        result.Description = sprintf('Detected %d wet region(s).', wetCount);
        result.HoleCount = 0;
        result.StainCount = 0;
        result.FingerCount = 0;
        result.DiscolorationCount = 0;
        result.PlasticCount = 0;
        result.ImproperRollCount = 0;
        result.WetCount = wetCount;
        result.WrinkleCount = 0;
        result.GlossCount = 0;
        result.Boundary = wetBoundary;
        result.D = NaN;
        result.DiscolorationRatio = NaN;
        result.PlasticRatio = NaN;
        result.ImproperRollScore = NaN;
        result.WetRatio = wetRatio;
        result.WrinkleRatio = NaN;
        result.GlossRatio = NaN;
        fprintf('===== CLASSIFY DEFECT DEBUG END =====\n');
        return
    end

    [wrinkleMask, wrinkleCount, wrinkleImg, wrinkleBoundary, isWrinkle, wrinkleRatio] = detectWrinkle(RGB);
    fprintf('Wrinkle -> count: %d, isWrinkle: %d, wrinkleRatio: %.4f\n', wrinkleCount, isWrinkle, wrinkleRatio);

    if isWrinkle && wrinkleCount > 0
        fprintf('Result: WRINKLE\n');
        result.Type = 'Wrinkle';
        result.Count = wrinkleCount;
        result.Mask = wrinkleMask;
        result.Image = wrinkleImg;
        result.Description = sprintf('Detected %d wrinkle region(s).', wrinkleCount);
        result.HoleCount = 0;
        result.StainCount = 0;
        result.FingerCount = 0;
        result.DiscolorationCount = 0;
        result.PlasticCount = 0;
        result.ImproperRollCount = 0;
        result.WetCount = 0;
        result.WrinkleCount = wrinkleCount;
        result.GlossCount = 0;
        result.Boundary = wrinkleBoundary;
        result.D = NaN;
        result.DiscolorationRatio = NaN;
        result.PlasticRatio = NaN;
        result.ImproperRollScore = NaN;
        result.WetRatio = NaN;
        result.WrinkleRatio = wrinkleRatio;
        result.GlossRatio = NaN;
        fprintf('===== CLASSIFY DEFECT DEBUG END =====\n');
        return
    end

    [glossMask, glossCount, glossImg, glossBoundary, isGloss, glossRatio] = detectGloss(RGB);
    fprintf('Gloss -> count: %d, isGloss: %d, glossRatio: %.4f\n', glossCount, isGloss, glossRatio);

    if isGloss && glossCount > 0
        fprintf('Result: GLOSS\n');
        result.Type = 'Gloss';
        result.Count = glossCount;
        result.Mask = glossMask;
        result.Image = glossImg;
        result.Description = sprintf('Detected %d gloss region(s).', glossCount);
        result.HoleCount = 0;
        result.StainCount = 0;
        result.FingerCount = 0;
        result.DiscolorationCount = 0;
        result.PlasticCount = 0;
        result.ImproperRollCount = 0;
        result.WetCount = 0;
        result.WrinkleCount = 0;
        result.GlossCount = glossCount;
        result.Boundary = glossBoundary;
        result.D = NaN;
        result.DiscolorationRatio = NaN;
        result.PlasticRatio = NaN;
        result.ImproperRollScore = NaN;
        result.WetRatio = NaN;
        result.WrinkleRatio = NaN;
        result.GlossRatio = glossRatio;
        fprintf('===== CLASSIFY DEFECT DEBUG END =====\n');
        return
    end

    fprintf('Result: NO DEFECT\n');
    result.Type = 'No Defect';
    result.Count = 0;
    result.Mask = [];
    result.Image = RGB;
    result.Description = 'No defect detected.';
    result.HoleCount = 0;
    result.StainCount = 0;
    result.FingerCount = fingerCount;
    result.DiscolorationCount = 0;
    result.PlasticCount = 0;
    result.ImproperRollCount = 0;
    result.WetCount = 0;
    result.WrinkleCount = 0;
    result.GlossCount = 0;
    result.Boundary = [];
    result.D = NaN;
    result.DiscolorationRatio = NaN;
    result.PlasticRatio = NaN;
    result.ImproperRollScore = NaN;
    result.WetRatio = NaN;
    result.WrinkleRatio = NaN;
    result.GlossRatio = NaN;

    fprintf('===== CLASSIFY DEFECT DEBUG END =====\n');

end