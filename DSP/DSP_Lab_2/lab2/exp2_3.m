%% exp2_fft_ifft_demo.m
% Experiment 2 – FFT / IFFT applications
% Fixed version ‒ 2025-05-15

clear; clc; close all;

%% ---------- Common settings ----------
N      = 64;                 % half length
M      = 2*N;                % full length (128)
outDir = fullfile(pwd, '实验2', 'exp2_results');
if ~exist(outDir,'dir'), mkdir(outDir); end

k64  = 0:N-1;                % 0…63
k128 = 0:M-1;                % 0…127
tol  = 1e-11;

%% ---------- Part 1 : 2N-point real sequence DFT via one N-point FFT ----------
% x(n) = cos(2π·7n/N) + 0.5·cos(2π·19n/N) ,  n = 0…127
n128 = 0:M-1;
x128 = cos(2*pi*7*n128/N) + 0.5*cos(2*pi*19*n128/N);

% Pack even / odd samples into complex sequence g[n]
x_even = x128(1:2:end);          % n = 0,2,4…
x_odd  = x128(2:2:end);          % n = 1,3,5…
g      = x_even + 1j*x_odd;      % length-64 complex

% Single 64-point FFT
G = fft(g);

% Reconstruct 128-point DFT (Oppenheim-Schafer algorithm)
G_c   = conj(G(mod(-k64, N)+1));         % G*[(-k)_N]
Wk    = exp(-1j*2*pi*k64/M);             % W_M^k ,  M=128
X0_63 = 0.5*(G + G_c) - 0.5j*Wk.*(G - G_c);   % k = 0…63

% Nyquist term k = 64 (unique, purely real)
X64   = sum( x128 .* (-1).^n128 );        %  Σ x(n)(-1)^n

% Remaining part k = 65…127  (conjugate symmetry)
X65_127 = conj( X0_63(64:-1:2) );         % k=1…63 → 127…65

% Full 128-point spectrum
X128 = [X0_63, X64, X65_127];
assert(numel(X128)==numel(k128), 'Length mismatch fixed');

% Plot |X(k)|
figure('Color','w');
stem(k128, abs(X128), 'filled', 'MarkerSize', 3);
xlabel('k'); ylabel('|X(k)|');
title('128-point DFT magnitude');
grid on; set(gca,'FontSize',11);
exportgraphics(gcf, fullfile(outDir,'part1_dft_magnitude.pdf'), ...
               'ContentType','vector');

fprintf('Part 1  max imag(X[k]) for real input = %.3e\n', ...
        max(abs(imag(X128))));

%% ---------- Part 2 : IFFT of given X(k) on the unit circle ----------
rho   = 0.8;
k     = k64;
Xk    = 1 ./ (1 - rho*exp(-1j*2*pi*k/N));     % given samples

x_ifft   = ifft(Xk, 'symmetric');             % length-64 sequence
x_theory = rho.^k;                            % analytical rho^n

figure('Color','w');
stem(k, x_ifft, 'filled', 'MarkerSize', 3); hold on;
stem(k, x_theory, 'd');
xlabel('n'); ylabel('x(n)');
title('IFFT result vs rho^n');                              % 标题纯 ASCII
legend('IFFT result','rho^n (theory)','Location','best');   % 图例纯 ASCII
grid on; set(gca,'FontSize',11);
exportgraphics(gcf, fullfile(outDir,'part2_ifft_sequence.pdf'), ...
               'ContentType','vector');

fprintf('Part 2  max |IFFT − theory|          = %.3e\n', ...
        max(abs(x_ifft - x_theory)));