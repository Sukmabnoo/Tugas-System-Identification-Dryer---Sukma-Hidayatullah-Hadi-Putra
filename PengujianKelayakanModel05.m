
%% 05 - PENGUJIAN KELAYAKAN MODEL ARX DAN NLARX

clc;
clear;
close all;

%% 1. LOAD DATA

load('Dataset_Dryer.mat');
load('Model_ARX_Dryer.mat');
load('Model_NLARX_Dryer.mat');

%% 2. VALIDASI KEDUA MODEL

[yARX, fitARX] = compare(vData, sysARX);
[yNLARX, fitNLARX] = compare(vData, sysNLARX);

yActual = vData.OutputData(:);
yARX = yARX.OutputData(:);
yNLARX = yNLARX.OutputData(:);

N = min([length(yActual), length(yARX), length(yNLARX)]);

yActual = yActual(1:N);
yARX = yARX(1:N);
yNLARX = yNLARX(1:N);

resARX = yActual - yARX;
resNLARX = yActual - yNLARX;

%% 3. UJI STABILITAS ARX

% Untuk ARX diskrit, pole harus berada di dalam unit circle.
polesARX = roots(sysARX.A);

disp('===== UJI STABILITAS ARX =====');

disp('Pole ARX:');
disp(polesARX);

disp('Magnitude pole:');
disp(abs(polesARX));

if all(abs(polesARX) < 1)
    disp('Kesimpulan: Model ARX STABIL.');
else
    disp('Kesimpulan: Model ARX TIDAK STABIL.');
end

%% 4. GRAFIK POLE ARX

figure;

theta = linspace(0,2*pi,300);

plot(cos(theta), sin(theta), 'k--');
hold on;

plot(real(polesARX), imag(polesARX), ...
    'rx', 'MarkerSize', 12, 'LineWidth', 2);

xlabel('Real');
ylabel('Imaginary');
title('Stability Test - ARX Poles');

axis equal;
grid on;

legend('Unit Circle', 'ARX Poles');

%% 5. RESIDUAL AUTOCORRELATION ARX

figure;

resid(vData, sysARX);

sgtitle('Residual Analysis - ARX');

%% 6. RESIDUAL AUTOCORRELATION NLARX

figure;

resid(vData, sysNLARX);

sgtitle('Residual Analysis - NLARX');

%% 7. GRAFIK RESIDUAL KEDUA MODEL

time = (0:N-1)' * vData.Ts;

figure;

subplot(2,1,1);

plot(time, resARX, 'b');
yline(0,'k--');

title('Residual ARX');
xlabel('Time (seconds)');
ylabel('Residual');
grid on;

subplot(2,1,2);

plot(time, resNLARX, 'r');
yline(0,'k--');

title('Residual NLARX');
xlabel('Time (seconds)');
ylabel('Residual');
grid on;

%% 8. STATISTIK RESIDUAL

MeanResidual = [mean(resARX); mean(resNLARX)];

StdResidual = [std(resARX); std(resNLARX)];

RMSE = [sqrt(mean(resARX.^2)); ...
        sqrt(mean(resNLARX.^2))];

Model = {'ARX'; 'NLARX'};

TabelResidual = table(Model, MeanResidual, ...
    StdResidual, RMSE);

disp('===== STATISTIK RESIDUAL =====');
disp(TabelResidual);

%% 9. MENYIMPAN HASIL

save('Hasil_Pengujian_Kelayakan.mat', ...
    'polesARX', 'resARX', 'resNLARX', ...
    'TabelResidual', 'fitARX', 'fitNLARX');

disp('Pengujian kelayakan selesai.');
