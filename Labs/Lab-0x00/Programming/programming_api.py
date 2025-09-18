import serial
from serial.tools import list_ports
import subprocess
import time
import os
from datetime import datetime

def _get_usb(vendor: int, product:int):
	ports = list_ports.comports()
	for port in ports:
		if port.vid == vendor and port.pid == product:
			return port.device


def get_programmer_port(vendor = 0x03eb, product = 0x2104):
	return _get_usb(vendor, product)


def get_target_port(vendor = 0x2341, product = 0x0043):
	return _get_usb(vendor, product)


def program(
        hex_file_path:    str, 
        port:             str,
        mcu:              str = "atmega328p",
        programmer:       str = "arduino",
        baud:             int = 115200
    ):
    upload_cmd = [
        "avrdude",
        "-c", programmer,
        "-p", mcu,
        "-P", port,
        "-b", str(baud),
        "-U", f"flash:w:{hex_file_path}:i"
    ]
    print(" ".join(upload_cmd))
    result = subprocess.run(upload_cmd, capture_output=True)
    if result.returncode != 0:
        print(result.stderr.decode("UTF-8"))
        raise Exception("Upload failed!")

def compile(
        source_directory:    str,
        makefile_target:     str = "all"
    ):
    compile_cmd = [
        "make",
        "-C", source_directory,
        makefile_target
    ]
    print(" ".join(compile_cmd))
    result = subprocess.run(compile_cmd, capture_output=True)
    if result.returncode != 0:
        print(result.stdout.decode("UTF-8"))
        print(result.stderr.decode("UTF-8"))
        raise Exception("Compilation failed!")

def set_fuses(
        programmer_name:        str,
        programmer_port:        str,
        bootloader_hex_path:    str,
        lock_bits_init_value:   int,
        lock_bits_final_value:  int,
        efuse_bits_value:       int,
        hfuse_bits_value:       int,
        lfuse_bits_value:       int
    ):
    erase_initial_fuses = [
        "sudo",
        "avrdude",
        "-v",
        "-patmega328p",
        "-c{}".format(programmer_name),
        "-P{}".format(programmer_port),
        "-b19200",
        "-e",
        "-Ulock:w:{}:m".format(lock_bits_init_value),
        "-Uefuse:w:{}:m".format(efuse_bits_value),
        "-Uhfuse:w:{}:m".format(hfuse_bits_value),
        "-Ulfuse:w:{}:m".format(lfuse_bits_value)
    ]
    print(" ".join(erase_initial_fuses))
    result = subprocess.run(erase_initial_fuses, capture_output=True)
    if result.returncode != 0:
        print(result.stderr.decode("UTF-8"))
        raise Exception("Erasing failed!")

    upload_bootloader_and_set_fuses = [
        "sudo",
        "avrdude",
        "-v",
        "-patmega328p",
        "-c{}".format(programmer_name),
        "-P{}".format(programmer_port),
        "-b19200",
        "-Uflash:w:{}:i".format(bootloader_hex_path),
        "-Ulock:w:{}:m".format(lock_bits_final_value)
    ]
    result = subprocess.run(upload_bootloader_and_set_fuses, capture_output=True)
    if result.returncode != 0:
        print(result.stderr.decode("UTF-8"))
        raise Exception("Setting fuses failed")

def log_key_generation(file_path: str, group: int, assignment: int, key: str):
    logstr = f'"{datetime.now()}","0x{group:02x}","{assignment:03d}","{key}"'
    print(logstr)
    creating_new = not os.path.exists(file_path)
    with open(file_path, "a") as logfile:
        if creating_new:
            logfile.write("Timestamp, Group, Assignment, Key\n")
            print("///////////////////////////////////////")
            print("//  WARNING: Creating new log file!  //")
            print("///////////////////////////////////////")
        logfile.write(logstr + "\n")
        print(f"Saved to log file ({file_path}).")