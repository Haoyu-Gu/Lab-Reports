% ppt内容.m
% 构造全通系统、线性相位 FIR 及非最小相位分解示例

%% 1. 构造一个四阶全通系统（全通阶数 >= 2）
a_ap = [1, -0.3,  0.5, -0.2, 0.1];   % 分母系数
b_ap = fliplr(a_ap);                % 分子系数（对称翻转）
[z_ap, p_ap, k_ap] = tf2zp(b_ap, a_ap);

disp('全通系统 (4 阶) 零点：'); disp(z_ap);
disp('全通系统 (4 阶) 极点：'); disp(p_ap);
% 分析：b[k] = a[N-k]，保证 |H(e^jω)|=1，零点与极点共轭倒置对称

%% 2. 四种类型线性相位 FIR 系统及零点位置
% Type I: 偶对称，长度偶数
bI   = [0.1, 0.3, 0.5, 0.5, 0.3, 0.1];
% Type II: 偶对称，长度奇数
bII  = [0.2, 0.4, 0.6, 0.4, 0.2];
% Type III: 反对称，长度偶数
bIII = [0.1, 0.3, 0, -0, -0.3, -0.1];
% Type IV: 反对称，长度奇数
bIV  = [0.2, 0.5, 0, -0.5, -0.2];

zeros_I   = roots(bI);
zeros_II  = roots(bII);
zeros_III = roots(bIII);
zeros_IV  = roots(bIV);

disp('Type I FIR 零点：');   disp(zeros_I);
disp('Type II FIR 零点：');  disp(zeros_II);
disp('Type III FIR 零点：'); disp(zeros_III);
disp('Type IV FIR 零点：');  disp(zeros_IV);
% 分析：Type I/II 零点关于实轴对称；Type III/IV 零点关于原点对称

%% 3. 非最小相位系统构造及分解
b_nm = [1, -1.8,  0.9, -0.2];  % 除零点存在于外单元圆
a_nm = 1;
z_nm = roots(b_nm);

% 分离外部零点与内部零点
z_out = z_nm(abs(z_nm)>1);
z_in  = z_nm(abs(z_nm)<=1);

% 构造最小相位系统：反转外部零点
b_min = poly([z_in; conj(1./z_out)]);
a_min = 1;

% 构造对应全通分量：H_ap2 = H_nm / H_min
b_ap2 = deconv(b_nm, b_min);
a_ap2 = fliplr(b_ap2);

disp('原系统 零点：'); disp(z_nm);
disp('最小相位系统 零点：'); disp(roots(b_min));
disp('对应全通系统 零点：'); disp(roots(b_ap2));

% 对比频率响应
w = linspace(0, pi, 512);
[H_nm, ~]   = freqz(b_nm, a_nm, w);
[H_min, ~]  = freqz(b_min, a_min, w);
[H_ap2, ~]  = freqz(b_ap2, a_ap2, w);

figure;
plot(w/pi, abs(H_nm), 'k', ...
     w/pi, abs(H_min),'b--', ...
     w/pi, abs(H_ap2),'r:' , 'LineWidth',1.2);
legend('原系统','最小相位','全通分量');
title('幅度响应对比'); xlabel('\omega/\pi'); ylabel('|H|'); grid on;

figure;
plot(w/pi, unwrap(angle(H_nm)), 'k', ...
     w/pi, unwrap(angle(H_min)),'b--', ...
     w/pi, unwrap(angle(H_ap2)),'r:' , 'LineWidth',1.2);
legend('原系统','最小相位','全通分量');
title('相位响应对比'); xlabel('\omega/\pi'); ylabel('Phase (rad)'); grid on;

%% 保存所有打开的图形为 PDF 文件
figHandles = findobj('Type','figure');
for ii = 1:length(figHandles)
    fig = figHandles(ii);
    set(fig, 'PaperPositionMode', 'auto');
    fname = sprintf('ppt_content_fig%d.pdf', ii);
    print(fig, fname, '-dpdf', '-fillpage');
end

fprintf('所有图形已保存为 PDF 文件。\n');