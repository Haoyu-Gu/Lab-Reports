%% 2.4 扩展练习1：零极点分析并保存图像
% 父目录
parentDir = '实验3';
% 本次练习子目录
extDir    = fullfile(parentDir, '2.4扩展练习1');
if ~exist(extDir, 'dir')
    mkdir(extDir);
end

% -------------------
% 1. 定义系统
num = [1 -0.1 -0.3 -0.3 -0.2];
den = [1  0.1  0.2  0.2  0.5];

% 2. 零极点及增益
[z, p, k] = tf2zp(num, den);

% 3. 显示结果
disp('---- 系统零点 Zeros ----');
disp(z);
disp('---- 系统极点 Poles ----');
disp(p);
disp('---- 增益系数 k ----');
disp(k);

% 4. 二阶节形式
sos = zp2sos(z, p, k);
disp('---- 二阶节系数 SOS ----');
disp(real(sos));

% 5. 绘制并保存——极零图
h_fig = figure('Name', '扩展练习1：Pole-Zero Plot');
zplane(num, den);
title('扩展练习1：极零图');
grid on;
% 幅度响应
[H, w] = freqz(num, den, 512);
fig2 = figure;
plot(w, abs(H), 'LineWidth',1.2);
title('扩展练习1：幅度响应');
xlabel('\omega (rad/sample)'), ylabel('|H|'), grid on;
saveas(fig2, fullfile(extDir, '扩展练习1_幅度响应.pdf'));

% 相位响应
fig3 = figure;
plot(w, angle(H), 'LineWidth',1.2);
title('扩展练习1：相位响应');
xlabel('\omega (rad/sample)'), ylabel('Phase (rad)'), grid on;
saveas(fig3, fullfile(extDir, '扩展练习1_相位响应.pdf'));
% 保存为 PDF
saveas(h_fig, fullfile(extDir, '扩展练习1_极零图.pdf'));

disp(['已将极零图保存至：', fullfile(extDir, '扩展练习1_极零图.pdf')]);