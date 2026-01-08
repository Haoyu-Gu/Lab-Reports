%% 例 4：设计陷波滤波器（fs=1kHz，滤除 100Hz 干扰，3dB 边界 95Hz 和 105Hz）
fs = 1000;         % 采样频率 1 kHz

% ———— 归一化截止频率 ————
w1 = 95/ (fs/2);   % 95Hz 对应的归一化频率
w2 = 105/(fs/2);   % 105Hz 对应的归一化频率

% ———— 一阶 Butterworth 陷波滤波器 ————
[B, A] = butter(1, [w1, w2], 'stop');

% （可选）强制实部，确保没有微小虚部
B = real(B);
A = real(A);

% ———— 频率响应计算 ————
[h, w] = freqz(B, A, 1024, fs);
f = w;            % 这里 w 已经是以 Hz 为单位

% ———— 绘图 ————
figure;
plot(f, 20*log10(abs(h)), 'LineWidth', 1.2);
axis([50, 150, -30, 10]);
grid on;
xlabel('频率 / Hz');
ylabel('幅度 / dB');
title('例 4：陷波滤波器幅度响应（95Hz–105Hz）');

% ———— 保存到 “2.6拓展练习4” ————
outDir = '2.6拓展练习4';
if ~exist(outDir, 'dir')
    mkdir(outDir);
end
saveas(gcf, fullfile(outDir, '例4_陷波响应.pdf'));