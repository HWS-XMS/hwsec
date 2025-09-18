import serial
from serial.tools import list_ports
import time
import enum

class UartCommand(enum.Enum):
    UART_CMD_SET_STATE  = b'0'
    UART_CMD_GET_STATE  = b'1'
    UART_CMD_ENCRYPT    = b'2'

class EncipherAPI(object):
    PRODUCT_ID                              = 0x0043
    VENDOR_ID                               = 0x2341
    STATE_LEN                               = 0x10

    def __init__(self):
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
        initial_state = self.get_state()
        assert len(initial_state) == 16
        assert all(byte == 0 for byte in initial_state)
        print("All good!")
        
    def set_state(self, state: bytes) -> None:
        assert len(state) == 16, "State should be a bytes object of length 16"
        self.__ser.write(UartCommand.UART_CMD_SET_STATE.value)
        self.__ser.write(state)
        
    def get_state(self) -> bytes:
        self.__ser.write(UartCommand.UART_CMD_GET_STATE.value)
        return self.__ser.read(self.STATE_LEN)

    def encrypt(self):
        self.__ser.write(UartCommand.UART_CMD_ENCRYPT.value)
