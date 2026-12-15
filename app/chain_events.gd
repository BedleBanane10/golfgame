extends RefCounted
# Stable tuple layout for rule 5/6 traces and Foundation.
enum { SHOT, TICK, SEQUENCE, KIND, SOURCE, POSITION, VALUE }

static func record(events,shot,tick,kind,id,pos,value):
	events.append([shot,tick,events.size(),kind,id,pos,value])
