import collections, sys

times = collections.defaultdict(list)
state = {}
for line in open(sys.argv[1]):
    tree, _, row = line.strip().partition(' ')
    part = row.split('|')
    if part[0] == 'P' and len(part) > 3:
        key = (part[1], '__prepare')
        value, status = part[3], 'ok'
    elif part[0] == 'R' and len(part) > 6:
        key = (part[1], part[2])
        value, status = part[6], part[5] + ('' if part[5] == 'ok' else ' ' + part[-1][:60])
    else:
        continue
    state[(key, tree)] = status
    try:
        times[(key, tree)].append(float(value))
    except ValueError:
        pass

keys = []
for (key, tree) in state:
    if key not in keys:
        keys.append(key)
for mode in ('interp', 'cppia', 'jit'):
    ratios = []
    print('== ' + mode)
    for key in keys:
        if key[0] != mode:
            continue
        a, b = times.get((key, 'main')), times.get((key, 'this'))
        if a and b:
            a, b = min(a), min(b)
            ratio = b / a if a else 0
            if key[1] != '__prepare':
                ratios.append(ratio)
            print('%-22s %9.2f %9.2f  x%.2f%s' % (key[1], a, b, ratio, '   <<<' if ratio > 1.25 else ''))
        else:
            print('%-22s main: %s, this: %s' % (key[1], state.get((key, 'main')), state.get((key, 'this'))))
    if ratios:
        product = 1.0
        for r in ratios:
            product *= r or 1
        print('%-22s x%.2f' % ('all together', product ** (1.0 / len(ratios))))
