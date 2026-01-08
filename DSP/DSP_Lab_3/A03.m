%% 2.4 扩展练习2：差分方程频率响应绘制并保存
% 父目录
parentDir = '实验3';
% 本次练习子目录
extDir    = fullfile(parentDir, '2.4扩展练习2');
if ~exist(extDir, 'dir')
    mkdir(extDir);
end

% -------------------
% 1. 系统差分方程系数
num = [0.8, -0.44, 0.36, 0.02];
den = [1,   0.7,  -0.45, -0.6];
k   = 256;  % 频率点数

% 2. 计算频率响应
w = 0 : pi/k : pi;
h = freqz(num, den, w);

% 3. 绘制子图
fig = figure('Name', '扩展练习2：频率响应', 'Position', [100 100 800 600]);

subplot(2,2,1);
plot(w/pi, real(h), 'LineWidth', 1.2); grid on;
title('实部'); xlabel('\omega/\pi'); ylabel('幅度');

subplot(2,2,2);
plot(w/pi, imag(h), 'LineWidth', 1.2); grid on;
title('虚部'); xlabel('\omega/\pi'); ylabel('幅度');

subplot(2,2,3);
plot(w/pi, abs(h),  'LineWidth', 1.2); grid on;
title('幅度谱'); xlabel('\omega/\pi'); ylabel('幅值');

subplot(2,2,4);
plot(w/pi, angle(h),'LineWidth', 1.2); grid on;
title('相位谱'); xlabel('\omega/\pi'); ylabel('弧度');

% 4. 保存为 PDF
outFile = fullfile(extDir, '扩展练习2_频率响应.pdf');
saveas(fig, outFile);
disp(['已将频率响应保存至：', outFile]);