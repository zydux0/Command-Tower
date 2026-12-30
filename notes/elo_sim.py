import random
random.seed(7)
# decks: (name, bracket, seed elo)
decks = {
 "Krenko-B2": (2, 950), "Talrand-B2": (2, 950), "Izoni-B2": (2, 950),
 "Najeela-B4": (4, 1150), "Krark-B4": (4, 1150),
 "Atraxa-B3": (3, 1050), "Yuriko-B3": (3, 1050),
 "Tayam-B1": (1, 850),
}
elo = {d: v[1] for d, v in decks.items()}
K = 32
def taper(n): return {1:0.55,2:0.7,3:0.85,4:1.0,5:0.85,6:0.7}.get(n,0.55)
def expected(a,b): return 1/(1+10**((b-a)/400))
def play_pod(names, order):
    # order = placements best->worst; pairwise: better placement beats worse
    k = K*taper(len(names))
    for i,w in enumerate(order):
        for l in order[i+1:]:
            ew, el = expected(elo[w], elo[l]), expected(elo[l], elo[w])
            elo[w] += k*(1-ew); elo[l] += k*(0-el)
history = {d: [] for d in decks}
for rnd in range(30):
    pool = list(decks); random.shuffle(pool)
    while len(pool) >= 3:
        n = 4 if len(pool)>=4 else len(pool)
        pod = pool[:n]; pool = pool[n:]
        # strength ~ bracket + noise (higher bracket wins more)
        scores = {d: decks[d][0] + random.gauss(0,1.1) for d in pod}
        order = sorted(pod, key=lambda d: -scores[d])
        for i,d in enumerate(order): history[d].append(i+1)
        play_pod(pod, order)
start = {d: v[1] for d,v in decks.items()}
print(f"{'deck':12}{'seed':>6}{'final':>7}  {'delta':>6}  avg place (of pod)")
for d in sorted(decks, key=lambda d: -elo[d]):
    avg = sum(history[d])/len(history[d])
    print(f"{d:12}{start[d]:>6}{elo[d]:>7.0f}  {elo[d]-start[d]:>+6.0f}  {avg:.2f} ({len(history[d])} games)")
# damping demo: same upset, 4p vs 2p
for n in (4,2):
    e = {"A":1000,"B":1150}
    k=K*taper(n)
    # B (strong) loses to A
    ea, eb = expected(e["A"],e["B"]), expected(e["B"],e["A"])
    da, db = k*(1-ea), k*(0-eb)
    print(f"pod size {n}: underdog beats favorite -> underdog {da:+.1f}, favorite {db:+.1f}")
