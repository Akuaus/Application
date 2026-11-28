extends RefCounted
## Toute l'histoire du Sceau de Brumeval.
##
## ENTRIES : pour chaque personnage, une liste de règles testées dans l'ordre ;
##           la première dont les conditions sont remplies donne le nœud de départ.
## NODES   : nœuds de dialogue.
##   speaker, text      — qui parle, et quoi
##   choices            — liste de choix { text, next, + conditions, + effets }
##   next               — nœud suivant quand il n'y a pas de choix
##   end                — identifiant de fin, déclenchée à la fermeture du dialogue
##   + effets appliqués à l'arrivée sur le nœud
## Conditions : if, if_not (drapeaux), has, has_not (objets), eclats (nombre minimal)
## Effets     : set, unset (drapeaux), give, take (objets), objective (texte, {eclats} remplacé)

const OBJ_ECLATS := "Retrouver les trois éclats du Sceau ({eclats}/3)"

const ITEMS := {
	"lanterne": "Lanterne de Maëlle",
	"plume": "Plume, le chat de Lise",
	"eclat_forge": "Éclat du Sceau (forge)",
	"eclat_lise": "Éclat du Sceau (puits)",
	"eclat_ruines": "Éclat du Sceau (ruines)",
}

const ENTRIES := {
	"maelle": [
		{"eclats": 3, "node": "maelle_pret"},
		{"if": "intro_maelle", "node": "maelle_rappel"},
		{"node": "maelle_1"},
	],
	"tobin": [
		{"has": "eclat_forge", "node": "tobin_apres"},
		{"if_not": "intro_maelle", "node": "tobin_inconnu"},
		{"node": "tobin_1"},
	],
	"lise": [
		{"if": "chat_rendu", "node": "lise_apres"},
		{"has": "plume", "node": "lise_rendu"},
		{"node": "lise_1"},
	],
	"chat": [
		{"node": "chat_1"},
	],
	"gardien": [
		{"if": "enigme_resolue", "node": "gardien_apres"},
		{"node": "gardien_1"},
	],
	"esprit": [
		{"if": "verite", "node": "esprit_apres"},
		{"node": "esprit_1"},
	],
	"autel": [
		{"eclats": 3, "node": "autel_choix"},
		{"node": "autel_vide"},
	],
	"puits": [
		{"node": "puits_1"},
	],
	"panneau": [
		{"node": "panneau_1"},
	],
}

const NODES := {
	# --- Maëlle, l'Ancienne -------------------------------------------------
	"maelle_1": {
		"speaker": "Maëlle",
		"text": "Un voyageur... Approche, vite, avant que la brume ne t'avale.",
		"next": "maelle_2",
	},
	"maelle_2": {
		"speaker": "Maëlle",
		"text": "Brumeval était un village de lumière. Depuis que le Sceau du sanctuaire s'est fendu, la brume monte chaque nuit un peu plus.",
		"choices": [
			{"text": "Que puis-je faire ?", "next": "maelle_3"},
			{"text": "Pourquoi ne partez-vous pas ?", "next": "maelle_partir"},
		],
	},
	"maelle_partir": {
		"speaker": "Maëlle",
		"text": "Partir ? La brume ne laisse sortir personne. Ceux qui ont essayé ont tourné en rond jusqu'à l'aube... puis ne sont plus revenus.",
		"next": "maelle_3",
	},
	"maelle_3": {
		"speaker": "Maëlle",
		"text": "Le Sceau a perdu trois éclats. Tobin le forgeron en garde un, la petite Lise en a trouvé un autre, et le dernier dort dans les ruines du nord-ouest, gardé par un spectre.",
		"next": "maelle_4",
	},
	"maelle_4": {
		"speaker": "Maëlle",
		"text": "Prends ma lanterne, elle repousse un peu la brume. Rapporte les éclats au sanctuaire, au nord-est, au-delà du pont.",
		"set": "intro_maelle",
		"give": "lanterne",
		"objective": OBJ_ECLATS,
		"choices": [
			{"text": "Je les retrouverai.", "next": ""},
		],
	},
	"maelle_rappel": {
		"speaker": "Maëlle",
		"text": "Tobin à la forge, à l'est de la place. Lise près du puits. Les ruines au nord-ouest. Que la lanterne te garde.",
		"choices": [
			{"text": "Parlez-moi du Sceau.", "next": "maelle_sceau"},
			{"text": "Qu'y a-t-il près du lac ?", "next": "maelle_lac", "if_not": "verite"},
			{"text": "L'Esprit du lac m'a parlé.", "next": "maelle_verite", "if": "verite"},
			{"text": "À bientôt.", "next": ""},
		],
	},
	"maelle_sceau": {
		"speaker": "Maëlle",
		"text": "Nos ancêtres l'ont posé il y a trois siècles. On raconte qu'un gardien veille sur lui depuis ce jour... mais je ne sais plus si c'est une légende.",
		"next": "maelle_rappel",
	},
	"maelle_lac": {
		"speaker": "Maëlle",
		"text": "Le lac ? Les anciens disaient qu'il chantait autrefois. Il s'est tu le jour où l'on a posé le Sceau. Personne n'y va plus.",
		"next": "maelle_rappel",
	},
	"maelle_verite": {
		"speaker": "Maëlle",
		"text": "Des larmes... Alors nous avons vécu trois cents ans sur la tristesse d'un autre. Je ne sais pas quoi te dire, voyageur. Écoute ton cœur.",
		"next": "maelle_rappel",
	},
	"maelle_pret": {
		"speaker": "Maëlle",
		"text": "Les trois éclats ! Je les sens d'ici. Va au sanctuaire, au nord-est. Pose-les sur l'autel... et fais ce qui te semblera juste.",
		"objective": "Porter les éclats à l'autel du sanctuaire (nord-est)",
	},

	# --- Tobin, le forgeron -------------------------------------------------
	"tobin_inconnu": {
		"speaker": "Tobin",
		"text": "Hm. Pas le temps pour les étrangers. Va d'abord voir l'Ancienne, sur la place.",
	},
	"tobin_1": {
		"speaker": "Tobin",
		"text": "Maëlle t'envoie, hein ? Tu veux le caillou bleu qui cale mon enclume.",
		"choices": [
			{"text": "Le village en a besoin, Tobin.", "next": "tobin_2"},
			{"text": "Je peux te l'acheter.", "next": "tobin_argent"},
			{"text": "Lise dit que tu es un homme bon.", "next": "tobin_lise", "if": "chat_rendu"},
		],
	},
	"tobin_argent": {
		"speaker": "Tobin",
		"text": "Avec quoi ? La brume a mangé nos marchés. Garde tes pièces.",
		"next": "tobin_1",
	},
	"tobin_2": {
		"speaker": "Tobin",
		"text": "Le village... Ma femme est partie dans la brume l'hiver dernier. Tu crois qu'un caillou va me la rendre ?",
		"choices": [
			{"text": "Non. Mais il peut empêcher que d'autres disparaissent.", "next": "tobin_donne"},
			{"text": "Peut-être. Le Sceau cache sans doute des secrets.", "next": "tobin_doute"},
		],
	},
	"tobin_doute": {
		"speaker": "Tobin",
		"text": "Des secrets... Reviens quand tu auras mieux que des peut-être.",
	},
	"tobin_lise": {
		"speaker": "Tobin",
		"text": "Tu as ramené le chat de la petite ? Alors tu es de ceux qui tiennent parole.",
		"next": "tobin_donne",
	},
	"tobin_donne": {
		"speaker": "Tobin",
		"text": "Tiens. Il est froid comme la rivière en janvier. Fais-en bon usage.",
		"give": "eclat_forge",
	},
	"tobin_apres": {
		"speaker": "Tobin",
		"text": "L'enclume boite sans sa cale, mais c'est pour la bonne cause. Bonne route.",
	},

	# --- Lise et Plume ------------------------------------------------------
	"lise_1": {
		"speaker": "Lise",
		"text": "Tu as vu Plume ? Mon chat ! Il s'est enfui dans la forêt, à l'ouest, quand la brume est montée...",
		"choices": [
			{"text": "Je vais le chercher.", "next": "lise_merci"},
			{"text": "Je n'ai pas le temps.", "next": "lise_triste"},
		],
	},
	"lise_merci": {
		"speaker": "Lise",
		"text": "Merci ! Il a peur des grands arbres, il doit être caché tout au fond, au sud-ouest. Suis le sentier !",
		"set": "lise_demande",
	},
	"lise_triste": {
		"speaker": "Lise",
		"text": "Oh... d'accord.",
	},
	"lise_rendu": {
		"speaker": "Lise",
		"text": "PLUME ! Tu l'as retrouvé ! Oh, merci, merci !",
		"take": "plume",
		"set": "chat_rendu",
		"next": "lise_cadeau",
	},
	"lise_cadeau": {
		"speaker": "Lise",
		"text": "Tiens, j'ai trouvé ça au fond du seau du puits. Ça brille la nuit. Maëlle dit que c'est important.",
		"give": "eclat_lise",
	},
	"lise_apres": {
		"speaker": "Lise",
		"text": "Plume ne me quitte plus. Tu reviendras jouer avec nous quand la brume sera partie ?",
	},
	"chat_1": {
		"speaker": "Plume",
		"text": "Miaou ? Un chat gris tremble sous les racines et te fixe de ses grands yeux.",
		"choices": [
			{"text": "Viens, Plume. Lise t'attend.", "next": "chat_2"},
			{"text": "Le laisser tranquille.", "next": ""},
		],
	},
	"chat_2": {
		"speaker": "",
		"text": "Plume hésite, puis se blottit dans tes bras en ronronnant.",
		"set": "chat_trouve",
		"give": "plume",
	},

	# --- Le Gardien des ruines ----------------------------------------------
	"gardien_1": {
		"speaker": "Le Gardien",
		"text": "Qui trouble les ruines ? Je garde cet éclat depuis trois cents ans. Réponds à mon énigme, et il sera tien.",
		"next": "gardien_enigme",
	},
	"gardien_enigme": {
		"speaker": "Le Gardien",
		"text": "« Plus je grandis, moins tu vois. On me traverse sans jamais me toucher. Je nais du lac et j'y retourne. Qui suis-je ? »",
		"choices": [
			{"text": "L'ombre.", "next": "gardien_faux"},
			{"text": "La nuit.", "next": "gardien_faux"},
			{"text": "La brume.", "next": "gardien_juste"},
			{"text": "Le temps.", "next": "gardien_faux"},
		],
	},
	"gardien_faux": {
		"speaker": "Le Gardien",
		"text": "Non. Réfléchis encore, vivant.",
		"choices": [
			{"text": "Réessayer.", "next": "gardien_enigme"},
			{"text": "Je reviendrai.", "next": ""},
		],
	},
	"gardien_juste": {
		"speaker": "Le Gardien",
		"text": "La brume... Oui. Prends l'éclat.",
		"set": "enigme_resolue",
		"give": "eclat_ruines",
		"next": "gardien_las",
	},
	"gardien_las": {
		"speaker": "Le Gardien",
		"text": "Sais-tu ce que c'est, veiller trois siècles ? Le Sceau tient tant qu'une âme le porte. La mienne s'use, vivant. C'est pour cela qu'il se fend.",
		"set": "gardien_las",
		"choices": [
			{"text": "Quelqu'un pourrait-il prendre ta place ?", "next": "gardien_place"},
			{"text": "Je trouverai une solution.", "next": ""},
		],
	},
	"gardien_place": {
		"speaker": "Le Gardien",
		"text": "Quelqu'un qui le choisirait librement, devant l'autel. Mais qui voudrait d'une telle éternité ?",
	},
	"gardien_apres": {
		"speaker": "Le Gardien",
		"text": "L'autel t'attend au sanctuaire. Choisis bien, vivant.",
	},

	# --- L'Esprit de la Brume -----------------------------------------------
	"esprit_1": {
		"speaker": "L'Esprit de la Brume",
		"text": "Tu me vois... Bien peu de vivants me voient encore.",
		"choices": [
			{"text": "Qui es-tu ?", "next": "esprit_2"},
			{"text": "C'est toi qui dévores le village !", "next": "esprit_accuse"},
		],
	},
	"esprit_accuse": {
		"speaker": "L'Esprit de la Brume",
		"text": "Dévorer ? Je ne fais que pleurer. Écoute avant de juger.",
		"next": "esprit_2",
	},
	"esprit_2": {
		"speaker": "L'Esprit de la Brume",
		"text": "J'étais l'esprit du lac. Les ancêtres de Brumeval m'ont enchaîné sous le Sceau pour que leurs champs ne soient jamais inondés. La brume, ce sont mes larmes qui passent par les fissures.",
		"next": "esprit_3",
	},
	"esprit_3": {
		"speaker": "L'Esprit de la Brume",
		"text": "Restaure le Sceau, et je retournerai au silence. Brise-le, et je serai libre... mais Brumeval devra apprendre à vivre avec le lac.",
		"set": "verite",
		"choices": [
			{"text": "Je vais y réfléchir.", "next": ""},
		],
	},
	"esprit_apres": {
		"speaker": "L'Esprit de la Brume",
		"text": "Les éclats chantent quand tu passes près de moi... Le choix t'appartient.",
	},

	# --- Objets du décor ----------------------------------------------------
	"puits_1": {
		"speaker": "",
		"text": "Le vieux puits du village. Tout au fond, la brume elle-même semble briller.",
	},
	"panneau_1": {
		"speaker": "",
		"text": "« Brumeval ». Une flèche indique le nord : « Sanctuaire ». Une autre, effacée, pointe vers l'ouest : « Forêt des Murmures ».",
	},

	# --- L'autel et les fins ------------------------------------------------
	"autel_vide": {
		"speaker": "",
		"text": "Un autel de pierre fendu. Trois creux en forme d'éclat attendent d'être comblés.",
	},
	"autel_choix": {
		"speaker": "",
		"text": "Les trois éclats vibrent dans ta main. L'autel attend ta décision.",
		"choices": [
			{"text": "Restaurer le Sceau.", "next": "fin_restauration"},
			{"text": "Briser le Sceau et libérer l'Esprit.", "next": "fin_liberation", "if": "verite"},
			{"text": "Prendre la place du Gardien.", "next": "fin_veilleur", "if": "gardien_las"},
			{"text": "Pas encore.", "next": ""},
		],
	},
	"fin_restauration": {
		"speaker": "",
		"text": "Tu enfonces les éclats dans la pierre. Une lumière blanche jaillit, et la brume reflue vers le lac comme une marée.",
		"end": "restauration",
	},
	"fin_liberation": {
		"speaker": "",
		"text": "Tu frappes l'autel avec les éclats. Le Sceau vole en poussière, et un chant immense monte du lac.",
		"end": "liberation",
	},
	"fin_veilleur": {
		"speaker": "",
		"text": "Tu poses les mains sur l'autel. Le froid de trois siècles t'envahit... et, quelque part, un vieux spectre sourit enfin.",
		"end": "veilleur",
	},
}

const ENDINGS := {
	"restauration": {
		"title": "Le Sceau restauré",
		"text": "Le soleil revient sur Brumeval. Les champs reverdissent, Lise court avec Plume sur la place, et Tobin rallume sa forge.\n\nMais certains soirs, près du lac, on entend encore un sanglot que personne ne veut écouter.",
	},
	"liberation": {
		"title": "Le chant du lac",
		"text": "Les eaux montent et noient les champs du bas. Brumeval doit reconstruire plus haut, sur la colline.\n\nPourtant la brume a disparu pour toujours, et chaque matin le lac chante pour ceux qui l'ont libéré.",
	},
	"veilleur": {
		"title": "Le nouveau Veilleur",
		"text": "Le vieux Gardien s'éteint en paix. Le Sceau, porté par une âme neuve, tient plus fort que jamais.\n\nTu ne quitteras plus le sanctuaire, mais au village, on laisse toujours une lanterne allumée à ta fenêtre.",
	},
}


static func item_name(id: String) -> String:
	return str(ITEMS.get(id, id))


## Nœud de départ du dialogue d'un personnage selon l'état du jeu.
static func entry_for(npc: String, state) -> String:
	for rule in ENTRIES.get(npc, []):
		if state.check(rule):
			return str(rule.get("node", ""))
	return ""
