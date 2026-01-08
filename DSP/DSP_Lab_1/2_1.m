% 整体脚本，实现：
% Part 2A: 不同 Z 值下 x[n]=exp(Z·n] 的实虚部绘图，并计算周期
% Part 2B: 正弦序列与复指数序列的频率、周期计算及绘图
% Part 3 : square, sawtooth, sinc 函数学习绘图

clear; close all; clc;

%% Part 2A：绘制 x[n] = exp(Z·n) 在不同 Z 下的实部和虚部
n = 0:49;  % 取 n = 0 ~ 49

Zs = {...
    -1/12 + 1i*pi/6,  'Z = -1/12 + j·π/6'; ...
     1/12 + 1i*pi/6,  'Z =  1/12 + j·π/6'; ...
     1/12 + 0i,       'Z =  1/12'; ...
     2    + 1i*pi/6,  'Z =  2    + j·π/6' ...
    };

for k = 1:size(Zs,1)
    Z = Zs{k,1};
    titleStr = Zs{k,2};
    
    x = exp(Z * n);    % 生成 x[n]
    figure;
    plot(n, real(x), 'o-','LineWidth',1.2); hold on;
    plot(n, imag(x), 's--','LineWidth',1.2);
    grid on;
    xlabel('n');
    ylabel('Amplitude');
    title(['Real/Imag of e^{Z n}, ', titleStr]);
    legend('Real\{x[n]\}','Imag\{x[n]\}','Location','best');
end

% 当 Z = j·π/6 时，计算周期
Z0 = 1i * pi/6;
omega0 = imag(Z0);        % 数字角频率 ω0 = π/6
N0 = 2*pi / omega0;       % 周期 N0
fprintf('当 Z = j·π/6 时，周期 N0 = 2π/(π/6) = %d 样点\n', round(N0));


%% Part 2B：
% (1) x[n] = 1.5*sin(2π·0.1·n) 的频率与周期，并绘图
n = 0:49;                  % 重设 n
f1 = 0.1;                  % 数字频率
x1 = 1.5 * sin(2*pi*f1*n); % 生成序列
N1 = 1 / f1;               % 周期 N = 1/f

fprintf('x[n]=1.5*sin(2π·0.1·n) 的数字频率 f = %.2f，周期 N = %.0f 样点\n', f1, N1);

figure;
stem(n, x1, 'filled');
grid on;
xlabel('n');
ylabel('x[n]');
title('x[n] = 1.5 \cdot sin(2\pi \cdot 0.1 \, n)');

% (2) 复指数 x[n] = exp(j·2π·0.9·n)
f2 = 0.9;                  % 数字频率
x2 = exp(1i * 2*pi*f2 * n);
% 将 0.9 写成分数 9/10，可知周期 N2 = 10
N2 = 10;
fprintf('复指数 exp(j2π·0.9·n) 的数字频率 f = %.1f = 9/10，周期 N = %d 样点\n', f2, N2);

figure;
plot(n, real(x2), 'o-','LineWidth',1.2); hold on;
plot(n, imag(x2), 's--','LineWidth',1.2);
grid on;
xlabel('n');
ylabel('Amplitude');
title('Real/Imag of e^{j 2\pi \cdot 0.9 n}');
legend('Real','Imag','Location','best');



%% Part 3：学习并绘制 square（方波）、sawtooth（锯齿波）和 sinc 函数
t = linspace(-1,1,500);   % 连续时间向量

% 3A 方波 (频率 5 Hz)
sq = square(2*pi*5*t);

figure;
plot(t, sq,'LineWidth',1.2);
grid on;
xlabel('t');
ylabel('Amplitude');
title('Square Wave, 5 Hz');

% 3B 锯齿波 (频率 5 Hz)
sw = sawtooth(2*pi*5*t);

figure;
plot(t, sw,'LineWidth',1.2);
grid on;
xlabel('t');
ylabel('Amplitude');
title('Sawtooth Wave, 5 Hz');

% 3C sinc 函数 (sinc(x) = sin(pi x)/(pi x))
si = sinc(5*t);  % MATLAB 的 sinc 已自带 π
figure;
plot(t, si,'LineWidth',1.2);
grid on;
xlabel('t');
ylabel('sinc(5t)');
title('sinc Function, sinc(5t)');


% 交互式产生 5 种常见离散信号并绘图

clear; clc;

%% 用户输入部分
N  = input('请输入信号长度 N（正整数）： ');
n  = 0:N-1;  % 统一时间/样本指标

fprintf('\n-- 正弦信号参数输入 --\n');
A  = input('  振幅 A = ');
f  = input('  频率 f （Hz）= ');
Fs = input('  采样频率 Fs （Hz）= ');
phi= input('  相位 phi （rad）= ');

fprintf('\n-- 复指数信号参数输入 --\n');
r  = input('  幅值 r = ');
w  = input('  角频率 ω （rad/sample）= ');

fprintf('\n-- 指数序列参数输入 --\n');
a  = input('  底数 a = ');

%% 信号生成
% 1. 单位抽样序列 δ[n]
delta = zeros(1, N);
delta(1) = 1;

% 2. 单位阶跃序列 u[n] (n>=0 全 1)
u = ones(1, N);

% 3. 正弦序列 x[n] = A*sin(2*pi*f*n/Fs + phi)
x_sin = A * sin(2*pi * f * n / Fs + phi);

% 4. 复指数序列 x[n] = r * exp(j * w * n)
x_cexp = r * exp(1j * w * n);

% 5. 指数序列 x[n] = a.^n
x_exp = a .^ n;

%% 绘图
figure('Name','五种离散信号','NumberTitle','off','Position',[100 100 600 800]);

subplot(5,1,1);
stem(n, delta, 'filled');
grid on;
title('1. 单位抽样序列 \delta[n]');
xlabel('n'); ylabel('\delta[n]');

subplot(5,1,2);
stem(n, u, 'filled');
grid on;
title('2. 单位阶跃序列 u[n]');
xlabel('n'); ylabel('u[n]');

subplot(5,1,3);
plot(n, x_sin, 'o-','LineWidth',1);
grid on;
title(sprintf('3. 正弦序列: A=%.2g, f=%.2gHz, Fs=%.2gHz, \\phi=%.2g', A, f, Fs, phi));
xlabel('n'); ylabel('x_{sin}[n]');

subplot(5,1,4);
plot(n, real(x_cexp), 'o-', n, imag(x_cexp), 's--','LineWidth',1);
grid on;
legend('Re\{x_{cexp}\}','Im\{x_{cexp}\}','Location','best');
title(sprintf('4. 复指数序列: r=%.2g, \\omega=%.2g rad/sample', r, w));
xlabel('n'); ylabel('幅度');

subplot(5,1,5);
plot(n, x_exp, '.-','LineWidth',1);
grid on;
title(sprintf('5. 指数序列: a=%.2g', a));
xlabel('n'); ylabel('x_{exp}[n]');

% 调整子图间距
tightfig;
