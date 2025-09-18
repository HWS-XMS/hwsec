#!/bin/bash

mkdir student_release
pushd student_release

cp ../../Lab-0x01.pdf .

mkdir python
mkdir icestudio_blocks
mkdir verilog_sources
mkdir documentation
mkdir firmware

pushd python
cp ../../../console/python/dut.py .
cp ../../../console/python/glitch_ctrl.py .
popd 

pushd icestudio_blocks
cp ../../../controller/Flows/icestudio/CONFIG.ice .
cp ../../../controller/Flows/icestudio/GLITCH_CTRL.ice .
cp ../../../controller/Flows/icestudio/UART_RX.ice .
cp ../../../controller/Flows/icestudio/UART_TX.ice .
cp ../../../controller/Flows/icestudio/PLL60MHZ.ice .
cp ../../../controller/Flows/icestudio/PLL84MHZ.ice .
cp ../../../controller/Flows/icestudio/PLL96MHZ.ice .
popd

pushd verilog_sources
cp ../../../controller/Sources/verilog/glitchctrl.v .
cp ../../../controller/Sources/verilog/timescale.v .
cp ../../../controller/Sources/verilog/uart_rx.v .
cp ../../../controller/Sources/verilog/uart_tx.v .
cp ../../../controller/Sources/verilog/config.v .
popd

pushd documentation
cp -r ../../../docs/icesugar-nano/ .
cp -r ../../../docs/icestick/ .
popd

pushd firmware
cp ../../../arduino/firmware/wallet/build/arduino.avr.uno/wallet.ino.elf .
popd

popd

zip -r student_release.zip ./student_release
rm -rf student_release
