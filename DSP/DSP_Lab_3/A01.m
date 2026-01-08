%% 2.4 实验内容——系统分析并保存结果为 PDF
% 新建输出文件夹
outputDir = '实验3';
if ~exist(outputDir,'dir')
    mkdir(outputDir);
end

% 1. 系统系数
b = [0.0528, 0.0797, 0.1295, 0.1295, 0.0797, 0.0528];  % 分子
a = [1, -1.8107, 2.4947, -1.8801, 0.9537, -0.2336];     % 分母

% 2. 计算零点和极点
z = roots(b);
p = roots(a);

% 3. 显示在命令行
disp('---- 系统零点 Zeros ----');
disp(z);
disp('---- 系统极点 Poles ----');
disp(p);

% 4. 幅度响应
[H, w] = freqz(b, a, 512);
fig1 = figure('Name','Magnitude Response');
plot(w, abs(H), 'LineWidth', 1.2);
title('幅度响应 |H(e^{j\omega})|');
xlabel('归一化频率 \omega (rad/sample)');
ylabel('幅度');
grid on;
saveas(fig1, fullfile(outputDir, '幅度响应.pdf'));

% 5. 相位响应
fig2 = figure('Name','Phase Response');
plot(w, angle(H), 'LineWidth', 1.2);
title('相位响应 ∠H(e^{j\omega})');
xlabel('归一化频率 \omega (rad/sample)');
ylabel('相位 (rad)');
grid on;
saveas(fig2, fullfile(outputDir, '相位响应.pdf'));

% 6. 极零图
fig3 = figure('Name','Pole-Zero Plot');
zplane(b, a);
title('极零图');
saveas(fig3, fullfile(outputDir, '极零图.pdf'));

% 7. 零点与极点数值写入 PDF
fig4 = figure('Visible','off');
txt_z = sprintf('Zeros:\n%s', num2str(z, '%0.4f%+0.4fj\n'));
txt_p = sprintf('Poles:\n%s', num2str(p, '%0.4f%+0.4fj\n'));
text(0.1, 0.6, txt_z, 'FontSize', 12);
text(0.1, 0.2, txt_p, 'FontSize', 12);
axis off;
title('零点与极点数值', 'FontSize', 14);
saveas(fig4, fullfile(outputDir, '零极点数值.pdf'));

disp(['所有图表和结果已保存到目录：', outputDir]);