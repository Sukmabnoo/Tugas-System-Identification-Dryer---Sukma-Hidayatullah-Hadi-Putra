
%% 02 - IDENTIFIKASI SISTEM LINIER ARX DRYER

clc;
clear;
close all;

%% 1. LOAD DATASET

load('Dataset_Dryer.mat');

%% 2. MENENTUKAN ORDE MODEL

na = 2;
nb = 2;
nk = 1;

orders = [na nb nk];

%% 3. ESTIMASI MODEL ARX

sysARX = arx(eData,orders);

%% 4. MENAMPILKAN MODEL

disp('===== MODEL ARX DRYER =====');

present(sysARX);

%% 5. VALIDASI MODEL

figure;

compare(vData,sysARX);

title('Validasi Model ARX Dryer');

grid on;

%% 6. ANALISIS RESIDUAL

figure;

resid(vData,sysARX);

title('Residual Analysis ARX Dryer');

%% 7. MENGHITUNG FITTING DAN RMSE

[yhat,fitARX] = compare(vData,sysARX);

yActual = vData.OutputData(:);
yPred = yhat.OutputData(:);

rmseARX = sqrt(mean((yActual-yPred).^2));

fprintf('\n===== HASIL MODEL ARX =====\n');

fprintf('Fitting ARX = %.2f %%\n',fitARX(1));

fprintf('RMSE ARX = %.6f\n',rmseARX);

%% 8. MENYIMPAN HASIL

save('Model_ARX_Dryer.mat', ...
    'sysARX','fitARX','rmseARX');

disp('Identifikasi ARX selesai.');
