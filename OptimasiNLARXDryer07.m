
%% =========================================================
%  07 - OPTIMASI ORDE MODEL NLARX DRYER
%  Nonlinear Mapping: Tree Partition
% ==========================================================

clc;
clear;
close all;

%% 1. LOAD DATASET

load('Dataset_Dryer.mat');

fprintf('\n========================================\n');
fprintf('       OPTIMASI MODEL NLARX DRYER\n');
fprintf('========================================\n');

%% 2. RENTANG ORDE

naList = 1:4;
nbList = 1:4;
nkList = 1:3;

totalModel = length(naList)*length(nbList)*length(nkList);

hasil = zeros(totalModel,6);
jumlahHasil = 0;

%% 3. PENCARIAN MODEL NLARX

for na = naList

    for nb = nbList

        for nk = nkList

            try

                orders = [na nb nk];

                % Estimasi NLARX Tree Partition
                sys = nlarx(eData,orders,idTreePartition);

                % Validasi
                [yhat,fit] = compare(vData,sys);

                yActual = vData.OutputData(:);
                yPred = yhat.OutputData(:);

                N = min(length(yActual),length(yPred));

                yActual = yActual(1:N);
                yPred = yPred(1:N);

                % Perhitungan error
                rmse = sqrt(mean((yActual-yPred).^2));
                mae = mean(abs(yActual-yPred));

                % Jumlah parameter regresor
                jumlahHasil = jumlahHasil + 1;

                hasil(jumlahHasil,:) = [na nb nk ...
                    fit(1) rmse mae];

                fprintf(['NLARX(%d,%d,%d) | Fit=%.2f%% | ' ...
                    'RMSE=%.5f | MAE=%.5f\n'], ...
                    na,nb,nk,fit(1),rmse,mae);

            catch ME

                fprintf('NLARX(%d,%d,%d) gagal: %s\n', ...
                    na,nb,nk,ME.message);

            end

        end
    end
end

%% 4. MEMBUAT TABEL

hasil = hasil(1:jumlahHasil,:);

if isempty(hasil)
    error('Tidak ada model NLARX yang berhasil diestimasi.');
end

TabelOptimasi = array2table(hasil, ...
    'VariableNames', ...
    {'na','nb','nk','Fitting','RMSE','MAE'});

disp(' ');
disp('===== HASIL OPTIMASI NLARX =====');

disp(TabelOptimasi);

%% 5. MENGURUTKAN MODEL

kandidat = sortrows(TabelOptimasi, ...
    {'Fitting','RMSE','MAE'}, ...
    {'descend','ascend','ascend'});

disp(' ');
disp('===== 10 MODEL NLARX TERBAIK =====');

disp(kandidat(1:min(10,height(kandidat)),:));


%% 5A. VISUALISASI 10 MODEL NLARX TERBAIK

top10 = kandidat(1:min(10,height(kandidat)),:);

% Membuat label orde model
labelModel = compose('NLARX (%d,%d,%d)', ...
    top10.na, top10.nb, top10.nk);

nilaiFit = top10.Fitting;

%% MEMBUAT FIGURE

figure('Name','Optimasi NLARX Dryer', ...
    'Color','w','Position',[100 100 1100 750]);

tiledlayout(2,1,'TileSpacing','compact','Padding','compact');

%% GRAFIK 1: PERBANDINGAN FITTING SKALA 0-100%

nexttile;

barh(nilaiFit,0.65);

set(gca,'YDir','reverse', ...
    'YTick',1:height(top10), ...
    'YTickLabel',labelModel, ...
    'FontSize',10, ...
    'LineWidth',1);

xlabel('Validation Fitting (%)');
ylabel('Kombinasi Orde Model');

title('10 Model NLARX Terbaik - Skala Keseluruhan');

xlim([0 100]);
xticks(0:10:100);

grid on;
box on;

% Label nilai fitting
for i = 1:length(nilaiFit)
    text(nilaiFit(i)+0.5,i, ...
        sprintf('%.3f%%',nilaiFit(i)), ...
        'VerticalAlignment','middle', ...
        'FontSize',9);
end

%% GRAFIK 2: PEMBESARAN PERBEDAAN FITTING

nexttile;

plot(nilaiFit,1:height(top10),'o-', ...
    'LineWidth',1.8,'MarkerSize',7);

set(gca,'YDir','reverse', ...
    'YTick',1:height(top10), ...
    'YTickLabel',labelModel, ...
    'FontSize',10, ...
    'LineWidth',1);

xlabel('Validation Fitting (%)');
ylabel('Kombinasi Orde Model');

title('Pembesaran Perbedaan Fitting 10 Model Terbaik');

xlim([86.10 86.40]);
xticks(86.10:0.05:86.40);

grid on;
box on;

% Label nilai fitting
for i = 1:length(nilaiFit)
    text(nilaiFit(i)+0.003,i, ...
        sprintf('%.3f%%',nilaiFit(i)), ...
        'VerticalAlignment','middle', ...
        'FontSize',8);
end

sgtitle('Hasil Optimasi Orde Model NLARX Dryer', ...
    'FontSize',15,'FontWeight','bold');

%% SIMPAN GRAFIK

exportgraphics(gcf, ...
    'Grafik_Optimasi_NLARX_Dryer.png', ...
    'Resolution',300);


%% 6. MEMILIH MODEL TERBAIK

best = kandidat(1,:);

bestOrders = [best.na best.nb best.nk];

sysNLARX_Optimasi = nlarx(eData,bestOrders,idTreePartition);

fprintf('\n===== MODEL NLARX TERPILIH =====\n');

fprintf('na = %d\n',best.na);
fprintf('nb = %d\n',best.nb);
fprintf('nk = %d\n',best.nk);

fprintf('Fitting validasi = %.2f %%\n',best.Fitting);
fprintf('RMSE = %.6f\n',best.RMSE);
fprintf('MAE = %.6f\n',best.MAE);

present(sysNLARX_Optimasi);

%% 7. GRAFIK VALIDASI

figure;

compare(vData,sysNLARX_Optimasi);

title('Validasi NLARX Hasil Optimasi');

grid on;

%% 8. ANALISIS RESIDUAL

figure;

resid(vData,sysNLARX_Optimasi);

title('Residual NLARX Hasil Optimasi');

%% 9. MENYIMPAN HASIL

save('Hasil_Optimasi_NLARX_Dryer.mat', ...
    'TabelOptimasi','kandidat','best', ...
    'bestOrders','sysNLARX_Optimasi');

writetable(TabelOptimasi, ...
    'Tabel_Optimasi_NLARX.xlsx');

disp('Optimasi NLARX selesai.');
