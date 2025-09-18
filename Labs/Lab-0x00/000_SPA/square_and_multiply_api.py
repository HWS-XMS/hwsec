import serial
from serial.tools import list_ports
import time
import enum

class UartCommand(enum.Enum):
    UART_CMD_PERFORM_MODULAR_EXPONENTIATION = b'0'
    UART_CMD_GET_KEY_SIZE         			= b'1'

class SquareAndMultiplyAPI(object):
    PRODUCT_ID                              = 0x0043
    VENDOR_ID                               = 0x2341

    def __init__(self) -> 'SquareAndMultiplyAPI':
        self.__port = None
        ports       = list_ports.comports()
        for port in ports:
            if port.vid == self.VENDOR_ID and port.pid == self.PRODUCT_ID:
                self.__port = port.device
                break
        assert self.__port is not None, "DuT not found! Maybe:\n1)DuT not connect via USB or \n2)UDEV not set up!\n3)..."
        self.__ser      = serial.Serial(self.__port, baudrate=115_200, timeout=1)
        print("Initializing DuT...")
        time.sleep(2)
        self.keysize = self.get_keysize()
        assert (self.keysize != b'') and (self.keysize > 0)
        print("All good!")

    def get_keysize(self) -> int:
        self.__ser.write(UartCommand.UART_CMD_GET_KEY_SIZE.value)
        return int.from_bytes(self.__ser.read(2), 'little')

    def modexp(self):
        self.__ser.write(UartCommand.UART_CMD_PERFORM_MODULAR_EXPONENTIATION.value)