classdef TrackingTest < matlab.unittest.TestCase
    %TRACKINGTEST Check the tracker against clips with known answers.

    properties (Constant)
        Root = fileparts(fileparts(mfilename("fullpath")))
        RodBox = [125 195 90 90]
    end

    properties
        RodFile
        Truth
    end

    methods (TestClassSetup)
        function setUp(testCase)
            import matlab.unittest.fixtures.PathFixture
            import matlab.unittest.fixtures.TemporaryFolderFixture
            testCase.applyFixture(PathFixture([testCase.Root, ...
                fullfile(testCase.Root, "src"), fullfile(testCase.Root, "examples")]));
            folder = testCase.applyFixture(TemporaryFolderFixture).Folder;
            testCase.RodFile = fullfile(string(folder), "rod.avi");
            testCase.Truth = generate_rod_clip(testCase.RodFile);
        end
    end

    methods (Test)
        function rodPositionAndRotation(testCase)
            results = track_nanomotor(testCase.RodFile, ...
                InitialBox=testCase.RodBox, RotationMethod="imregtform");
            ok = results.valid;
            testCase.verifyEqual(find(~ok), (201:203)');
            distance = hypot(results.x_px - testCase.Truth.x_px, ...
                results.y_px - testCase.Truth.y_px);
            testCase.verifyLessThan(max(distance(ok)), 5);
            testCase.verifyEqual(results.angle_deg(ok), ...
                testCase.Truth.angle_deg(ok), AbsTol=8);
        end

        function rodStartingLater(testCase)
            results = track_nanomotor(testCase.RodFile, StartFrame=2, ...
                EndFrame=40, InitialBox=testCase.RodBox, RotationMethod="none");
            testCase.verifyEqual(results.frame, (2:40)');
            testCase.verifyTrue(all(results.valid));
            testCase.verifyTrue(all(isnan(results.angle_deg)));
        end

        function frameRateOverride(testCase)
            args = {"InitialBox", testCase.RodBox, "RotationMethod", "none", "EndFrame", 20};
            normal = track_nanomotor(testCase.RodFile, args{:});
            faster = track_nanomotor(testCase.RodFile, args{:}, "FrameRate", 60);
            testCase.verifyEqual(faster.speed_px_s, 2 * normal.speed_px_s, RelTol=1e-6);
        end

        function janusClip(testCase)
            % End point measured separately with a dark-blob centroid.
            results = track_nanomotor(fullfile(testCase.Root, "data", "janus_particle.avi"), ...
                InitialBox=[311 411 80 80], RotationMethod="none");
            testCase.verifyTrue(all(results.valid));
            testCase.verifyEqual([results.x_px(end), results.y_px(end)], ...
                [171 148], AbsTol=6);
        end

        function savesOutputs(testCase)
            import matlab.unittest.fixtures.TemporaryFolderFixture
            folder = testCase.applyFixture(TemporaryFolderFixture).Folder;
            track_nanomotor(testCase.RodFile, InitialBox=testCase.RodBox, ...
                RotationMethod="none", EndFrame=10, OutputFolder=folder);
            testCase.verifyTrue(isfile(fullfile(folder, "results.csv")));
            testCase.verifyTrue(isfile(fullfile(folder, "results.png")));
        end

        function rotationIsSigned(testCase)
            mask = false(80);
            mask(38:43, 20:60) = true;
            mask(32:49, 54:60) = true;
            for expected = [-10 10]
                turned = imrotate(mask, expected, "nearest", "crop");
                actual = estimate_rotation(mask, turned, "imregtform");
                testCase.verifyEqual(actual, expected, AbsTol=1.5);
            end
        end

        function derivativeOfStraightLine(testCase)
            rate = differentiate((0:9)' * 3, 30);
            testCase.verifyEqual(rate, repmat(90, 10, 1), AbsTol=1e-10);
        end

        function cropKeepsSizeAtEdge(testCase)
            crop = crop_box(magic(10), [-3 8 6 6]);
            testCase.verifySize(crop, [6 6]);
        end

        function missingToolboxIsReported(testCase)
            testCase.assumeEmpty(which("iat_ecc"));
            testCase.verifyError(@() track_nanomotor(testCase.RodFile, ...
                InitialBox=testCase.RodBox), "track_nanomotor:missingIAT");
        end
    end
end
