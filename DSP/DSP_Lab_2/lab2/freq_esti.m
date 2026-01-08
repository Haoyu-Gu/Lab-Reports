%% freq_estimation_experiment.m
% Monte-Carlo benchmark – Frequency estimation (77-sample sinusoid)
% -------------------------------------------------------------------
% 任务:
%   1) ≥2 种算法估计频率 (QIFFT / MUSIC / ESPRIT)
%   2) 统一 Nfft ≤ 2048
%   3) SNR ∈ {∞,20,10,5,0,-5}, 每档 ≥100 次
%   4) 绘制对数 MSE 曲线 + 波形 + 典型谱图 + 箱线图
% 依赖: Signal Processing Toolbox (awgn, pmusic), Signal Processing Toolbox (hilbert)
% Author: HY-Gu | Date: 2025-05-15

clear; clc; close all;

%% === 0. 载入信号与全局参数 ===
assert(exist('S.mat','file')==2, '找不到 S.mat，请将其放在当前工作目录');
load S                      % 假设变量 S 大小 77×1 或 1×77

x0    = S(:).';             % 1×77 行向量
fs    = 8000;               % 采样率 (Hz)
ftrue = 387;                % 真实频率 (Hz)

%% === 1. Monte-Carlo 参数 ===
Nfft   = 2048;
SNRdB  = [inf, 20, 10, 5, 0, -5];
nTrial = 100;
algNames = {'QIFFT','MUSIC','ESPRIT'};
nAlg   = numel(algNames);

MSE  = zeros(nAlg, numel(SNRdB));           % MSE 累加
Err  = zeros(nAlg, nTrial, numel(SNRdB));   % 保存每次误差用于箱线图

%% === 2. 输出路径准备 ===
outDir = fullfile(pwd, '实验2', 'freq_est_results');
subDir = {'signals','spectra','boxplots'};
if ~exist(outDir,'dir')
    mkdir(outDir);
end
% 将 cellfun 改成简单的 for + if
for k = 1:numel(subDir)
    thisDir = fullfile(outDir, subDir{k});
    if ~exist(thisDir, 'dir')
        mkdir(thisDir);
    end
end


%% === 3. 示例波形 (Clean + 三档噪声) ===
fig1 = figure('Color','w');
subplot(4,1,1);
stem(0:76, x0, 'filled');
xlabel('n'); ylabel('x[n]'); grid on;
title('Clean 77-sample sinusoid (f_0 ≈ 387 Hz)');

SNRshow = [20, 0, -5];
for k = 1:numel(SNRshow)
    subplot(4,1,k+1);
    xTmp = awgn(x0, SNRshow(k), 'measured');
    stem(0:76, xTmp, 'filled');
    xlabel('n'); ylabel('x[n]'); grid on;
    title(sprintf('Noisy signal, SNR = %d dB', SNRshow(k)));
end
exportgraphics(fig1, fullfile(outDir,'signals','waveforms.pdf'), 'ContentType','vector');
close(fig1);

%% === 4. Monte-Carlo 主循环 ===
for idxS = 1:numel(SNRdB)
    for tr = 1:nTrial
        % ———— 4.0 加噪 ————
        if isfinite(SNRdB(idxS))
            x = awgn(x0, SNRdB(idxS), 'measured');
        else
            x = x0;
        end

        % 生成解析信号 (Hilbert 变换)
        x_h = hilbert(x);   % 1×77 复向量
        
        % ———— 4.1 QIFFT ————
        f1 = qifft_est(x, fs, Nfft);
        
        % ———— 4.2 MUSIC ————
        [Pmusic, fgrid] = pmusic(x_h(:), 1, Nfft, fs);
        [~, im] = max(Pmusic);
        f2 = fgrid(im);

        % ———— 4.3 ESPRIT ————
        f3 = esprit_1tone_est(x_h, fs);

        % ———— 4.4 误差累加 ————
        errVec = [f1; f2; f3] - ftrue;
        MSE(:, idxS)    = MSE(:, idxS) + errVec.^2;
        Err(:, tr, idxS)= errVec;
    end
end

MSE = MSE / nTrial;   % 求均值

%% === 5. 绘制 MSE 曲线 & 打印数值 ===
fig2 = figure('Color','w');
SNRplot = SNRdB; SNRplot(1) = 35;  % 用 35 dB 表示 ∞
semilogy(SNRplot, MSE(1,:), '-o','LineWidth',1.2); hold on;
semilogy(SNRplot, MSE(2,:), '-s','LineWidth',1.2);
semilogy(SNRplot, MSE(3,:), '-d','LineWidth',1.2);
set(gca, ...
    'XDir','reverse', ...
    'XTick',[-5 0 5 10 20 35], ...
    'XTickLabel',{'-5','0','5','10','20','\infty'}, ...
    'FontSize',11);
xlabel('SNR (dB)'); ylabel('MSE (Hz^2)');
title(sprintf('Frequency-Estimation MSE vs SNR (N_{FFT} = %d)', Nfft));
legend(algNames,'Location','southwest'); grid on;
exportgraphics(fig2, fullfile(outDir,'mse_compare.pdf'),'ContentType','vector');
close(fig2);

fprintf('\n=== MSE (Hz^2) Table ===\n');
T = array2table(MSE, 'RowNames', algNames, 'VariableNames', compose('SNR_%s', replace(string(SNRdB),'Inf','Inf')));
disp(T);

%% === 6. 典型频谱图 (SNR = 0 dB) ===
x0db = awgn(x0, 0, 'measured');
fig3 = figure('Color','w','Position',[100 100 700 300]);

subplot(1,2,1);
ff = (0:Nfft-1)/Nfft * fs;
plot(ff, 20*log10(abs(fft(x0db, Nfft))/max(abs(fft(x0db, Nfft)))),'LineWidth',1);
xlabel('Frequency (Hz)'); ylabel('|X(f)| (dB)'); xlim([0 2000]); grid on;
title('Zero-padded FFT (0 dB)');

subplot(1,2,2);
[Pm, fgrid2] = pmusic(hilbert(x0db(:)),1,Nfft,fs);
plot(fgrid2, 10*log10(Pm/max(Pm)), 'LineWidth',1);
xlabel('Frequency (Hz)'); ylabel('Pseudo-spectrum (dB)');
xlim([300 500]); grid on; title('MUSIC (0 dB)');

exportgraphics(fig3, fullfile(outDir,'spectra','fft_music_0dB.pdf'),'ContentType','vector');
close(fig3);

%% === 7. 误差箱线图 ===
fig4 = figure('Color','w','Position',[100 100 800 350]);
SNR_label = {'\infty','20','10','5','0','-5'};
for a = 1:nAlg
    subplot(1,nAlg,a);
    data = squeeze(Err(a,:,:)).';   % nTrial×nSNR
    group = repmat(1:numel(SNRdB), nTrial, 1);
    boxplot(data(:), group(:), 'Labels', SNR_label);
    yline(0,'--k'); grid on;
    xlabel('SNR (dB)'); ylabel('Freq Error (Hz)');
    title(algNames{a});
end
exportgraphics(fig4, fullfile(outDir,'boxplots','error_boxplot.pdf'),'ContentType','vector');
close(fig4);

fprintf('\n✓ 所有结果已保存到: %s\n', outDir);

%% ------------------------------------------------------------------
% Function: QIFFT 四点插值 FFT 峰值估计
function f_est = qifft_est(x, fs, Nfft)
    X   = fft(x, Nfft);
    mag = abs(X);
    [~, idx] = max(mag);
    km1 = mod(idx-2, Nfft) + 1;
    kp1 = mod(idx,   Nfft) + 1;
    alpha = mag(km1); beta = mag(idx); gamma = mag(kp1);
    denom = alpha - 2*beta + gamma;
    if abs(denom) < eps
        delta = 0;
    else
        delta = 0.5*(alpha - gamma)/denom;
    end
    k0 = (idx-1) + delta;
    f_est = fs * k0 / Nfft;
end

% Function: ESPRIT 单音率估计 (order = 1)
function f_est = esprit_1tone_est(x, fs)
    x = x(:);
    X1 = x(1:end-1);
    X2 = x(2:end);
    phi = (X1' * X2) / (X1' * X1);
    f0  = fs * angle(phi) / (2*pi);
    f_est = abs(f0);
end