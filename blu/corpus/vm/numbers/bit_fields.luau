-- The errors for the bits that `extract` and `replace` ask for.
print(pcall(bit32.extract, 0, -1))
print(pcall(bit32.extract, 0, 0, 0))
print(pcall(bit32.extract, 0, 32))
print(pcall(bit32.extract, 0, 31, 2))
print(pcall(bit32.replace, 0, 1, -1))
print(pcall(bit32.replace, 0, 1, 0, -2))
print(pcall(bit32.replace, 0, 1, 2^31 - 1))
print(pcall(bit32.extract, 0, -1, 0))
