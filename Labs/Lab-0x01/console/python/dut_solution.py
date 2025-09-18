import serial
from serial.tools import list_ports
import time
import enum
import dut

class DuT_Solution(dut.DuT):
	CMD_TRIGGER 								= b'T'
	CMD_COMPUTE_SUM 							= b'S'
	CMD_PING									= b'P'
	CMD_RESET_COUNTER 							= b'X'
	
	"""
	Looks for a matching serial port and opens the Device under test, accordingly.
	"""
	def __init__(self):
		super().__init__()

	"""
	Simply asserts the trigger for a short period of time.
	"""
	def trigger(self):
		self.clear_buffers()
		self.ser.write(self.CMD_TRIGGER)

	"""
	Triggers Sum-Computation on DuT.
	"""
	def compute_sum(self):
		self.clear_buffers()
		self.ser.write(self.CMD_COMPUTE_SUM)
		response = self.ser.read(4)
		return response

	"""
	Resets the invalid authorization requests counter.
	"""
	def reset_counter(self):
		self.clear_buffers()
		self.ser.write(self.CMD_RESET_COUNTER)

	"""
	Pings the DuT to check, if it is still available.
	"""
	def ping(self):
		self.clear_buffers()
		self.ser.write(self.CMD_PING)
		pong = self.ser.readline()
		return pong.decode('ASCII').replace('\r\n', '') == "PONG"
