clc; clear;

tmp = imread('a (8).jpg');
img = imread('a (1).jpg');

par.transform = 'euclidean';
par.levels = 2;
par.iterations = 20; %iterations per level

LKWarp = iat_LucasKanade(img, tmp, par);
ECCWarp = iat_ecc(img, tmp, par);

[M,N] = size(tmp);
[wimECC, suportECC] = iat_inverse_warping(img, ECCWarp, par.transform, 1:N, 1:M);

[~, grayerrorECC] = iat_error2gray(tmp,wimECC,suportECC);
% figure; imshow(uint8(wimECC)); figure;imshow(tmp); figure; imshow(grayerrorECC);

% iat_warping_area(img, ECCWarp, 1:N, 1:M);
[wimLK, suportLK] = iat_inverse_warping(img, LKWarp, par.transform, 1:N, 1:M);

[~, grayerrorLK] = iat_error2gray(tmp,wimLK,suportLK);

figure; imshow(uint8(wimLK)); figure;imshow(tmp); figure; imshow(grayerrorLK);

iat_warping_area(img, LKWarp, 1:N, 1:M);
