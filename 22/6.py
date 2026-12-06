from aoc_input import read_input

input = read_input(__file__)


def alldifferent(arr: list[str]):
    return len(set(arr)) == 14


arr = []
for i in range(len(input)):
    if len(arr) == 14:
        arr.pop(0)
    arr.append(input[i])
    if alldifferent(arr):
        print(arr)
        print(i + 1)
        break
