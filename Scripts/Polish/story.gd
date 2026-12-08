extends RefCounted
## Glavna zgodba igre (za srednješolce): Matko je pripravnik Vesoljske akademije Orion.
## Da dobi licenco vesoljskega pilota, mora na vsakem planetu opraviti en preizkus.
## Inštruktorica Vega ga na postaji pošlje na naslednji preizkus.
##
## Nov planet v zgodbi: v GameState.PLANETS mu dodaj "brief" (ena poved, zakaj
## pilot to znanje potrebuje). Vse ostalo (število preizkusov, imena) se izračuna samo.

const ACADEMY := "Vesoljska akademija Orion"
const STATION := "Postaja Orion"
const MENTOR := "Vega"
const LICENCE := "Licenca vesoljskega pilota"
const GATE := "A1"


## Besedilo ob prihodu na postajo (prvi obisk = uvod v zgodbo).
static func station_lines() -> Array[String]:
	var total := GameState.PLANET_ORDER.size()
	var done := GameState.completed_planets.size()
	var next := GameState.next_planet()
	var lines: Array[String] = []

	if done == 0:
		lines.append("Vega: Dobrodošel na postaji Orion, pripravnik. Sem Vega, tvoja inštruktorica.")
		lines.append("Vega: Da dobiš licenco vesoljskega pilota, moraš opraviti %s na različnih planetih." % _count(total))
		lines.append("Vega: Na vsakem planetu boš z znanjem matematike in fizike rešil prave naloge. Brez tega znanja ladje ne moreš varno voditi.")
		lines.append("Matko: Razumem. Kje začnem?")
	else:
		var last: String = GameState.completed_planets[done - 1]
		lines.append("Vega: Preizkus opravljen: %s. Dobro delo, Matko!" % GameState.planet_name(last))
		lines.append("Vega: Opravljenih preizkusov: %d od %d." % [done, total])

	if next != "":
		var brief := _brief(next)
		var first := "Prvi" if done == 0 else "Naslednji"
		lines.append("Vega: %s preizkus: %s. %s" % [first, GameState.planet_name(next), brief])
		lines.append("Vega: Ladja te čaka pri vratih %s. Srečno!" % GATE)
	return lines


## "1 preizkus", "2 preizkusa", "3 preizkuse", "5 preizkusov" (slovenska dvojina in množina)
static func _count(n: int) -> String:
	var tail := n % 100
	if tail == 1:
		return "%d preizkus" % n
	if tail == 2:
		return "%d preizkusa" % n
	if tail == 3 or tail == 4:
		return "%d preizkuse" % n
	return "%d preizkusov" % n


static func _brief(id: String) -> String:
	var data: Dictionary = GameState.PLANETS.get(id, {})
	return String(data.get("brief", "")).strip_edges()


# ---------- konec igre ----------

const ENDING_TITLE := "Licenca pridobljena!"

static func ending_text() -> String:
	return "Matko je opravil vse preizkuse Vesoljske akademije Orion in postal vesoljski pilot. Brez tvojega znanja mu ne bi uspelo!"
