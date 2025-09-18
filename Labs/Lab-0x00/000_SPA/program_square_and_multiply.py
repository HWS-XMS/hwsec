#! /usr/bin/env python3
import random
import sys
sys.path.append('../Programming/')
from programming_api import *
import os
import pickle

arduino_schematic_file 	= r'./SquareAndMultiply/SquareAndMultiply.schematic'
arduino_source_file 	= r'./SquareAndMultiply/SquareAndMultiply.ino'
programmer_name         = 'stk500v2'
programmer_port     	= 'usb'
target_port             = get_target_port()
com_baudrate            = 115200
bootloader_hex_path     = r"../Programming/optiboot_atmega328.hex"

### current settings in calculator: https://eleccelerator.com/fusecalc/fusecalc.php?chip=atmega328p
lock_bits_init_value	= '0x3F'  ### default 0x3F
lock_bits_final_value   = '0xF7'  ### default 0x0F: Flash read prohibited
efuse_bits_value 		= '0xFD'  ### default 0xFD
hfuse_bits_value 		= '0xD6'  ### default 0xDE: EEPROM not affected by chip erase
lfuse_bits_value 		= '0xFF'  ### default 0xFF

log_path                = "snm.log"

KEYWORDS = [
    'KEY_BIT_0',  'KEY_BIT_1',  'KEY_BIT_2',  'KEY_BIT_3',  'KEY_BIT_4',  'KEY_BIT_5',  'KEY_BIT_6',  'KEY_BIT_7',
    'KEY_BIT_8',  'KEY_BIT_9',  'KEY_BIT_10', 'KEY_BIT_11', 'KEY_BIT_12', 'KEY_BIT_13', 'KEY_BIT_14', 'KEY_BIT_15',
    'KEY_BIT_16', 'KEY_BIT_17', 'KEY_BIT_18', 'KEY_BIT_19', 'KEY_BIT_20', 'KEY_BIT_21', 'KEY_BIT_22', 'KEY_BIT_23',
    'KEY_BIT_24', 'KEY_BIT_25', 'KEY_BIT_26', 'KEY_BIT_27', 'KEY_BIT_28', 'KEY_BIT_29', 'KEY_BIT_30', 'KEY_BIT_31'
]

def generate_random_bit() -> int:
    return random.getrandbits(1)

def generate_source_with_key(arduino_schematic_file, arduino_source_file):
    with open(arduino_schematic_file, 'r') as snm_source_file, open(arduino_source_file, 'w') as snm_destination_file:
        key_bits = []
        for line in snm_source_file:
            if line.startswith("#define"):
                s = line.split()
                if s[1] in KEYWORDS:
                    s[2] = str(generate_random_bit())
                    snm_destination_file.write(s[0] + '\t' + s[1] + '\t' + s[2] + '\n')
                    key_bits.append(s[2])
                else:
                    snm_destination_file.write(line)
            else:
                snm_destination_file.write(line)
    print("Generated a Random Key for Square and Multiply: {}".format(key_bits))

    return key_bits


def main():
    print(f"Target port: {target_port}")
    group_no = int(input("Which Group number? "))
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

    print("Generating Square and Multiply...")
    key_bits = generate_source_with_key (
        arduino_schematic_file      = arduino_schematic_file,
        arduino_source_file         = arduino_source_file
    )
    bin_keybits = "".join(key_bits)
    log_key_generation("../GROUPS-000.csv", group_no, 0, bin_keybits)


    print("Compiling Square and Multiply...")
    compile(
        arduino_source_file         = arduino_source_file
    )
    
    print("Programming Square and Multiply...")
    program(
        arduino_source_file         = arduino_source_file,
        port                        = target_port
    )

if __name__ == "__main__":
    main()
