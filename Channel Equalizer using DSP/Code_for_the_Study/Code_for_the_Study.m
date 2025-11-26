% MATLAB Script for Channel Equalization using DSP

% Parameters 
N = 1000; % Number of symbols 
M = 4; % Modulation order (QPSK) 
SNR = 15;  % Signal-to-noise ratio in dB 
equalizerLength = 5; % Length of the equalizer 
mu = 0.01;  % Step size for LMS algorithm 

% Generate QPSK Symbols 
data = randi([0 M-1], N, 1); % Random data symbols 
txSignal = pskmod(data, M, pi/M); % QPSK 

% Simulate Channel with ISI and AWGN 
ISI = [0.9 0.5 0.3]; % Channel impulse response for ISI 
channelOutput = filter(ISI, 1, txSignal); % Pass signal through channel 
rxSignal = awgn(channelOutput, SNR, 'measured'); % Add AWGN to signal 

% Equalizer Initialization 
equalizerWeights = zeros(equalizerLength, 1); % Initialize equalizer weights 
equalizerOutput = zeros(N, 1); % Pre-allocate output 
errorSignal = zeros(N, 1); % Pre-allocate error vector 

% LMS Equalization 
for i = equalizerLength:N 
    % Select input vector for equalizer (tap delay line) 
    inputVector = rxSignal(i:-1:i-equalizerLength+1); 
    
    % Compute equalizer output 
    equalizerOutput(i) = equalizerWeights' * inputVector; 
    
    % Compute error (difference between desired signal and equalized output) 
    errorSignal(i) = txSignal(i) - equalizerOutput(i); 
    
    % Update equalizer weights using LMS algorithm 
    equalizerWeights = equalizerWeights + mu * errorSignal(i) * conj(inputVector); 
end 

% Demodulate Equalized Signal 
demodData = pskdemod(equalizerOutput, M, pi/M); 

% Calculate Bit Error Rate (BER) 
[~, BER] = biterr(data(equalizerLength:end), demodData(equalizerLength:end)); 

% Plot Results
figure;
subplot(3,1,1); 
plot(real(txSignal), imag(txSignal), 'o'); 
title('Transmitted Signal Constellation (QPSK)'); 
xlabel('In-Phase'); 
ylabel('Quadrature'); 

subplot(3,1,2); 
plot(real(rxSignal), imag(rxSignal), 'o'); 
title('Received Signal Constellation with ISI and Noise'); 
xlabel('In-Phase'); 
ylabel('Quadrature'); 

subplot(3,1,3); 
plot(real(equalizerOutput), imag(equalizerOutput), 'o'); 
title('Equalized Signal Constellation'); 
xlabel('In-Phase'); 
ylabel('Quadrature'); 

% Display BER 
disp(['Bit Error Rate (BER) after Equalization: ' num2str(BER)]);
