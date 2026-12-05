from aoc_input import read_input

total = 0
lines = read_input(__file__).splitlines()
size = len(lines)
lines = [(line, 1) for line in lines]
i = 0
while i < len(lines):
    line, count = lines[i]
    winning, mine = line.split("|")
    mine = mine.strip().split()
    winning = winning.split(":")[1].strip().split()
    total_matches = len([number for number in mine if number in winning])
    for j in range(i + 1, i + 1 + total_matches):
        if i >= len(lines):
            continue
        lines[j] = lines[j][0], lines[j][1] + count
    i += 1
for line in lines:
    total += line[1]
    print(line)
print(total)
