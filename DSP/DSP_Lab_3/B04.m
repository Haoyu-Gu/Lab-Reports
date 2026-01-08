%% 例 3：设计一巴特沃兹带通滤波器
%  3 dB 边界 f1=90 kHz, f2=110 kHz；
%  阻带 f3=120 kHz 处衰减 ≥10 dB；fs=400 kHz

fs = 400;           % 归一化单位：kHz
f1 = 90; f2 = 110; f3 = 120;

% ———— 预失真 ————
w1 = 2*fs * tan(2*pi*f1/(2*fs));
w2 = 2*fs * tan(2*pi*f2/(2*fs));
wr = 2*fs * tan(2*pi*f3/(2*fs));

% ———— 下方阻带边缘（避免 0） ————
fL = f1/2;                 % 取 45 kHz
wL = 2*fs * tan(2*pi*fL/(2*fs));

% ———— Butterworth 原型设计 ————
[N, wn] = buttord([w1, w2], [wL, wr], 3, 10, 's');
[B, A]  = butter(N, wn, 's');    % wn 长度为 2 时自动做带通

% ———— 双线性变换映射 ————
[num, den] = bilinear(B, A, fs);
num = real(num);
den = real(den);

% ———— 频率响应计算 ————
[h, w] = freqz(num, den);
f = w/pi * (fs/2);   % 0~200 kHz

% ———— 绘图 ————
figure;
plot(f, 20*log10(abs(h)), 'LineWidth', 1.2);
axis([40, 160, -30, 10]);
grid on;
xlabel('频率 / kHz');
ylabel('幅度 / dB');
title('例 3：Butterworth 带通滤波器幅度响应');

% ———— 保存到 “2.6拓展练习3” ————
outDir = '2.6拓展练习3';
if ~exist(outDir, 'dir')
    mkdir(outDir);
end
saveas(gcf, fullfile(outDir, '例3_带通幅度响应.pdf'));