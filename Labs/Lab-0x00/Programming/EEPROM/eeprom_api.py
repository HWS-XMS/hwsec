import sys
sys.path.append('../')
from programming_api import *
import os

arduino_eeprom 	        = './EEPROM_ctrl/EEPROM_ctrl.ino'
programmer_name         = 'stk500v2'
programmer_port         = 'usb'
target_port             = '/dev/ttyACM0'
com_baudrate            = 115200
bootloader_hex_path     = "../optiboot_atmega328.hex"

### current settings in calculator: https://eleccelerator.com/fusecalc/fusecalc.php?chip=atmega328p
lock_bits_init_value    = '0x3F'  ### default 0x3F
lock_bits_final_value   = '0xF7'  ### default 0x0F: Flash read prohibited
efuse_bits_value        = '0xFD'  ### default 0xFD
hfuse_bits_value        = '0xD6'  ### default 0xDE: EEPROM not affected by chip erase
lfuse_bits_value        = '0xFF'  ### default 0xFF

class EEPROM_Controller(object):
    CMD_READ_EEPROM         = b'\x30'
    CMD_WRITE_EEPROM        = b'\x31'

    def __init__(self, port: str, baudrate=115_200, timeout=2):
        self._ser           = serial.Serial(port, baudrate=baudrate, timeout=timeout)
        self._uid_size      = 16
        time.sleep(2)

    def write_eeprom(self, eeprom_content: bytes):
        assert len(eeprom_content) == self._uid_size
        self._ser.write(self.CMD_WRITE_EEPROM)
        self._ser.write(eeprom_content)

    def read_eeprom(self) -> bytes:
        self._ser.write(self.CMD_READ_EEPROM)
        return self._ser.read(self._uid_size)

def upload_eeprom_sketch():
    # Set fuses not to erase EEPROM upon chip erase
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
    
    print("Compiling EEPROM_CTRL...")
    compile(arduino_source_file=arduino_eeprom)

    print("Programming EEPROM_CTRL...")
    program(arduino_source_file=arduino_eeprom, port=target_port)

def main():
    upload_eeprom_sketch()
    eeprom_ctrl = EEPROM_Controller(target_port)
    UID         = os.urandom(16)
    read_before = eeprom_ctrl.read_eeprom()
    eeprom_ctrl.write_eeprom(UID)
    read_after  = eeprom_ctrl.read_eeprom()

    print(len(read_before))
    print(len(read_after))
    for i in range(0, len(read_before)):
        print("{} -- {}".format(read_before[i], read_after[i]))

if __name__ == "__main__":
    main()