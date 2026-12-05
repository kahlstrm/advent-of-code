from aoc_input import read_input

total = 0
lines = read_input(__file__).splitlines()
for line in lines:
    max_reds = 0
    max_greens = 0
    max_blues = 0
    line = line.strip()
    if line == "":
        continue
    id, rounds = line.removeprefix("Game ").split(":")
    game_good = True
    id = int(id)
    for throw in rounds.split(";"):
        reds = 0
        greens = 0
        blues = 0
        for blob in throw.split(","):
            amount, color = blob.split()
            amount = int(amount)
            if color == "red":
                reds += amount
                if reds > max_reds:
                    max_reds = reds
            elif color == "green":
                greens += amount
                if greens > max_greens:
                    max_greens = greens
            elif color == "blue":
                blues += amount
                if blues > max_blues:
                    max_blues = blues
            else:
                raise Exception("wtf bro")
    total += max_blues * max_greens * max_reds
print(total)
