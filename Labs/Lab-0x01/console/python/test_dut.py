#! /usr/bin/env python3
import dut_solution
dev = dut_solution.DuT_Solution()
sum_result = int.from_bytes(dev.compute_sum(), 'big')
print("TEST PASSED" if sum_result == 499500 and dev.ping() else f"TEST FAILED ({sum_result})")
