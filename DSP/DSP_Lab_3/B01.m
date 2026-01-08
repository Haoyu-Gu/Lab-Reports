%% 规范
Wp1 = 0.45*pi;  Wp2 = 0.65*pi;
Ws1 = 0.30*pi;  Ws2 = 0.80*pi;
Rp  = 1;        Rs  = 40;
Wp  = [Wp1, Wp2];
Ws  = [Ws1, Ws2];
Fs  = 2;   % 归一化 Fs

%% 确保输出目录存在
outDir = '2.6实验内容';
if ~exist(outDir, 'dir')
    mkdir(outDir);
end

%% 一、脉冲响应不变法设计
[n1, Wn1] = buttord(Wp, Ws, Rp, Rs, 's');
[Bs, As] = butter(n1, Wn1, 'bandpass', 's');
[bi, ai] = impinvar(Bs, As, Fs);

% 强制取实部
bi = real(bi);
ai = real(ai);

% 频率响应并保存
h1 = figure;
freqz(bi, ai, 1024, Fs);
title('脉冲响应不变法 频率响应');
saveas(h1, fullfile(outDir, 'ImpulseInvariance_Response.pdf'));

%% 二、双线性变换法设计
Wp_pre = tan(Wp/2);
Ws_pre = tan(Ws/2);
[n2, Wn2] = buttord(Wp_pre, Ws_pre, Rp, Rs, 's');
[Bs2, As2] = butter(n2, Wn2, 'bandpass', 's');
[bb, ab] = bilinear(Bs2, As2, Fs);

% 也强制取实部以防万一
bb = real(bb);
ab = real(ab);

h2 = figure;
freqz(bb, ab, 1024, Fs);
title('双线性变换法 频率响应');
saveas(h2, fullfile(outDir, 'BilinearTransform_Response.pdf'));

%% 三、对比两种方法
[H_i, w] = freqz(bi, ai, 1024, Fs);
[H_b, ~] = freqz(bb, ab, 1024, Fs);

h3 = figure;
plot(w/pi, 20*log10(abs(H_i))); hold on;
plot(w/pi, 20*log10(abs(H_b)));
grid on;
xlabel('归一化频率 (\times\pi rad/sample)');
ylabel('幅度 (dB)');
legend('Impulse Invariance','Bilinear');
title('两种方法幅度特性对比');
saveas(h3, fullfile(outDir, 'Comparison_Response.pdf'));