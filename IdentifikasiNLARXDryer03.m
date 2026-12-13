
%% IDENTIFIKASI SISTEM NONLINIER NLARX DRYER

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

%% 3. ESTIMASI MODEL NLARX

sysNLARX = nlarx(eData, orders, idTreePartition);

%% 4. MENAMPILKAN MODEL

disp('===== MODEL NLARX DRYER =====');

present(sysNLARX);

%% 5. VALIDASI MODEL

[yhatNL, fitNLARX] = compare(vData, sysNLARX);

%% 6. MENGAMBIL DATA AKTUAL DAN PREDIKSI

yActual = vData.OutputData(:);
yPred = yhatNL.OutputData(:);

N = min(length(yActual), length(yPred));

yActual = yActual(1:N);
yPred = yPred(1:N);

time = (0:N-1)' * vData.Ts;

%% 7. GRAFIK VALIDASI MANUAL

figure;

plot(time, yActual, 'k', 'LineWidth', 1.2);
hold on;

plot(time, yPred, 'b', 'LineWidth', 1.2);

xlabel('Time (seconds)');
ylabel('Outlet Air Temperature');

title('Validasi Model NLARX Dryer');

legend('Data Aktual', 'Prediksi NLARX', ...
    'Location', 'best');

grid on;

%% 8. ANALISIS RESIDUAL

figure;

resid(vData, sysNLARX);

title('Residual Analysis NLARX Dryer');

%% 9. MENGHITUNG RMSE

rmseNLARX = sqrt(mean((yActual-yPred).^2));

fprintf('\n===== HASIL MODEL NLARX =====\n');

fprintf('Fitting NLARX = %.2f %%\n', fitNLARX(1));

fprintf('RMSE NLARX = %.6f\n', rmseNLARX);

%% 10. MENYIMPAN HASIL

save('Model_NLARX_Dryer.mat', ...
    'sysNLARX', 'fitNLARX', 'rmseNLARX');

disp('Identifikasi NLARX selesai.');
