#!/bin/zsh
# Compila e gera os snapshots (2x) em saida/
cd "$(dirname "$0")"
swift build -c release 2>&1 | grep -E "error|Build complete" 
.build/release/CaixaDeEntrada --snapshot saida/swift-claro.png --theme light
.build/release/CaixaDeEntrada --snapshot saida/swift-escuro.png --theme dark
