%% Fundamental Tone Estimation: Autocorrelation + YIN Methods
% Sampling rate 48 kHz, process files 1.m4a to 4.m4a

clear; clc;

% Parameters
targetFs      = 48000;         % target sampling rate
frameLenSec   = 0.02;          % frame length in seconds
minFreq       = 50;            % minimum expected pitch (Hz)
maxFreq       = 500;           % maximum expected pitch (Hz)
thresholdYIN  = 0.15;          % YIN absolute threshold

% File list
basePath  = '/Users/guhaoyu/Desktop/数字信号处理/实验/实验1/Audio/';
fileNames = {'1.m4a','2.m4a','3.m4a','4.m4a'};

% --- 自动创建输出目录 ---
imgDir = '/Users/guhaoyu/Desktop/数字信号处理/实验/实验1/imgs/E4';
if ~exist(imgDir, 'dir')
    mkdir(imgDir);
end

for idx = 1:length(fileNames)
    %% 读入 & 重采样
    file = fullfile(basePath, fileNames{idx});
    [x, fs] = audioread(file);
    if fs ~= targetFs
        x  = resample(x, targetFs, fs);
        fs = targetFs;
    end
    x = x(:,1);  % 只用单声道

    %% 低通滤波
    x = lowpass(x, 2000, fs);

    %% 分帧
    frameLen  = round(frameLenSec * fs);
    numFrames = floor(length(x) / frameLen);

    % 自相关法所需的延迟范围
    lagMin = max(floor(fs/maxFreq), 1);
    lagMax = min(floor(fs/minFreq), frameLen - 1);
    midIdx = frameLen;  % xcorr 返回向量中“零延迟”位置

    f0_ac  = zeros(1, numFrames);
    f0_yin = zeros(1, numFrames);

    for n = 1:numFrames
        frame = x((n-1)*frameLen + (1:frameLen));
        if rms(frame) < 0.04
            % 能量过低，认为无声
            continue;
        end

        % ----- 自相关法 -----
        r       = xcorr(frame, 'coeff');
        segment = r(midIdx + lagMin : midIdx + lagMax);
        [pks, locs] = findpeaks(segment);
        if ~isempty(pks)
            [~, I]    = max(pks);
            lag       = locs(I) + lagMin - 1;
            f0_ac(n) = fs / lag;
        end

        % ----- YIN 法 -----
        f0_yin(n) = yinPitch(frame, fs, minFreq, maxFreq, thresholdYIN);
    end

    %% 绘图 & 导出 PDF
    t = (0:numFrames-1) * frameLenSec;
    figure('Name', ['File ' fileNames{idx}]);
    subplot(3,1,1);
      plot((0:length(x)-1)/fs, x);
      xlabel('Time (s)'); ylabel('Amplitude');
      title(['Waveform: ' fileNames{idx}]);
    subplot(3,1,2);
      plot(t, f0_ac);
      xlabel('Time (s)'); ylabel('Frequency (Hz)');
      title('Autocorrelation f_0'); ylim([0 maxFreq+50]);
    subplot(3,1,3);
      plot(t, f0_yin);
      xlabel('Time (s)'); ylabel('Frequency (Hz)');
      title('YIN f_0'); ylim([0 maxFreq+50]);

    baseName = fileNames{idx}(1:end-4);
    outPDF   = fullfile(imgDir, sprintf('%s_estimation.pdf', baseName));
    exportgraphics(gcf, outPDF);

    %% 新增：保存 & 打印频率
    % 保存为 CSV
    outCSV1 = fullfile(imgDir, sprintf('%s_f0_ac.csv', baseName));
    outCSV2 = fullfile(imgDir, sprintf('%s_f0_yin.csv', baseName));
    writematrix(f0_ac', outCSV1);
    writematrix(f0_yin', outCSV2);

    % 在命令行打印（仅非零部分）
    fprintf('=== %s ===\n', fileNames{idx});
    fprintf('Autocorr f0 (Hz): ');
    fprintf('%.2f ', f0_ac(f0_ac>0));
    fprintf('\n');
    fprintf('YIN      f0 (Hz): ');
    fprintf('%.2f ', f0_yin(f0_yin>0));
    fprintf('\n\n');
end

%% YIN Pitch Detection Function
function f0 = yinPitch(frame, fs, fmin, fmax, thresh)
    N      = length(frame);
    maxLag = floor(fs / fmin);
    minLag = floor(fs / fmax);

    % 1. Difference function
    d = zeros(1, maxLag);
    for tau = 1:maxLag
        d(tau) = sum((frame(1:N-tau) - frame(1+tau:N)).^2);
    end

    % 2. Cumulative mean normalized difference
    d(1)  = 1;
    cmnd  = d;
    for tau = 2:maxLag
        cmnd(tau) = d(tau) / ((1/tau) * sum(d(1:tau)));
    end

    % 3. 阈值法寻找初步周期
    tauEstimate = 0;
    for tau = minLag:maxLag
        if cmnd(tau) < thresh
            tauEstimate = tau;
            break;
        end
    end
    if tauEstimate == 0
        f0 = 0;
        return;
    end

    % 4. 抛物插值精细化
    a = cmnd(max(tauEstimate-1,1));
    b = cmnd(tauEstimate);
    c = cmnd(min(tauEstimate+1, numel(cmnd)));
    delta = 0.5 * (a - c) / (a - 2*b + c);
    T0    = tauEstimate + delta;
    f0    = fs / T0;
end