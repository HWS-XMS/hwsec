import serial
from serial.tools import list_ports
import time
import enum

class DuT(object):
	CMD_HELP									= b'H'
	CMD_WHOAMI                					= b'W'
	CMD_AUTHORIZE             					= b'A'
	CMD_READ_SECURE_MEMORY    					= b'R'
	
	VENDOR_ID 									= 0x2341
	PRODUCT_ID_I 								= 0x0043
	PRODUCT_ID_II 								= 0x0001

	def __welcome(self):
		welcome = self.ser.readall()
		try:
			print(welcome.decode('UTF-8'))
		except Exception as e:
			print("Could not decode welcome message!")

	"""
	Looks for a matching serial port and opens the Device under test, accordingly.
	"""
	def __init__(self):
		port 		= None
		device_list = list_ports.comports()
		for device in device_list:
			if device.vid is not None and device.pid is not None:
				if device.vid == self.VENDOR_ID and (device.pid == self.PRODUCT_ID_I or device.pid == self.PRODUCT_ID_II):
					port = device.device
		assert port is not None
		self.__port = port
		self.ser 	= serial.Serial(self.__port, baudrate=115_200, timeout=0.5)
		time.sleep(2)
		self.__welcome()

	def __del__(self):
		self.ser.close()

	"""
	Due to faults there may some unwanted data being transmitted.
	Solution is to clear buffers before each communication attempt.
	"""
	def clear_buffers(self):
		self.ser.reset_input_buffer()
		self.ser.reset_output_buffer()

	"""
	Due to faults there will be some unintended crashes.
	If the device is not responding accordingly, it needs to be reset.
	Whenever the Serial-Connection of the DuT is opened, it is going to reset the DuT.
	Hence we just reconnect it in order to have it in a clean state.
	"""
	def reset(self):
		self.clear_buffers()
		self.ser.dtr = False
		time.sleep(1)
		self.ser.dtr = True
		time.sleep(2)
		self.__welcome()

	"""
	Returns True, if user is authorized to access secure memory, otherwise False.
	"""
	@property
	def authorized(self) -> bool:
		try:
			self.clear_buffers()
			self.ser.write(self.CMD_WHOAMI)
			authrorization_state = self.ser.readline()
			return authrorization_state.decode("ASCII").replace('\r\n', '') == "AUTHORIZED"
		except Exception as e:
			print(e)
			return False

	"""
	Send an authorization request followed by a 32-Byte Password.
	If the password is correct, priviledges will be escalated to system user.
	"""
	def authorize(self, password: bytes):
		assert len(password) == 32
		self.clear_buffers()
		self.ser.write(self.CMD_AUTHORIZE)
		self.ser.write(password)

	"""
	Reading the secure memory is your goal.
	This is only possible, however, if property user returns User.USER_SYSTEM_PRIVILEDGES. :/
	Otherwise, calling this function will result in a total lock-down of the device.
	You have to find a way of reading the secure memory.
	"""
	def read_secure_memory(self):
		self.clear_buffers()
		self.ser.write(self.CMD_READ_SECURE_MEMORY)
		lines 	= b''
		tmp 	= self.ser.readline()
		while tmp != b'':
			lines 	= lines + tmp
			tmp 	= self.ser.readline()
		print(lines.decode("ASCII"))

	"""
	Requests the Help to be printed.
	"""
	def print_help(self):
		self.clear_buffers()
		self.ser.write(self.CMD_HELP)
		help = self.ser.readall()
		print(help.decode('ASCII'))
		print()
