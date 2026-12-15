"""Validate a directory of v1 gameplay definitions before packaging."""
import argparse
import json
import math
import re
from pathlib import Path

EXAMPLE = Path(__file__).parent / 'fixtures/catalog'
EVENTS = {'tee_off', 'rolling_tick', 'collision', 'ball_stopped', 'zone_entered',
          'holed', 'challenge_completed', 'hole_completed', 'activate'}
CONDITIONS = {'rolling', 'in_target_zone', 'banked_this_shot', 'first_shot'}
KINDS = {'item', 'character', 'ability', 'enemy', 'boss', 'challenge', 'upgrade', 'event'}
RARITIES = {'common', 'uncommon', 'rare'}
KEY = re.compile(r'[a-z][a-z0-9_]*')
ID = re.compile(r'[a-z][a-z0-9_]*\.[a-z][a-z0-9_]*')


def check(condition, message):
    if not condition:
        raise ValueError(message)


def unique_object(pairs):
    result = {}
    for key, value in pairs:
        check(key not in result, f'duplicate JSON field {key}')
        result[key] = value
    return result


def load(path):
    return json.loads(path.read_text(encoding='utf-8'), object_pairs_hook=unique_object)


def fields(obj, names):
    check(isinstance(obj, dict) and set(obj) == (names if isinstance(names, set) else set(names.split())), f'expected fields {names}')


def keys(value, pattern=KEY):
    check(isinstance(value, list) and all(isinstance(k, str) and pattern.fullmatch(k) for k in value),
          'expected a list of identifiers')
    check(len(set(value)) == len(value), 'repeated identifier')
    return set(value)


def validate_rule(rule):
    fields(rule, 'on all none limit_per_hole effects')
    check(rule['on'] in EVENTS, 'unknown trigger')
    positive, negative = keys(rule['all']), keys(rule['none'])
    check((positive | negative) <= CONDITIONS and not (positive & negative), 'incompatible conditions')
    limit = rule['limit_per_hole']
    check(type(limit) is int and 1 <= limit <= 16, 'invalid per-hole limit')
    effects = rule['effects']
    check(isinstance(effects, list) and 1 <= len(effects) <= 4, 'expected 1–4 effects')
    for effect in effects:
        fields(effect, 'op value')
        op, value = effect['op'], effect['value']
        if op in ('add_coins', 'restore_strokes'):
            check(type(value) is int and 1 <= value <= (10 if op == 'add_coins' else 3), 'invalid reward')
            check(rule['on'] != 'rolling_tick', 'reward on every physics tick')
        elif op == 'scale_speed':
            check(type(value) in (float, int) and math.isfinite(value) and 0 < value < 1, 'invalid speed ratio')
            check('rolling' in positive or rule['on'] == 'rolling_tick', 'speed effect requires rolling ball')
        else:
            raise ValueError(f'unknown effect {op}')


def validate(root=EXAMPLE):
    definitions = {}
    for path in sorted((root / 'defs').glob('*.json')):
        try:
            entry = load(path)
            fields(entry, 'schema id name tags rarity requires rules')
            check(type(entry['schema']) is int and entry['schema'] == 1, 'unsupported schema')
            ident = entry['id']
            check(isinstance(ident, str) and ID.fullmatch(ident) and ident.split('.')[0] in KINDS, 'invalid id')
            check(ident not in definitions and entry['name'] == ident + '.name', 'duplicate id or invalid name key')
            keys(entry['tags'])
            check(entry['rarity'] in RARITIES, 'unknown rarity')
            keys(entry['requires'], ID)
            check(isinstance(entry['rules'], list) and len(entry['rules']) <= 8, 'expected at most 8 rules')
            for rule in entry['rules']:
                validate_rule(rule)
            definitions[ident] = entry
        except (TypeError, ValueError) as error:
            raise ValueError(f'{path.name}: {error}') from error
    check(definitions, 'empty catalog')
    visited = set()

    def visit(ident, path):
        check(ident in definitions, f'missing dependency {ident}')
        check(ident not in path, f'dependency cycle at {ident}')
        if ident not in visited:
            for dep in definitions[ident]['requires']:
                visit(dep, path | {ident})
            visited.add(ident)

    for ident in definitions:
        visit(ident, set())
    for language in ('de', 'en'):
        locale = load(root / 'locale' / (language + '.json'))
        check(isinstance(locale, dict), 'invalid string table')
        for entry in definitions.values():
            value = locale.get(entry['name'])
            check(isinstance(value, str) and value.strip(), f'{language}: missing {entry["name"]}')
    return definitions



def validate_builds(catalog, stock):
    fields = {'schema', 'version', 'definitions'}
    check(isinstance(catalog, dict) and set(catalog) == fields and
          type(catalog['schema']) is int and catalog['schema'] == 2 and
          type(catalog['version']) is int and catalog['version'] > 0, 'invalid build schema')
    entries = catalog['definitions']
    check(isinstance(entries, list) and entries, 'empty build catalog')
    bounds = {'multiply_drag': (0.45, 3), 'multiply_capture': (1, 1.4),
              'add_wall': (0, 0.99), 'set_wall': (0, 0.99),
              'set_brake': (0.01, 1), 'show_bank': (1, 1)}
    ids, grants = set(), set()
    for entry in entries:
        check(isinstance(entry, dict) and set(entry) == {'id', 'kind', 'rarity', 'en', 'rules'},
              'invalid build definition')
        key = entry['id']
        check(isinstance(key, str) and KEY.fullmatch(key) and key in stock and key not in ids,
              'unknown or duplicate build ID')
        ids.add(key)
        check(entry['kind'] in ('upgrade', 'item') and isinstance(entry['en'], str) and
              entry['en'].strip() and isinstance(entry['rarity'], str) and
              entry['rarity'] in RARITIES | {'legendary'}, 'invalid build metadata')
        rules = entry['rules']
        check(isinstance(rules, list) and 1 <= len(rules) <= 8, 'invalid build rules')
        amount = stock[key][3]
        for rule in rules:
            check(isinstance(rule, dict), 'invalid build rule')
            if rule.get('on') == 'equip':
                check(set(rule) == {'on', 'op'} and isinstance(rule['op'], str) and
                      rule['op'] in bounds, 'unknown equipment operation')
                low, high = bounds[rule['op']]
                check(low <= amount <= high, 'invalid modifier')
            else:
                event = rule.get('on')
                check(event in ('budget_empty', 'contract_completed') and
                      rule == {'on': event, 'op': 'grant_stroke',
                               'once': 'rescue' if event == 'budget_empty' else 'bonus'} and
                      event not in grants and amount == 1, 'invalid one-shot reward')
                grants.add(event)
    check(ids == set(stock) - {'stroke'}, 'incomplete build catalog')


def validate_trial(data, stock):
    check(isinstance(data, dict) and set(data) == {'seed', 'gear', 'first', 'halt', 'items',
          'abilities', 'offers'} and data['seed'] == 17, 'invalid comparison run')
    check(set(data['gear']) == {'pilot', 'brake_glove', 'rebound_ball'}, 'invalid starters')
    ops = {
        'ruler': ('preview', 'measure', 0.5), 'sand': ('slow', 'multiply_drag', 1.6),
        'fender': ('second_bank', 'add_speed', 12), 'boiler': ('launch', 'add_speed', 8),
        'chain': ('brake', 'scale_speed', 0.85), 'scrap': ('bank_cup', 'coins', 1)
    }
    check(set(data['items']) == set(ops), 'invalid trial items')
    for name, (event, op, amount) in ops.items():
        entry = data['items'][name]
        params = {'threshold': {'sand': 16, 'boiler': 0.8}[name]} if name in ('sand', 'boiler') else {}
        check(isinstance(entry, dict) and entry.get('name') and entry.get('text') and
              entry == dict(name=entry['name'], text=entry['text'], on=event, op=op,
                            amount=amount, **params), 'invalid trial rule')
    abilities = {
        'ability.brake': dict(op='brake', factor=0.27),
        'ability.anchor': dict(op='anchor', ticks=78, factor=3),
        'ability.rudder': dict(op='turn', degrees=12, factor=0.9),
        'ability.buoy': dict(op='buoy', radius=4, factor=0.55)
    }
    check(set(data['abilities']) == set(abilities), 'missing ability')
    for name, params in abilities.items():
        entry = data['abilities'][name]
        check(isinstance(entry, dict) and entry.get('name') and entry.get('text') and
              entry == dict(name=entry['name'], text=entry['text'], **params), 'invalid ability')
    check(data['first'] == ['sand', 'fender', 'boiler'] and
          data['halt'] == ['ruler', 'chain', 'scrap', 'compass'], 'invalid early offers')
    check(set(data['offers']) == {'SHOP', 'CHEST', 'REWARD'}, 'invalid rooms')
    for room, ids in data['offers'].items():
        check(isinstance(ids, list) and len(ids) == len(set(ids)) and len(ids) >= 3 and
              set(ids) <= set(stock) - {'stroke', 'hardened', 'precision'} and
              (room == 'SHOP' or 'cash' not in ids), 'invalid trial pool')


def point(p):
    check(isinstance(p, list) and len(p) == 2 and
          all(type(x) in (int, float) and 0 <= x <= limit
              for x, limit in zip(p, (148, 64))), 'invalid position')


def validate_plan(plan, courses):
    fields(plan, {'revision', 'start', 'strokes', 'nodes'})
    check(type(plan['revision']) is int and plan['revision'] > 0, 'invalid revision')
    nodes = plan['nodes']
    current = plan['start']
    visited, rolls = set(), set()
    while True:
        check(current in nodes and current not in visited and KEY.fullmatch(current), 'invalid run link')
        visited.add(current)
        node = nodes[current]
        kind = node['type']
        check(kind in ('course', 'reward', 'shop', 'finish'), 'unimplemented encounter')
        check(len(visited) > 1 or kind == 'course', 'must start on a course')
        common = {'type', 'area'} if 'area' in node else {'type'}
        if 'area' in node:
            check(KEY.fullmatch(node['area']), 'invalid area')
        if kind == 'finish':
            fields(node, common)
            break
        if kind == 'course':
            fields(node, common | {'course', 'next'})
            check(node['course'] in courses, 'unknown course')
        else:
            fields(node, common | {'roll', 'next'})
            check(type(node['roll']) is int and node['roll'] not in rolls, 'invalid offer seed')
            rolls.add(node['roll'])
        current = node['next']
    check(visited == set(nodes) and len(rolls) + plan["strokes"] <= 22, 'unreachable nodes or replay budget exceeded')


def validate_foundation(root):
    base = root / 'foundation'
    read = lambda name: load(base / (name + '.json'))
    text = load(root.parent / 'locales/de.json')
    for script in (Path(__file__).resolve().parents[1] / "app").rglob("*.gd"):
        for key in re.findall(r'Catalog.text\("([a-z_.]+)"', script.read_text()):
            check(key in text, 'unknown UI text ' + key)
    for locale in (root.parent / 'locales').glob('*.json'):
        for key, value in load(locale).items():
            check(key in text and isinstance(value, str) and value, 'missing text')
            check(sorted(re.findall(r'{\w+}|%[ds%]', value)) == sorted(re.findall(r'{\w+}|%[ds%]', text[key])), 'wrong placeholders')
    plan, courses = read('runs'), read('courses')
    validate_plan(plan, courses)
    data = read('economy')
    fields(data, set('ticks speed_cap blast kick shop_price cup_coins stop_drag upgrade_price sell_price rare_chance rare_per_luck rarities'.split()))
    check(len(courses) > 0 and read('balls') and read('abilities'), 'empty catalog')
    check(data['rarities'] == ['common', 'rare'], 'unknown rarity')
    data.update(balls=read('balls'), skills=read('abilities'), items=read('items'),
                stats=read('stats'), strokes=plan['strokes'], courses=list(courses.values()))
    prices = {'shop_price', 'sell_price', 'upgrade_price'}
    allowed = {
        'balls': {'trait', 'start', 'mods', 'hint'},
        'skills': {'cost', 'handler', 'unit', 'values', 'hint'},
        'items': {'rarity', 'last_shop', 'mods', 'special', 'unit', 'values', 'hint'},
        'stats': {'min', 'max', 'base', 'group', 'hint', 'unit'},
        'courses': {'tee', 'cup', 'objects', 'hint'},
    }
    for group, keys in allowed.items():
        entries = courses if group == 'courses' else data[group]
        for key, entry in entries.items():
            extra = set() if group in ('stats', 'courses') else prices | {'icon'}
            check(KEY.fullmatch(key) and set(entry) <= keys | extra | {'name'}, 'unregistered field ' + key)
            if group in ('courses','balls','skills','stats'):
                check('hint' in entry, 'missing hint')
            check(entry['name'] in text and ('hint' not in entry or entry['hint'] in text), 'missing translation ' + key)
            if 'icon' in entry:
                icon = entry['icon']
                check(re.fullmatch(r'assets/[a-z0-9_/]+\.(svg|png)', icon) and
                      (root.parent / icon).is_file(), 'unknown icon')
            for field in prices & set(entry):
                check(type(entry[field]) is int and entry[field] > 0, 'invalid price')
            if group == 'balls':
                check(entry['trait'] in {'bank','break','stop','float','plain'}, 'unknown trait')
            elif group == 'skills':
                check(entry['handler'] in {'brake','boost','magnet','jump','core','steer'}, 'unknown handler')
                if entry['handler'] == 'brake':
                    check(entry['values'][-1] < 100, 'invalid brake')
            elif group == 'items':
                check(entry['rarity'] in data['rarities'] and type(entry.get('last_shop', True)) is bool, 'invalid rarity')
                check('special' not in entry or (key == 'scrap' and entry['special'] == 'salvage'), 'unknown effect')
                entry['rare'] = entry['rarity'] == 'rare'
            elif group == 'courses':
                point(entry['tee'])
                point(entry['cup'])
    validate_chain(data, foundation=True)


def validate_chain(data, foundation=False):
    balls, skills, stats = data["balls"], data["skills"], data["stats"]
    check(foundation or set(balls) == {"plain","bank","stop","break","float","magnetic"} and
          set(skills) == {"boost","brake","core","magnet","steer","jump"}, "unknown chain equipment")
    required = {"capacity","start","gain","luck","power","radius","guide","bonus","discount","rescues"}
    check(required <= set(stats) if foundation else required == set(stats), "unknown statistic")
    for field in ("ticks","strokes","speed_cap","shop_price","cup_coins","blast","kick",
                  "upgrade_price","sell_price","rare_per_luck"):
        check(type(data[field]) is int and data[field]>0, "invalid "+field)
    for stat in stats.values():
        check(all(type(stat[k]) is int for k in ("min","max","base","group")) and
              0 <= stat["min"] <= stat["base"] <= stat["max"] and stat["group"] in range(4)
              and stat["hint"] and stat["name"] and isinstance(stat["unit"],str), "invalid stat")
    check(stats["start"]["base"]<=stats["capacity"]["base"] and data["ticks"]<=2400
          and stats["power"]["max"]<=data["speed_cap"] and data["stop_drag"]>1
          and 0<=data["rare_chance"]<=100 and data["strokes"]<=12, "chain limits")
    ids = set()
    for key, item in [*balls.items(), *skills.items(), *data["items"].items()]:
        check(KEY.fullmatch(key) and key not in ids and key!="skip" and item["name"]
              and not {"on","op","gain","limit"}.intersection(item), "invalid equipment")
        ids.add(key)
        for stat, amount in item.get("mods",{}).items():
            check(stat in stats and type(amount) is int and amount>0, "invalid modifier")
        if key in balls:
            check(item["start"] in skills, "unknown ability")
        elif key in skills:
            check(type(item["cost"]) is int and 1<=item["cost"]<=stats["capacity"]["base"], "ability cost")
        else:
            check(type(item["rare"]) is bool and (item.get("mods") or
                  (key=="scrap" and item.get("special")=="salvage")), "invalid effect")
        if key in skills or "special" in item:
            values = item["values"]
            check(len(values)==3 and 0<values[0]<values[1]<values[2] and
                  values[2]<=100 and item["unit"], "invalid upgrade")
    check(all(stats[k]["min"]>0 for k in ("capacity","gain","power","radius","guide"))
          and stats["discount"]["max"]<=100 and skills["brake"]["values"][-1]<100,
          "unplayable stat bounds")
    for course in data["courses"]:
        check(len(course["objects"])<=16, "world chain too long")
        gates = {o[0] for o in course["objects"] if o[1]=="gate"}
        seen = set()
        for key,kind,*args in course["objects"]:
            check(KEY.fullmatch(key) and key not in seen and not key.startswith("edge"), "duplicate or invalid id")
            seen.add(key)
            if kind=="orb" and len(args)==4:
                check(any(o[:2]==[args[-1],"crate"] for o in course["objects"]), "unknown crate")
            if kind=="switch" or (kind=="precision" and len(args)==4):
                check(args[-1] in gates, "unknown gate")
            check(len(args) in {"water":[3],"precision":[3,4],"coin":[3],"orb":[3,4],"barrel":[3],"bank":[4],"bumper":[4],
                                "switch":[4],"gate":[4],"crate":[4]}.get(kind,[]),
                  "invalid object")
            check(0<=args[0]<=148 and 0<=args[1]<=64, "object outside course")
            if kind in ("bank","gate","crate"):
                check(0<=args[2]<=148 and 0<=args[3]<=64, "invalid end point")
            else:
                check(args[2]>0, "invalid radius")


def validate_harbor(root):
    """Only registered run operations and fixed exit IDs can enter a player build."""
    courses = load(root / 'courses.json')
    exits = {'green': {'stop'}, 'quay': {'shop', 'chest'}, 'yard': {'fund'},
             'lagoon': {'fund'}, 'lock': {'exit'}}
    check(set(courses) == set(exits), 'unknown course')

    for ident, course in courses.items():
        check(set(course['cups']) == exits[ident], 'unknown exit')
        point(course['tee'])
        for target in course['cups'].values():
            point(target)
        variants = course.get('variants', [])
        if ident in ('yard', 'lagoon'):
            check(len(variants) == 2 and variants[0] != variants[1], 'missing layout')
            x, y, w, h = course['zone']
            point([x, y])
            point([x+w, y+h])
            check(min(w, h) > 0, 'invalid landing zone')
        for group in [course['rails'], *variants, [course['plate']] if ident == 'lock' else []]:
            for segment in group:
                point(segment[:2])
                point(segment[2:])
                check(segment[:2] != segment[2:], 'empty segment')
    boss = courses['lock']
    check(0 < boss['speed'] <= 148 and 1 <= boss['mass'] <= 2 and
          len(boss['launch']) == 2, 'invalid boss')
    for origin in boss['launch']:
        point(origin)
    economy = load(root / 'economy.json')
    ids = {'cork', 'net', 'brass', 'cash', 'ring', 'compass', 'precision', 'hardened', 'stroke'}
    check(ids <= set(economy['stock']), 'missing classic stock')
    for name, text, price, amount in economy['stock'].values():
        check(name and text and type(price) is int and 0 < price <= 9 and
              type(amount) in (int, float) and 0 < amount <= 2, 'invalid item')
    check(0 < economy['start'] <= economy['cap'] <= 24 and economy['coins'] >= 0, 'invalid budget')
    validate_chain(load(root / "chain.json"))
    validate_foundation(root)
    validate_builds(load(root / 'builds.json'), economy['stock'])
    validate_trial(load(root / "trial.json"), economy["stock"])
    jobs = load(root / 'contracts/hafengruen.json')['offers']
    check([job['id'] for job in jobs] == ['zone.coins', 'zone.stroke'], 'invalid contracts')
    for job in [*jobs, economy['master']]:
        check(job['reward'] in ('coins', 'strokes') and type(job['amount']) is int and
              0 < job['amount'] <= 9, 'invalid reward')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('root', nargs='?', type=Path, default=EXAMPLE)
    try:
        validate_harbor(Path(__file__).resolve().parents[1] / 'content')
        print(f'Validated {len(validate(parser.parse_args().root))} content definitions')
    except (OSError, ValueError, KeyError, TypeError, IndexError) as error:
        parser.exit(1, str(error) + '\n')
