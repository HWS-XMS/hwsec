#! /usr/bin/env python3
import pickle
from matplotlib import pyplot as plt
import sys
import dut

results = None
with open("sums.pckl", 'rb') as f:
	results = pickle.load(f)

#results = list(filter(lambda r : r[0]<1000 and r[1]<40, results))
print(len(results))
ok = ([], [])
fault = ([], [])
crash = ([], [])
for result in results:
	sum = int.from_bytes(result[2], 'big')
	if sum == 499500:
		ok[0].append(result[0])
		ok[1].append(result[1])
	elif result[2] == b'':
		crash[0].append(result[0])
		crash[1].append(result[1])
	else:
		fault[0].append(result[0])
		fault[1].append(result[1])

plt.scatter(ok[0], 		ok[1], 		color=(0,1,0), label="OK")
plt.scatter(fault[0], 	fault[1], 	color=(0,0,1), label="FAULT")
plt.scatter(crash[0], 	crash[1], 	color=(1,0,0), label="CRASH")
plt.legend()
plt.show()
exit()

# ~55  uS for 0
# ~120 uS for 1024
results = None
with open("exploitation.pckl", 'rb') as f:
	results = pickle.load(f)
for result in results:
	color = None
	if result[2] == dut.User.USER_NO_PRIVILEDGES:
		color = (0, 1, 0)
	elif result[2] == dut.User.USER_INVALID:
		color = (0, 0, 1)
	else:
		color = (1, 0, 0)
	plt.scatter(result[0], result[1], color=color)
plt.show()
