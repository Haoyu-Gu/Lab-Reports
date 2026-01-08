%% 例 2：设计数字高通滤波器（通带 400~500Hz，通带纹波 0.5dB，阻带在 317Hz 处衰减 ≥19dB，fs=1000Hz）
fs = 1000;  

% ———— 频率预失真 ————
wc = 2*fs * tan(2*pi*400/(2*fs));   % 通带边缘预失真
wt = 2*fs * tan(2*pi*317/(2*fs));   % 阻带边缘预失真

% ———— Chebyshev I 原型设计 ————
[N, wn] = cheb1ord(wc, wt, 0.5, 19, 's');
[B, A]  = cheby1(N, 0.5, wn, 'high', 's');

% ———— 双线性变换映射 ————
[num, den] = bilinear(B, A, fs);
% 强制取实部以防微小虚数误差
num = real(num);
den = real(den);

% ———— 频率响应计算 ————
[h, w] = freqz(num, den);
f = w/pi * 500;   % 对应频率轴：0~500 Hz

% ———— 绘图 ————
figure;
plot(f, 20*log10(abs(h)), 'LineWidth', 1.2);
axis([0, 500, -80, 10]);
grid on;
xlabel('频率 / Hz');
ylabel('幅度 / dB');
title('例 2：数字高通滤波器幅度响应');

% ———— 保存 PDF ————
outDir = '2.6拓展练习2';
if ~exist(outDir, 'dir')
    mkdir(outDir);
end
saveas(gcf, fullfile(outDir, '例2_高通幅度响应.pdf'));