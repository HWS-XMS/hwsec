#! /usr/bin/env python3
import random
import sys

sys.path.append('../Programming/')
from programming_api import *

arduino_schematic_file  = r'./AES_Decipher/AES_Decipher.schematic'
arduino_source_file     = r'./AES_Decipher/AES_Decipher.ino'
programmer_name         = 'stk500v2'
programmer_port         = 'usb'
target_port             = get_target_port()
com_baudrate            = 115200

bootloader_hex_path     = r"../Programming/optiboot_atmega328.hex"

### current settings in calculator: https://eleccelerator.com/fusecalc/fusecalc.php?chip=atmega328p
lock_bits_init_value    = '0x3F'  ### default 0x3F
lock_bits_final_value   = '0xF7'  ### default 0x0F: Flash read prohibited
efuse_bits_value        = '0xFD'  ### default 0xFD
hfuse_bits_value        = '0xD6'  ### default 0xDE: EEPROM not affected by chip erase
lfuse_bits_value        = '0xFF'  ### default 0xFF

KEYWORDS                = [
    'KEY_BYTE_0',  'KEY_BYTE_1',  'KEY_BYTE_2',  'KEY_BYTE_3',
    'KEY_BYTE_4',  'KEY_BYTE_5',  'KEY_BYTE_6',  'KEY_BYTE_7',
    'KEY_BYTE_8',  'KEY_BYTE_9',  'KEY_BYTE_10', 'KEY_BYTE_11',
    'KEY_BYTE_12', 'KEY_BYTE_13', 'KEY_BYTE_14', 'KEY_BYTE_15'
]

def generate_random_byte() -> int:
    return random.getrandbits(8)

def generate_source_with_key(arduino_schematic_file, arduino_source_file):
    with open(arduino_schematic_file, 'r') as decipher_source_file, open(
            arduino_source_file, 'w') as decipher_destination_file:
        key_bytes   = []
        delays      = []
        for line in decipher_source_file:
            if line.startswith("#define"):
                s = line.split()
                if s[1] in KEYWORDS:
                    s[2] = str(generate_random_byte())
                    decipher_destination_file.write(s[0] + '\t' + s[1] + '\t' + s[2] + '\n')
                    key_bytes.append(s[2])
                else:
                    decipher_destination_file.write(line)
            else:
                decipher_destination_file.write(line)

    assert len(key_bytes)   == len(KEYWORDS)
    print("Generated a Random Key for AES Decipher: {}".format(key_bytes))
    return key_bytes

def main():
    group_no = int(input("Which Group number? "))

    print("Clearing chip and setting fuses...")
    """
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
    time.sleep(1)
    """
    
    print("Generating AES Decipher")
    key_bits = generate_source_with_key (
        arduino_schematic_file      = arduino_schematic_file,
        arduino_source_file         = arduino_source_file
    )
    time.sleep(1)
    hex_keybytes = "".join([f'{int(b):02X}' for b in key_bits])
    log_key_generation("../GROUPS-002.csv", group_no, 2, hex_keybytes)

    print("Compiling AES Decipher")
    compile(
        arduino_source_file         = arduino_source_file
    )
    time.sleep(1)
    
    print("Programming AES Decipher")
    program(
        arduino_source_file         = arduino_source_file,
        port                        = target_port
    )
    time.sleep(1)

if __name__ == "__main__":
    main()
