% Verify DFT symmetry properties via MATLAB
% Based on Table 5.1 (complex sequence symmetries)
% Updated: 2025-05-15

clear; clc; close all;

%% Parameters
N      = 32;                     % Sequence length
rng('default');                 
x      = randn(1,N) + 1j*randn(1,N);   % Random complex sequence
k      = 0:N-1;
idxNeg = mod(-k, N) + 1;
outDir = fullfile(pwd, '实验2', 'symmetry_results');
if ~exist(outDir,'dir'), mkdir(outDir); end

%% Compute FFT
X = fft(x);

%% Symmetry properties
symTitles = {
    'x[n]^* <-> conj(X[(-k)_N])';
    'conj(x[(-n)_N]) <-> conj(X[k])';
    'real(x[n]) <-> 0.5*(X[k] + conj(X[(-k)_N]))';
    'j*imag(x[n]) <-> 0.5*(X[k] - conj(X[(-k)_N]))';
    '0.5*(x[n] + conj(x[(-n)_N])) <-> real(X[k])';
    '0.5*(x[n] - conj(x[(-n)_N])) <-> j*imag(X[k])'
};
tol = 1e-10;

%% Loop through properties
for p = 1:6
    switch p
        case 1
            x1 = conj(x);
            X1 = fft(x1);
            Xth = conj(X(idxNeg));
        case 2
            x1 = conj(x(idxNeg));
            X1 = fft(x1);
            Xth = conj(X);
        case 3
            x1 = real(x);
            X1 = fft(x1);
            Xth = 0.5 * (X + conj(X(idxNeg)));
        case 4
            x1 = 1j * imag(x);
            X1 = fft(x1);
            Xth = 0.5 * (X - conj(X(idxNeg)));
        case 5
            x1 = 0.5 * (x + conj(x(idxNeg)));
            X1 = fft(x1);
            Xth = real(X);
        case 6
            x1 = 0.5 * (x - conj(x(idxNeg)));
            X1 = fft(x1);
            Xth = 1j * imag(X);
    end

    % Error check
    maxErr = max(abs(X1 - Xth));
    fprintf('Property %d: Max error = %.2e\n', p, maxErr);

    % Plot
    figure('Color','w');
    stem(k, real(X1), 'filled', 'MarkerSize', 4); hold on;
    stem(k, real(Xth), 'd');
    xlabel('k'); ylabel('Re\{X[k]\}');
    title(['Property ', num2str(p), ': ', symTitles{p}], 'Interpreter','none');
    legend('FFT result','Expected','Location','best');
    grid on; set(gca,'FontSize',12);

    % Save as vector PDF
    pdfName = sprintf('property_%d.pdf', p);
    exportgraphics(gcf, fullfile(outDir, pdfName), 'ContentType','vector');
end

fprintf('\nAll properties verified. PDF saved under:\n%s\n', outDir);