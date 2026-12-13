
%% =========================================================
%  06 - OPTIMASI ORDE MODEL ARX DRYER
%  Metode: AutoRegressive with eXogenous Input (ARX)
%  Input : Heater Power
%  Output: Outlet Air Temperature
%  Dataset: Dataset_Dryer.mat
% ==========================================================

clc;
clear;
close all;

%% 1. LOAD DATASET

if ~isfile('Dataset_Dryer.mat')
    error('Dataset_Dryer.mat tidak ditemukan. Periksa folder kerja MATLAB.');
end

load('Dataset_Dryer.mat');

fprintf('\n========================================\n');
fprintf('       OPTIMASI MODEL ARX DRYER\n');
fprintf('========================================\n');

fprintf('Jumlah data estimasi : %d\n',length(eData.OutputData));
fprintf('Jumlah data validasi : %d\n',length(vData.OutputData));
fprintf('Sampling time        : %.4f detik\n',eData.Ts);

%% 2. MENENTUKAN RENTANG ORDE

naList = 1:4;
nbList = 1:4;
nkList = 1:3;

totalModel = length(naList)*length(nbList)*length(nkList);

% Preallocation untuk mempercepat proses
hasil = zeros(totalModel,7);
jumlahHasil = 0;

%% 3. PENCARIAN KOMBINASI ORDE ARX

fprintf('\nMemulai pencarian %d kombinasi model...\n\n',totalModel);

for na = naList

    for nb = nbList

        for nk = nkList

            try

                orders = [na nb nk];

                % Estimasi model ARX
                sys = arx(eData,orders);

                % Pengujian stabilitas model
                poles = roots(sys.A);

                stabil = all(abs(poles) < 1);

                % Validasi model
                [yhat,fit] = compare(vData,sys);

                yActual = vData.OutputData(:);
                yPred = yhat.OutputData(:);

                N = min(length(yActual),length(yPred));

                yActual = yActual(1:N);
                yPred = yPred(1:N);

                % Menghitung RMSE dan MAE
                rmse = sqrt(mean((yActual-yPred).^2));
                mae = mean(abs(yActual-yPred));

                % Menyimpan hasil optimasi
                jumlahHasil = jumlahHasil + 1;

                hasil(jumlahHasil,:) = [na nb nk ...
                    fit(1) rmse mae double(stabil)];

                fprintf(['ARX(%d,%d,%d) | Fit = %.2f%% | ' ...
                    'RMSE = %.5f | MAE = %.5f | Stabil = %d\n'], ...
                    na,nb,nk,fit(1),rmse,mae,stabil);

            catch ME

                fprintf('ARX(%d,%d,%d) gagal: %s\n', ...
                    na,nb,nk,ME.message);

            end

        end
    end
end

%% 4. MEMBUAT TABEL HASIL OPTIMASI

% Menghapus baris yang tidak terisi
hasil = hasil(1:jumlahHasil,:);

if isempty(hasil)
    error('Tidak ada model yang berhasil diestimasi.');
end

TabelOptimasi = array2table(hasil, ...
    'VariableNames', ...
    {'na','nb','nk','Fitting','RMSE','MAE','Stabil'});

disp(' ');
disp('========================================');
disp('       HASIL SELURUH OPTIMASI ARX');
disp('========================================');

disp(TabelOptimasi);

%% 5. MENYARING MODEL STABIL

kandidat = TabelOptimasi(TabelOptimasi.Stabil == 1,:);

if isempty(kandidat)

    error('Tidak ditemukan model ARX stabil pada rentang orde ini.');

end

%% 6. MENGURUTKAN MODEL

% Prioritas:
% 1. Fitting validasi tertinggi
% 2. RMSE terendah
% 3. MAE terendah

kandidat = sortrows(kandidat, ...
    {'Fitting','RMSE','MAE'}, ...
    {'descend','ascend','ascend'});

disp(' ');
disp('========================================');
disp('           10 MODEL TERBAIK');
disp('========================================');

disp(kandidat(1:min(10,height(kandidat)),:));

%% 7. MENENTUKAN MODEL TERBAIK

best = kandidat(1,:);

bestOrders = [best.na best.nb best.nk];

sysARX_Optimasi = arx(eData,bestOrders);

fprintf('\n========================================\n');
fprintf('        MODEL ARX TERPILIH\n');
fprintf('========================================\n');

fprintf('Orde na              : %d\n',best.na);
fprintf('Orde nb              : %d\n',best.nb);
fprintf('Delay nk             : %d\n',best.nk);

fprintf('Fitting validasi     : %.2f %%\n',best.Fitting);
fprintf('RMSE                 : %.6f\n',best.RMSE);
fprintf('MAE                  : %.6f\n',best.MAE);

disp(' ');
disp('Persamaan model ARX hasil optimasi:');

present(sysARX_Optimasi);

%% 8. UJI STABILITAS MODEL TERPILIH

polesOptimasi = roots(sysARX_Optimasi.A);

fprintf('\n===== UJI STABILITAS MODEL TERPILIH =====\n');

disp('Pole model:');
disp(polesOptimasi);

disp('Magnitude pole:');
disp(abs(polesOptimasi));

if all(abs(polesOptimasi)<1)
    disp('Model ARX hasil optimasi STABIL.');
else
    disp('Model ARX hasil optimasi TIDAK STABIL.');
end

%% 9. GRAFIK VALIDASI MODEL

figure;

compare(vData,sysARX_Optimasi);

title('Validasi Model ARX Hasil Optimasi');

grid on;

%% 10. ANALISIS RESIDUAL MODEL

figure;

resid(vData,sysARX_Optimasi);

title('Residual Analysis ARX Hasil Optimasi');

%% 11. PERBANDINGAN BASELINE DAN HASIL OPTIMASI

% Model baseline ARX(2,2,1)
sysARX_Baseline = arx(eData,[2 2 1]);

[yBase,fitBase] = compare(vData,sysARX_Baseline);

[yOpt,fitOpt] = compare(vData,sysARX_Optimasi);

yActual = vData.OutputData(:);

yBase = yBase.OutputData(:);
yOpt = yOpt.OutputData(:);

N = min([length(yActual),length(yBase),length(yOpt)]);

yActual = yActual(1:N);
yBase = yBase(1:N);
yOpt = yOpt(1:N);

rmseBase = sqrt(mean((yActual-yBase).^2));
rmseOpt = sqrt(mean((yActual-yOpt).^2));

maeBase = mean(abs(yActual-yBase));
maeOpt = mean(abs(yActual-yOpt));

Model = {'ARX Baseline';'ARX Optimasi'};

Fitting = [fitBase(1);fitOpt(1)];

RMSE = [rmseBase;rmseOpt];

MAE = [maeBase;maeOpt];

TabelPerbandingan = table(Model,Fitting,RMSE,MAE);

disp(' ');
disp('===== PERBANDINGAN BASELINE DAN OPTIMASI =====');

disp(TabelPerbandingan);

%% 12. GRAFIK PERBANDINGAN PREDIKSI

time = (0:N-1)'*vData.Ts;

figure;

plot(time,yActual,'k','LineWidth',1.3);
hold on;

plot(time,yBase,'b--','LineWidth',1.2);

plot(time,yOpt,'r-.','LineWidth',1.2);

xlabel('Time (seconds)');
ylabel('Outlet Air Temperature');

title('Perbandingan ARX Baseline dan ARX Optimasi');

legend('Data Aktual','ARX Baseline','ARX Optimasi', ...
    'Location','best');

grid on;

%% 13. GRAFIK PERBANDINGAN FITTING

figure;

bar(Fitting);

set(gca,'XTickLabel',Model);

ylabel('Fitting (%)');

title('Perbandingan Fitting ARX');

grid on;

%% 14. GRAFIK PERBANDINGAN RMSE

figure;

bar(RMSE);

set(gca,'XTickLabel',Model);

ylabel('RMSE');

title('Perbandingan RMSE ARX');

grid on;

%% 15. MENYIMPAN HASIL OPTIMASI

save('Hasil_Optimasi_ARX_Dryer.mat', ...
    'TabelOptimasi', ...
    'TabelPerbandingan', ...
    'kandidat', ...
    'best', ...
    'bestOrders', ...
    'sysARX_Optimasi', ...
    'polesOptimasi', ...
    'sysARX_Baseline', ...
    'fitBase', ...
    'fitOpt', ...
    'rmseBase', ...
    'rmseOpt', ...
    'maeBase', ...
    'maeOpt');

writetable(TabelOptimasi,'Tabel_Optimasi_ARX.xlsx');

writetable(TabelPerbandingan, ...
    'Tabel_Perbandingan_ARX.xlsx');

fprintf('\n========================================\n');
fprintf('       OPTIMASI ARX SELESAI\n');
fprintf('========================================\n');
