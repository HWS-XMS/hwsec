#!/bin/zsh

mkdir release
pushd release
mkdir task_000
pushd task_000
cp ../../000_SPA/square_and_multiply_api.py .
cp ../../scope_api/scope_api.py .
cp -r ../../scripts_and_configs .
popd 

mkdir task_001
pushd task_001
cp ../../001_AES_ENCIPHER/encipher_api.py .
cp ../../scope_api/scope_api.py .
cp -r ../../scripts_and_configs .
popd 

mkdir task_002
pushd task_002
cp ../../002_AES_DECIPHER/decipher_api.py .
cp ../../002_AES_DECIPHER/decipher.elf .
cp ../../002_AES_DECIPHER/decipher.disasm .
cp ../../scope_api/scope_api.py .
cp -r ../../scripts_and_configs .
popd

cp ../Sheet/Lab-0x00.pdf .
popd

zip -r release.zip ./release/
rm -rf release
