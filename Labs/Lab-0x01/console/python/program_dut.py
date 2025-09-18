#! /usr/bin/env python3
import random
import string
import sys
import serial
from serial.tools import list_ports
import subprocess
import time
import mnemonic

from programming_api import *

KEYWORDS = [
    "PASSWORD_BYTE_00",
    "PASSWORD_BYTE_01",
    "PASSWORD_BYTE_02",
    "PASSWORD_BYTE_03",
    "PASSWORD_BYTE_04",
    "PASSWORD_BYTE_05",
    "PASSWORD_BYTE_06",
    "PASSWORD_BYTE_07",
    "PASSWORD_BYTE_08",
    "PASSWORD_BYTE_09",
    "PASSWORD_BYTE_10",
    "PASSWORD_BYTE_11",
    "PASSWORD_BYTE_12",
    "PASSWORD_BYTE_13",
    "PASSWORD_BYTE_14",
    "PASSWORD_BYTE_15",
    "PASSWORD_BYTE_16",
    "PASSWORD_BYTE_17",
    "PASSWORD_BYTE_18",
    "PASSWORD_BYTE_19",
    "PASSWORD_BYTE_20",
    "PASSWORD_BYTE_21",
    "PASSWORD_BYTE_22",
    "PASSWORD_BYTE_23",
    "PASSWORD_BYTE_24",
    "PASSWORD_BYTE_25",
    "PASSWORD_BYTE_26",
    "PASSWORD_BYTE_27",
    "PASSWORD_BYTE_28",
    "PASSWORD_BYTE_29",
    "PASSWORD_BYTE_30",
    "PASSWORD_BYTE_31"
]

DELAY_KEYWORDS  = [
    "RANDOM_WAIT_CYCLES",
]

SEED_KEYWORDS   = [
    "SEED_0",
    "SEED_1",
    "SEED_2",
    "SEED_3",
    "SEED_4",
    "SEED_5",
    "SEED_6",
    "SEED_7",
    "SEED_8",
    "SEED_9",
    "SEED_10",
    "SEED_11",
    "SEED_12",
    "SEED_13",
    "SEED_14",
    "SEED_15",
    "SEED_16",
    "SEED_17",
    "SEED_18",
    "SEED_19",
    "SEED_20",
    "SEED_21",
    "SEED_22",
    "SEED_23",
]

def generate_random_ascii_char() -> int:
    password_chars = string.ascii_letters + string.digits
    return int(ord(random.choice(password_chars)))

def generate_random_delay() -> int:
    return random.randint(0, 1024)

def generate_source(path_to_arduino_schematic_file: str, path_to_arduino_source_file: str, random_key: bool):
    mnemo = mnemonic.Mnemonic("english")
    words = mnemo.generate(256)
    words = words.split(" ")

    key_bytes = []
    for i in range(0, 32):
        if random_key:
            key_bytes.append(generate_random_ascii_char())
        else:
            key_bytes.append(0x41)

    with open(path_to_arduino_schematic_file, 'r') as source_file, open(path_to_arduino_source_file, 'w') as destination_file:
        mnemonic_index      = 0
        key_bytes_index     = 0
        random_delay        = None

        for line in source_file:
            if line.startswith("#define"):
                s = line.split()
                if s[1] in KEYWORDS:
                    s[2]            = str(key_bytes[key_bytes_index])
                    key_bytes_index = key_bytes_index + 1
                    destination_file.write(s[0] + '\t' + s[1] + '\t' + s[2] + '\n')
                elif s[1] in DELAY_KEYWORDS:
                    random_delay    = generate_random_delay()
                    s[2]            = str(random_delay)
                    destination_file.write(s[0] + '\t' + s[1] + '\t' + s[2] + '\n')
                elif s[1] in SEED_KEYWORDS:
                    s[2]            = '\"' + words[mnemonic_index] + '\"'
                    mnemonic_index  = mnemonic_index + 1
                    destination_file.write(s[0] + '\t' + s[1] + '\t' + s[2] + '\n')
                else:
                    destination_file.write(line)
            else:
                destination_file.write(line)

    assert len(key_bytes) == len(KEYWORDS)
    print("KEY:       {}".format(key_bytes))
    print("DELAY:     {}".format(random_delay))
    print("MNEMONICS: {}".format(words))

def main():
    group_no                = int(input("Which Group number? "))
    print(f"\nProgramming device for group {group_no} (0x{group_no:02x})")
    arduino_schematic_file  = "../../arduino/firmware/wallet/wallet.schematic"
    arduino_source_file     = "../../arduino/firmware/wallet/wallet.ino"
    programmer_name         = 'stk500v2'
    programmer_port         = 'usb'
    #MacOS
    target_port             = get_target_port()
    #Others
    #target_port             = get_target_port()
    assert target_port is not None
    bootloader_hex_path     = r"../../arduino/bootloader/optiboot_atmega328.hex"
    
    ### current settings in calculator: https://eleccelerator.com/fusecalc/fusecalc.php?chip=atmega328p
    lock_bits_init_value    = '0x3F'  ### default 0x3F
    lock_bits_final_value   = '0xF7'  ### default 0x0F: Flash read prohibited
    efuse_bits_value        = '0xFD'  ### default 0xFD
    hfuse_bits_value        = '0xD6'  ### default 0xDE: EEPROM not affected by chip erase
    lfuse_bits_value        = '0xFF'  ### default 0xFF

    """
    print("Clearing chip and setting fuses...")
    set_fuses(
        programmer_name             = programmer_name,
        programmer_port             = programmer_port,
        bootloader_hex_path         = bootloader_hex_path,
        lock_bits_init_value        = lock_bits_init_value,
        lock_bits_final_value       = lock_bits_final_value,
        efuse_bits_value            = efuse_bits_value,
        hfuse_bits_value            = hfuse_bits_value,
        lfuse_bits_value            = lfuse_bits_value
    )
    """

    print("Generating ")    
    generate_source(path_to_arduino_schematic_file=arduino_schematic_file, path_to_arduino_source_file=arduino_source_file, random_key=True)
    
    print("Compiling...")
    compile(arduino_source_file=arduino_source_file)
    
    print("Programming...")
    program(arduino_source_file=arduino_source_file, port=target_port)
    
if __name__ == "__main__":
    main()
