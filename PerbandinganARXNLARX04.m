
%% PERBANDINGAN MODEL ARX DAN NLARX - DRYER
% Sistem Identifikasi
% Input  : Heater Power
% Output : Outlet Air Temperature

clc;
clear;
close all;

%% 1. LOAD DATASET DAN MODEL

load('Dataset_Dryer.mat');

load('Model_ARX_Dryer.mat');

load('Model_NLARX_Dryer.mat');

disp('========================================');
disp(' PERBANDINGAN MODEL ARX DAN NLARX DRYER ');
disp('========================================');

%% 2. VALIDASI ULANG KEDUA MODEL

[yhatARX, fitARX] = compare(vData, sysARX);

[yhatNLARX, fitNLARX] = compare(vData, sysNLARX);

%% 3. MENGAMBIL DATA AKTUAL DAN PREDIKSI

yActual = vData.OutputData(:);

yPredARX = yhatARX.OutputData(:);

yPredNLARX = yhatNLARX.OutputData(:);

% Menyamakan panjang data

N = min([length(yActual), ...
         length(yPredARX), ...
         length(yPredNLARX)]);

yActual = yActual(1:N);
yPredARX = yPredARX(1:N);
yPredNLARX = yPredNLARX(1:N);

time = (0:N-1)' * vData.Ts;

%% 4. MENGHITUNG RESIDUAL

resARX = yActual - yPredARX;

resNLARX = yActual - yPredNLARX;

%% 5. MENGHITUNG RMSE DAN MAE

rmseARX = sqrt(mean(resARX.^2));

rmseNLARX = sqrt(mean(resNLARX.^2));

maeARX = mean(abs(resARX));

maeNLARX = mean(abs(resNLARX));

% Mengambil nilai fitting validasi

fitARX_val = fitARX(1);

fitNLARX_val = fitNLARX(1);

%% 6. MEMBUAT TABEL PERBANDINGAN

Model = {'ARX'; 'NLARX'};

Fitting_Validasi = [fitARX_val; fitNLARX_val];

RMSE = [rmseARX; rmseNLARX];

MAE = [maeARX; maeNLARX];

HasilPerbandingan = table( ...
    Model, ...
    Fitting_Validasi, ...
    RMSE, ...
    MAE);

disp(' ');
disp('===== TABEL PERBANDINGAN MODEL =====');

disp(HasilPerbandingan);

%% 7. GRAFIK AKTUAL VS PREDIKSI

figure;

plot(time, yActual, 'k', 'LineWidth', 1.5);
hold on;

plot(time, yPredARX, 'b--', 'LineWidth', 1.3);

plot(time, yPredNLARX, 'r-.', 'LineWidth', 1.3);

xlabel('Time (seconds)');
ylabel('Outlet Air Temperature');

title('Perbandingan Prediksi Model ARX dan NLARX');

legend('Data Aktual', ...
       'Prediksi ARX', ...
       'Prediksi NLARX', ...
       'Location', 'best');

grid on;

%% 8. GRAFIK PERBANDINGAN RESIDUAL

figure;

plot(time, resARX, 'b', 'LineWidth', 1.2);
hold on;

plot(time, resNLARX, 'r', 'LineWidth', 1.2);

yline(0, 'k--');

xlabel('Time (seconds)');
ylabel('Residual');

title('Perbandingan Residual Model ARX dan NLARX');

legend('Residual ARX', ...
       'Residual NLARX', ...
       'Zero Line', ...
       'Location', 'best');

grid on;

%% 9. GRAFIK PERBANDINGAN FITTING

figure;

bar([fitARX_val, fitNLARX_val]);

set(gca, 'XTickLabel', {'ARX', 'NLARX'});

ylabel('Fitting (%)');

title('Perbandingan Fitting Validasi');

grid on;

%% 10. GRAFIK PERBANDINGAN RMSE

figure;

bar([rmseARX, rmseNLARX]);

set(gca, 'XTickLabel', {'ARX', 'NLARX'});

ylabel('RMSE');

title('Perbandingan RMSE Validasi');

grid on;

%% 11. MENENTUKAN MODEL TERBAIK

fprintf('\n===== PENENTUAN MODEL TERBAIK =====\n');

fprintf('ARX   : Fitting = %.2f %% | RMSE = %.6f\n', ...
    fitARX_val, rmseARX);

fprintf('NLARX : Fitting = %.2f %% | RMSE = %.6f\n', ...
    fitNLARX_val, rmseNLARX);

% Kriteria: fitting lebih tinggi dan RMSE lebih rendah

if fitARX_val > fitNLARX_val && rmseARX < rmseNLARX

    modelTerbaik = 'ARX';

elseif fitNLARX_val > fitARX_val && rmseNLARX < rmseARX

    modelTerbaik = 'NLARX';

else

    modelTerbaik = 'Tidak ada pemenang berdasarkan kedua kriteria';

end

fprintf('\nModel terbaik berdasarkan kedua metrik: %s\n', ...
    modelTerbaik);

%% 12. MENYIMPAN HASIL PERBANDINGAN

save('Hasil_Perbandingan_Dryer.mat', ...
    'HasilPerbandingan', ...
    'fitARX_val', ...
    'fitNLARX_val', ...
    'rmseARX', ...
    'rmseNLARX', ...
    'maeARX', ...
    'maeNLARX', ...
    'modelTerbaik', ...
    'resARX', ...
    'resNLARX');

disp(' ');
disp('Program perbandingan ARX dan NLARX selesai.');

