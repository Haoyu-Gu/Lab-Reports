% 教案：FFT 对周期不同信号的影响
% 自动保存为矢量图 PDF
% 日期：2025-05-15

clear; clc; close all;

%% 参数设置
k = 8;
n1 = 0:19;
n2 = 0:15;
outDir = fullfile(pwd, '实验2', '教案_fft_results');
if ~exist(outDir, 'dir'), mkdir(outDir); end

%% 第一组信号：20 点周期采样
xa1  = sin(2*pi*n1/k);
Xk1  = abs(fft(xa1));

%% 第二组信号：16 点周期采样
xa2  = sin(2*pi*n2/k);
Xk2  = abs(fft(xa2));

%% 绘图并保存
figure('Color','w');

subplot(2,2,1);
plot(n1, xa1, 'LineWidth', 1.2);
xlabel('t/T'); ylabel('x(n)');
title('Signal 1 (20-point)');
grid on;

subplot(2,2,2);
stem(0:length(Xk1)-1, Xk1, 'filled', 'MarkerSize', 3);
xlabel('k'); ylabel('|X(k)|');
title('DFT of Signal 1');
grid on;

subplot(2,2,3);
plot(n2, xa2, 'LineWidth', 1.2);
xlabel('t/T'); ylabel('x(n)');
title('Signal 2 (16-point)');
grid on;

subplot(2,2,4);
stem(0:length(Xk2)-1, Xk2, 'filled', 'MarkerSize', 3);
xlabel('k'); ylabel('|X(k)|');
title('DFT of Signal 2');
grid on;

% 保存为 PDF 矢量图
exportgraphics(gcf, fullfile(outDir, 'fft_comparison_demo.pdf'), ...
               'ContentType', 'vector');

fprintf('教案演示图已保存到：%s\n', outDir);