%% ———— 例 1：T=250μs (fs=4kHz)，3 阶 Butterworth 低通 fc=1kHz ————

% 采样率
fs = 1/250e-6;    % 4000 Hz

% 设计模拟原型
[Bs, As] = butter(3, 2*pi*1000, 's');

% 脉冲响应不变法映射
[num1, den1] = impinvar(Bs, As, fs);
% （可选）强制取实部，防止数值误差带来的微小虚部
num1 = real(num1);
den1 = real(den1);
[h1, w1] = freqz(num1, den1);

% 双线性变换法映射
[B2, A2] = butter(3, 2/250e-6, 's');  % 注意：教材示例里写的是 2/0.00025
[num2, den2] = bilinear(B2, A2, fs);
num2 = real(num2);
den2 = real(den2);
[h2, w2] = freqz(num2, den2);

% 画出对比响应
f = w1/pi * (fs/2);   % 对应频率轴：0 ~ fs/2
figure;
plot(f, abs(h1), '-.', 'LineWidth', 1.2); hold on;
plot(f, abs(h2), '-',  'LineWidth', 1.2);
grid on;
xlabel('频率 / Hz');
ylabel('幅值');
legend('脉冲响应不变法','双线性变换法','Location','Best');
title('例1：3 阶 Butterworth 低通滤波器 频率响应对比');

%% ———— 保存图像到 “2.6拓展练习1” ————
outDir = '2.6拓展练习1';
if ~exist(outDir,'dir')
    mkdir(outDir);
end
% 将当前 figure 保存为 PDF
saveas(gcf, fullfile(outDir, '例1_频率响应对比.pdf'));