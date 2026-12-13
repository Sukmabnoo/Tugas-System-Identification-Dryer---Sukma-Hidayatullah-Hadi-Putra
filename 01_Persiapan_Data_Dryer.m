
%% PERSIAPAN DATASET DRYER
% System Identification - MATLAB
% Input  : Heater Power
% Output : Outlet Air Temperature

clc;
clear;
close all;

%% 1. LOAD DATASET

try
    % Format dataset MATLAB terbaru
    S = load('dryer2_data.mat');

    if isfield(S,'input') && isfield(S,'output')
        u = S.input;
        y = S.output;

    else
        error('Format variabel terbaru tidak ditemukan.');
    end

catch
    try
        % Format dataset MATLAB lama
        S = load('dryer2.mat');

        u = S.u2;
        y = S.y2;

    catch
        error(['Dataset Dryer tidak ditemukan. ', ...
            'Pastikan file dryer2.mat atau dryer2_data.mat ', ...
            'tersedia pada folder kerja MATLAB.']);
    end
end

%% 2. PEMERIKSAAN DATA

u = u(:);
y = y(:);

fprintf('Jumlah data input  : %d\n',length(u));
fprintf('Jumlah data output : %d\n',length(y));

assert(length(u)==length(y), ...
    'Jumlah input dan output tidak sama.');

%% 3. SAMPLING TIME

Ts = 0.08;

%% 4. PEMBAGIAN DATA

N = length(y);

N_est = round(0.70*N);

u_est = u(1:N_est);
y_est = y(1:N_est);

u_val = u(N_est+1:end);
y_val = y(N_est+1:end);

%% 5. MEMBUAT OBJEK IDDATA

eData = iddata(y_est,u_est,Ts);

eData.Name = 'Dryer Estimation';
eData.InputName = {'Heater Power'};
eData.OutputName = {'Outlet Air Temperature'};

vData = iddata(y_val,u_val,Ts);

vData.Name = 'Dryer Validation';
vData.InputName = {'Heater Power'};
vData.OutputName = {'Outlet Air Temperature'};

%% 6. INFORMASI DATA

disp('DATA ESTIMASI');
present(eData);

disp('DATA VALIDASI');
present(vData);

%% 7. VISUALISASI DATA

figure('Name','Dryer Dataset');

subplot(2,1,1);

plot(eData.SamplingInstants,eData.OutputData);
hold on;
plot(vData.SamplingInstants + ...
    eData.SamplingInstants(end)+Ts, ...
    vData.OutputData);

title('Outlet Air Temperature');
ylabel('Temperature');
legend('Estimation','Validation');
grid on;

subplot(2,1,2);

plot(eData.SamplingInstants,eData.InputData);
hold on;
plot(vData.SamplingInstants + ...
    eData.SamplingInstants(end)+Ts, ...
    vData.InputData);

title('Heater Power');
xlabel('Time (seconds)');
ylabel('Input');
legend('Estimation','Validation');
grid on;

%% 8. IDPLOT

figure;
idplot(eData);

title('Dryer Estimation Data');

%% 9. MENYIMPAN DATASET

save('Dataset_Dryer.mat', ...
    'eData','vData','Ts','u','y');

disp('Dataset Dryer berhasil disiapkan.');
