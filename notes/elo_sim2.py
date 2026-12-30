import random
random.seed(11)
# bracket = DECLARED only; skill = true strength, deliberately mismatched
decks = [  # (name, declared bracket, true skill)
 ("Krenko (B2, great pilot)", 2, 3.4),
 ("Talrand (B2, solid)",      2, 1.6),
 ("Izoni (B2, weak)",         2, -0.8),
 ("Najeela (B5 cEDH, bad)",   5, -1.5),
 ("Krark (B5 cEDH, ok)",      5, 0.4),
 ("Atraxa (B3, solid)",       3, 1.8),
 ("Yuriko (B3, weak)",        3, -1.0),
 ("Tayam (B1, sneaky good)",  1, 2.5),
]
elo = {d[0]: 1000 for d in decks}
skill = {d[0]: d[2] for d in decks}
bracket = {d[0]: d[1] for d in decks}
K = 32
def taper(n): return {1:0.55,2:0.7,3:0.85,4:1.0,5:0.85,6:0.7}.get(n,0.55)
def expected(a,b): return 1/(1+10**((b-a)/400))
def play_pod(order):
    k = K*taper(len(order))
    for i,w in enumerate(order):
        for l in order[i+1:]:
            ew, el = expected(elo[w], elo[l]), expected(elo[l], elo[w])
            elo[w] += k*(1-ew); elo[l] += k*(0-el)
g=0
for rnd in range(30):
    pool = [d[0] for d in decks]; random.shuffle(pool)
    while len(pool) >= 3:
        n = 4 if len(pool)>=4 else len(pool)
        pod = pool[:n]; pool = pool[n:]
        order = sorted(pod, key=lambda d: -(skill[d] + random.gauss(0,1.1)))
        play_pod(order); g+=1
print(f"after 30 rounds ({g} pods), ALL decks started at 1000:\n")
print(f"{'deck':26}{'declared':>9}{'true skill':>12}{'final ELO':>11}")
for d in sorted(decks, key=lambda d: -elo[d[0]]):
    print(f"{d[0]:26}{('B'+str(d[1])):>9}{d[2]:>+12.1f}{elo[d[0]]:>11.0f}")
