# EnergIA

[English](README.md) · **Français**

Ce que représente votre usage de l'IA, en énergie, CO₂, eau et euros.

EnergIA estime l'empreinte de vos conversations avec ChatGPT, Claude, Gemini, Mistral, Copilot,
Claude Code et Claude Cowork. Elle existe sous deux formes, qui partagent la même page :

- une **page web** où l'on importe son export ChatGPT, Claude, Gemini, Mistral ou Copilot, à
  [essayer en ligne](https://darkxander.github.io/EnergIA/) sans rien installer ;
- un **élément de barre de menus macOS** (plugin [SwiftBar](https://github.com/swiftbar/SwiftBar))
  qui affiche l'énergie estimée du jour pour Claude Code, et ouvre le tableau de bord au clic.

![Tableau de bord EnergIA avec les données d'exemple : filtres et exports, tuiles énergie, CO₂, eau et coût, graphique d'évolution par mois pour ChatGPT et Claude, puis tableau par modèle](docs/capture.jpg)

*Le tableau de bord, ici avec les données d'exemple intégrées.*

![Les quatre tuiles de résumé en thème sombre : 191 kWh, 87,6 kg CO₂e, 860 L et 17 295 € au tarif de l'API](docs/tuiles.png)

*Les tuiles de résumé, ici pour un usage réel de Claude Code sur huit mois, avec la moyenne
mondiale pour le CO₂.*

Tous les chiffres sont des **estimations d'ordre de grandeur** : les fournisseurs ne
publient pas la consommation réelle de leurs modèles. Voir [Limites](#limites).

## Ce qu'elle affiche

- Quatre tuiles : énergie, CO₂, eau et coût, avec une fourchette basse et haute et des
  équivalents (charges de smartphone, kilomètres en voiture, verres d'eau).
- Un graphique par jour ou par mois, par service, avec une vue tableau.
- Un tableau par modèle.
- Un filtre de période (de « Aujourd'hui » à tout l'historique) et de service.
- Le choix du pays dont l'électricité sert au calcul du CO₂ (27 pays et régions).
- L'écart avec la période précédente, sur les tuiles d'énergie et de coût, dès qu'une
  période est choisie.
- Des seuils d'alerte facultatifs, en énergie ou en euros, par jour ou par mois : la page
  indique où vous en êtes par une pastille (verte, orange à partir des trois quarts du
  seuil, rouge au-delà). Les couleurs ne comparent qu'à votre propre seuil : EnergIA ne dit
  pas ce qu'est une consommation raisonnable.
- Un export en CSV de la période et du service affichés : une ligne par jour, par service
  et par modèle, avec les tokens, l'énergie, le CO₂, l'eau et le coût. En français, le
  fichier utilise le point-virgule et la virgule décimale, comme l'attend un tableur réglé
  en français ; en anglais, la virgule et le point.
- Une image de résumé à partager (PNG, 1200 × 630) : les quatre chiffres de la période et
  du service affichés, avec leurs équivalents.
- Des hypothèses de calcul toutes modifiables.

L'appli existe en français et en anglais. Elle suit la langue du navigateur (français pour
un navigateur en français, anglais sinon), et le lien en haut à droite de la page change
de langue.

## Utiliser la page web

Le plus simple est la version en ligne : <https://darkxander.github.io/EnergIA/>. C'est la même page, hébergée par
GitHub Pages ; vos fichiers restent analysés dans votre navigateur et ne sont envoyés nulle
part. Il faut un navigateur de 2021 environ ou plus récent, et de 2023 ou plus récent pour
ouvrir directement les archives `.zip` ; sur un navigateur plus ancien, la page le signale
au lieu de rester vide.

La version en ligne compte ses visites, pour savoir si la page sert. À chaque ouverture de
la page, une requête part vers [GoatCounter](https://www.goatcounter.com), un compteur
d'audience libre qui ne dépose aucun cookie. Elle porte l'adresse de la page et le nom du
site d'où vous venez, et rien de vos fichiers, de vos chiffres ni de vos réglages. Aucun
code tiers ne tourne dans la page. Rien n'est compté si votre navigateur demande à ne pas
être suivi (Do Not Track, Global Privacy Control), ni sur une copie que vous faites tourner
vous-même, ni dans l'extension de la barre de menus. Le code est dans
[`src/visits.js`](src/visits.js).

Pour la faire tourner vous-même, il faut un serveur local, la page chargeant des modules
JavaScript :

```sh
python3 -m http.server 8791 --bind 127.0.0.1
```

Ouvrez ensuite <http://localhost:8791>, puis importez votre export (`.zip`,
`.json` ou `.csv`) : déposez-le n'importe où sur la page, ou cliquez sur « Choisir un
fichier ». « Voir un exemple » affiche des données fictives.

Pour obtenir un export :

- **ChatGPT** : Paramètres → Gestion des données → Exporter les données.
- **Claude** : Paramètres → Confidentialité → Exporter les données, sur le web ou dans
  l'appli pour ordinateur (pas sur mobile). Le lien reçu par e-mail expire au bout de
  24 heures.
- **Gemini** : sur [takeout.google.com](https://takeout.google.com), ne cochez que « Mon
  activité », puis dans ses options ne gardez que les applis Gemini et choisissez le format
  JSON. Par défaut, Google fournit du HTML, qui n'est pas lu.
- **Mistral** (Le Chat, devenu Vibe) : sur
  [admin.mistral.ai/account/export](https://admin.mistral.ai/account/export), bouton
  « Exporter » ([aide de Mistral](https://help.mistral.ai/en/articles/347623-how-do-i-export-my-data-from-vibe)). Vous obtenez une archive `.zip`.
- **Copilot** : sur [account.microsoft.com/privacy](https://account.microsoft.com/privacy),
  rubrique Copilot, « Exporter tout l'historique d'activité ». Vous obtenez des fichiers
  `.csv`.

Les fichiers sont analysés dans le navigateur. Rien de leur contenu n'est envoyé sur Internet, et le
texte des conversations n'est pas conservé : seuls des compteurs par jour et par modèle
sont gardés dans le stockage local du navigateur, rangés par conversation sous une clé
anonyme.

Un nouvel import s'ajoute au précédent pour le même service. Une conversation déjà importée
n'est pas comptée deux fois : elle est mise à jour si elle a grandi. Vous pouvez donc
importer un export plus récent du même compte, ou les exports de plusieurs comptes.
« Supprimer » repart de zéro.

## Additionner l'usage d'une équipe

Rien n'est centralisé, et il n'y a ni compte ni serveur :

1. Chaque membre ouvre la rubrique « Équipe » de sa page, indique un nom ou un pseudonyme,
   et clique sur « Exporter mon fichier d'équipe ». Le fichier (`.json`) contient ce nom et
   ses compteurs par jour, par service et par modèle : aucun texte, aucun titre de
   conversation.
2. Chacun envoie son fichier à la personne qui fait le total, par le moyen de son choix.
3. Cette personne importe les fichiers reçus comme n'importe quel export. Une vue
   « Équipe » apparaît : mêmes tuiles, graphique et tableaux, pour l'ensemble de l'équipe,
   plus un tableau par membre. L'export CSV et l'image de résumé suivent la vue affichée.

Un fichier plus récent du même membre remplace le précédent. Les calculs utilisent les
hypothèses de la personne qui fait le total, pas celles de chaque membre. Les seuils
d'alerte restent personnels et ne s'affichent pas dans la vue d'équipe.

Le bouton « Rapport mensuel », à côté des exports, produit un rapport pour le mois choisi :
un fichier HTML autonome, à lire dans un navigateur ou à imprimer en PDF. Il donne les
quatre chiffres du mois avec leur fourchette et l'écart avec le mois précédent, les
tableaux par membre, par service et par modèle, l'évolution sur six mois, puis la méthode
et les hypothèses utilisées. Il suit la vue et le service affichés : il existe donc aussi
pour vos seules données.

### Relevés d'usage de l'organisation

Un administrateur peut aussi importer les relevés d'usage des API d'Anthropic et d'OpenAI :
ce sont des tokens réels pour toute l'organisation, par jour et par modèle, bien plus
fiables qu'une estimation d'après le texte. Il faut une clé d'administration ; elle reste
chez vous, la page ne lit que le fichier obtenu.

Le plus simple est le bouton « Exporter » de la page d'usage de la console : le fichier
`.csv` obtenu s'importe tel quel. Prenez l'export des tokens (Anthropic) ou de l'activité
(OpenAI), groupé par modèle ; l'export des coûts ne contient aucun nombre de tokens, la
page le reconnaît et le dit. Sans console, les API d'usage donnent la même chose en JSON :

```sh
curl "https://api.anthropic.com/v1/organizations/usage_report/messages?starting_at=2026-11-01T00:00:00Z&ending_at=2026-12-01T00:00:00Z&bucket_width=1d&group_by[]=model&limit=31" \
  -H "anthropic-version: 2026-10-21" -H "x-api-key: $ANTHROPIC_ADMIN_KEY" > anthropic-usage.json

curl "https://api.openai.com/v1/organization/usage/completions?start_time=1793491200&bucket_width=1d&group_by=model&limit=31" \
  -H "Authorization: Bearer $OPENAI_ADMIN_KEY" > openai-usage.json
```

Importez ensuite les fichiers `.json` comme n'importe quel export : deux services
apparaissent, « API Anthropic » et « API OpenAI ». Demandez des relevés par jour et groupés
par modèle : sans ce groupement, le modèle est inconnu et un prix indicatif est appliqué.
Un jour importé une seconde fois remplace le précédent.

À savoir :

- La lecture suit les références officielles des deux API
  ([Anthropic](https://platform.claude.com/docs/en/manage-claude/usage-cost-api),
  [OpenAI](https://developers.openai.com/api/reference/resources/organization/subresources/usage)),
  mais **n'a pas été vérifiée sur de vraies réponses**, et les commandes ci-dessus n'ont
  pas été essayées, faute de clé d'administration. `start_time` est une date en secondes
  Unix (ici le 1ᵉʳ novembre 2026).
- Si une réponse indique `has_more`, il faut demander les pages suivantes ; un fichier peut
  contenir une réponse ou une liste de réponses.
- Le relevé d'Anthropic ne compte pas les requêtes : la colonne reste à 0.
- **Les fichiers `.csv` des consoles sont lus sans avoir été vérifiés sur de vrais
  fichiers.** Aucun des deux fournisseurs ne documente leurs colonnes. Celles d'Anthropic
  viennent d'un vrai fichier publié par un utilisateur et de programmes qui lisent ces
  exports. Pour OpenAI, l'ancien format (avant 2026) vient d'un vrai fichier ; du format
  actuel, seuls des noms de colonnes sont connus, pas un en-tête complet. Les colonnes sont
  cherchées par leur nom, pas par leur position.
- Attention aux doubles comptes : un usage de Claude Code payé avec une clé d'API apparaît
  à la fois dans le relevé et dans les mesures faites sur le poste.

## Installer en une commande (macOS, Linux)

```sh
curl -fsSL https://raw.githubusercontent.com/darkxander/EnergIA/main/install.sh | sh
```

Le script ([install.sh](install.sh)) ne demande pas de droits d'administrateur. Il lui faut
Python 3.9 ou plus récent. Il :

- copie EnergIA dans `~/.local/share/EnergIA` ; relancé, il met cette copie à jour ;
- crée la commande `energia` dans `~/.local/bin`, qui ouvre le tableau de bord dans votre
  navigateur (le [mode « serveur seul »](#mode--serveur-seul--windows-linux-macos)) ;
- sous macOS, relie le plugin à SwiftBar. Si SwiftBar manque et que Homebrew est présent,
  il l'installe avec Homebrew ; sinon il vous dit comment faire. Un plugin EnergIA déjà
  relié ailleurs est laissé tel quel.

Si vous préférez lire un script avant de le lancer, téléchargez-le d'abord, puis lancez
`sh install.sh`. Pour désinstaller : `sh install.sh --uninstall` (les compteurs et les
réglages sont conservés).

Vérifié sur macOS et sous Linux (Debian, dans un conteneur).

### Sous Windows

Dans PowerShell :

```powershell
irm https://raw.githubusercontent.com/darkxander/EnergIA/main/install.ps1 | iex
```

Le script ([install.ps1](install.ps1)) ne demande pas de droits d'administrateur et
n'installe pas Python : il lui faut Python 3.9 ou plus récent, déjà présent. Il :

- copie EnergIA dans `%LOCALAPPDATA%\Programs\EnergIA` ; relancé, il met cette copie à jour ;
- crée un raccourci « EnergIA » dans le menu Démarrer, qui ouvre le tableau de bord dans
  votre navigateur et ajoute l'icône dans la zone de notification, sans fenêtre de console.
  Relancé alors qu'EnergIA tourne déjà, le raccourci rouvre simplement le tableau de bord.

Pour lire le script avant de le lancer, téléchargez-le, puis lancez
`powershell -ExecutionPolicy Bypass -File install.ps1` ; ajoutez `-Uninstall` pour
désinstaller (les compteurs et les réglages sont conservés).

**Ce script n'a pas encore été essayé sur un vrai Windows.** Il a été lancé avec
PowerShell 7 sous Linux, dans un conteneur : copie des fichiers, mise à jour,
désinstallation et cas d'erreur fonctionnent. La création du raccourci, la recherche de
Python sous Windows et Windows PowerShell 5.1 n'ont pas pu être essayés. Si vous le lancez,
un retour dans une [issue](https://github.com/darkxander/EnergIA/issues) aide vraiment.

## Installer dans la barre de menus à la main (macOS)

Prérequis : macOS, Python 3.9 ou plus récent, et SwiftBar.

```sh
brew install --cask swiftbar
chmod +x EnergIA.py
ln -s "$PWD/EnergIA.py" ~/.config/swiftbar/EnergIA.py
```

Remplacez `~/.config/swiftbar` par votre dossier de plugins SwiftBar s'il est différent.
Le titre affiche par exemple `⚡ 1,02 kWh` (`⚡ 1.02 kWh` en anglais) ; un clic ouvre le
tableau de bord. Si vous avez fixé un seuil d'alerte dans les hypothèses de calcul
(énergie ou coût, par jour ou par mois), une pastille remplace l'éclair : verte (`🟢 1,02 kWh`), orange à partir des trois quarts
d'un seuil (`🟠`), rouge dès que l'un d'eux est dépassé (`🔴`). Le plugin ne compte pour cela que ce qu'il mesure, Claude
Code et Cowork ; la page, elle, ajoute les exports importés.

Si la barre de menus est chargée, macOS masque sans prévenir les éléments qui ne tiennent
plus, surtout sur un écran à encoche. La case « Titre compact », dans les hypothèses de
calcul de la fenêtre du plugin, raccourcit alors le titre : sans éclair ni espaces, et avec moins de chiffres (`523Wh`,
`1,3kWh`). Le texte passe à l'orange à l'approche du seuil, et au rouge au-dessus. Cela suffit souvent à le faire
tenir, sans garantie. Le plugin reprend la langue affichée dans la page, et celle de macOS tant
que la page n'a pas été ouverte.

![Capture de la partie droite de la barre de menus : l'élément EnergIA en titre compact, « 654Wh » sans éclair, parmi les autres icônes](docs/barre-de-menus.png)

*L'élément dans la barre de menus, ici en titre compact, avec 654 Wh estimés pour la journée en cours.*

Le plugin :

- lit les journaux locaux de Claude Code (`~/.claude/projects`), où chaque réponse est
  enregistrée avec son modèle et ses nombres de tokens réels, et les relit chaque minute ;
- lit de la même façon les sessions Cowork de l'appli Claude
  (`~/Library/Application Support/Claude/local-agent-mode-sessions`), affichées comme un
  service à part ;
- n'en garde que des compteurs par jour et par modèle, dans `~/Library/Caches/EnergIA` ;
  ces compteurs survivent au nettoyage des anciens journaux par Claude Code ;
- sert la page sur `127.0.0.1:18791`, accessible uniquement depuis votre Mac ;
- relève une fois par jour le taux de change euro/dollar de référence de la BCE, et les
  prix des modèles publiés par ce projet (`darkxander.github.io/EnergIA/src/prices.json`).
  Ce sont ses deux seules connexions à Internet ; elles téléchargent un fichier public et
  n'envoient aucune donnée.

Pour importer un export depuis la fenêtre de la barre de menus, utilisez le bouton
« Choisir un fichier » : le plugin ouvre le sélecteur de fichier de macOS et transmet à la
page le fichier choisi. Le glisser-déposer n'y est pas possible, car SwiftBar referme sa
fenêtre dès qu'on commence à faire glisser un fichier. Les liens du pied de page (don,
code source) s'ouvrent dans votre navigateur par défaut. Les boutons « Exporter en CSV »
et « Image à partager » enregistrent le fichier dans votre dossier Téléchargements et le
montrent dans le Finder, car cette fenêtre ne sait pas télécharger.

Pour désinstaller, supprimez le lien `~/.config/swiftbar/EnergIA.py`, puis quittez et
relancez SwiftBar.

## Mode « serveur seul » (Windows, Linux, macOS)

Sans SwiftBar, le même programme peut tourner seul et ouvrir le tableau de bord dans votre
navigateur, avec les mesures de Claude Code en direct. Il suffit de Python 3.9 ou plus
récent :

```sh
python3 EnergIA.py --serve
```

Sous Windows, la commande est en général `py EnergIA.py --serve`. Le tableau de bord s'ouvre
sur `http://127.0.0.1:18791/` ; arrêtez le programme avec Ctrl+C. Deux options : `--port`
pour changer de port, `--no-browser` pour ne pas ouvrir le navigateur.

Sous Windows, une icône s'ajoute dans la zone de notification, près de l'horloge : un
éclair, dont l'infobulle donne l'énergie estimée du jour. Un clic ouvre le tableau de bord,
un clic droit propose « Ouvrir » et « Quitter ». L'éclair passe au rouge quand un seuil
d'alerte est dépassé. L'option `--no-tray` lance le programme sans cette icône, et
`pyw EnergIA.py --serve` le lance sans fenêtre de console. **Cette icône n'a pas encore été
essayée sur un vrai Windows** : seule sa logique est testée, avec un faux Windows. Si elle
ne peut pas être créée, le programme le dit et le tableau de bord reste ouvert.

Dans ce mode, l'import d'un export et les liens fonctionnent comme dans la version en
ligne. Les compteurs et réglages sont gardés dans les dossiers habituels du système
(`%LOCALAPPDATA%` et `%APPDATA%` sous Windows, `~/.cache` et `~/.config` sous Linux).

Ce mode a été vérifié sous macOS et sous Linux (Debian, dans un conteneur, avec
Python 3.12 et 3.13). Il n'a pas encore été essayé sous Windows : si vous l'y lancez, un
retour dans une [issue](https://github.com/darkxander/EnergIA/issues) est bienvenu.
L'emplacement des sessions Cowork sous Windows, en particulier, est une supposition.

## Comment sont faites les estimations

1. **Tokens.** Pour les exports de conversations, le nombre de tokens est estimé à partir
   de la longueur du texte (environ 4 caractères par token, 3,5 pour un export Claude), et
   le contexte relu à chaque réponse est compté. Pour Claude Code, les tokens sont mesurés,
   pas estimés.
2. **Énergie.** Chaque modèle est rangé dans une catégorie (léger, standard, grand,
   raisonnement) qui fixe une énergie par millier de tokens générés. Un token lu pèse une
   fraction d'un token généré, et un token relu depuis le cache une fraction plus petite
   encore.
3. **CO₂ et eau.** L'énergie est multipliée par une intensité carbone (g CO₂e/kWh) et par
   une consommation d'eau (4,5 L/kWh par défaut, en comptant le refroidissement du centre
   de données et la production de son électricité). L'intensité carbone est celle du pays choisi, par défaut
   la moyenne mondiale (458 g CO₂e/kWh en 2025). Les valeurs par pays
   ([src/carbon.json](src/carbon.json)) sont des émissions sur le cycle de vie, relevées le
   27 novembre 2026 : Ember (2026), avec le traitement d'[Our World in Data](https://ourworldindata.org/grapher/carbon-intensity-electricity).
4. **Coût.** Ce que coûteraient ces tokens payés à l'usage, aux prix publics des API
   Anthropic et OpenAI ([src/prices.json](src/prices.json)), convertis en euros.

Les valeurs par défaut sont dans [src/defaults.json](src/defaults.json) et se modifient
dans « Hypothèses de calcul ».

Le détail, hypothèse par hypothèse, avec les sources et ce qui reste fragile, est dans
[Méthode et sources](METHOD.fr.md).

## Limites

- **L'énergie par token n'est pas publiée.** Les facteurs par défaut sont des choix
  d'ordre de grandeur, calés sur les rares chiffres publics (environ 0,3 Wh pour une
  requête de chat typique).
- **Le poids des tokens relus du cache est l'hypothèse la plus incertaine.** Ils
  représentent l'essentiel du volume de Claude Code, et leur poids (2 % d'un token lu par
  défaut) change fortement le total.
- **Le pays à choisir est celui où tournent les modèles, pas forcément le vôtre.** Les
  fournisseurs ne disent pas dans quel centre de données une requête est traitée ; la
  moyenne mondiale est un choix par défaut, pas une mesure.
- **Le coût n'est pas votre facture.** Avec un abonnement, vous payez le forfait, pas les
  tokens. Les prix actuels sont appliqués à tout l'historique.
- **Les prix suivent une liste publique, pas les pages officielles.** Les prix de
  [src/prices.json](src/prices.json) ont d'abord été relevés à la main sur les pages de
  tarifs d'Anthropic et d'OpenAI. Chaque semaine, une tâche GitHub les compare à la
  [liste tenue par le projet LiteLLM](https://github.com/BerriAI/litellm/blob/main/model_prices_and_context_window.json), corrige ce qui a changé et ajoute les
  nouveaux modèles ; le plugin installé reprend ce fichier une fois par jour. Cette liste
  est tenue par une communauté : elle peut avoir du retard ou une erreur. Un prix qui
  varierait de plus de 4 fois d'un coup est refusé et la mise à jour s'arrête. Ne sont pas
  suivis : le prix de la recherche web, et les anciens modèles retirés de l'API (GPT-3.5
  Turbo, GPT-4, GPT-4 Turbo, GPT-4.5, o3-mini, o4-mini, recherche approfondie), qui gardent
  le dernier prix publié par OpenAI, relevé le 26 novembre 2026. Les modèles absents de la
  liste gardent un tarif indicatif par catégorie, signalé par un astérisque.
- **Les noms de modèles de ChatGPT ne sont pas ceux de l'API.** L'export ChatGPT désigne
  les modèles par des noms internes. Quand la correspondance est connue (par exemple
  `text-davinci-002-render-sha` pour GPT-3.5, ou `o3-mini-high` pour o3-mini), le prix réel
  est appliqué. OpenAI ne publie pas de correspondance pour les noms récents (`gpt-6`,
  `gpt-5-3`, leurs variantes mini, `research`, `auto`) : ils gardent le tarif
  indicatif.
- **Les conversations de claude.ai et de ChatGPT ne sont pas lues automatiquement.** Elles
  ne sont pas enregistrées sur le Mac sous une forme exploitable : il faut importer un
  export, à refaire pour mettre les chiffres à jour.
- **L'export Claude n'est pas toujours disponible.** Avec un compte d'organisation (Team ou
  Enterprise), le bouton d'export n'apparaît que si un propriétaire de l'organisation a
  autorisé les membres à exporter leurs données. Sans cela, les conversations de claude.ai
  ne peuvent pas être comptées.
- **Exports.** L'export Claude n'indique pas le modèle utilisé. La réflexion cachée des
  modèles à raisonnement n'apparaît pas dans les exports, et les images ne sont pas comptées.
  La lecture a été vérifiée sur un vrai export ChatGPT ; celle de l'export Claude ne l'a
  été que sur des fichiers de test.
- **Gemini et Copilot : lecture non vérifiée sur de vrais exports.** Google et Microsoft ne
  documentent pas ces formats. La lecture s'appuie sur des descriptions publiques, qui pour
  Gemini ne s'accordent pas entre elles : trois formes sont acceptées. Ces exports ne
  disent pas quel modèle a répondu : la catégorie « standard » et un prix indicatif sont
  appliqués. L'export Gemini peut omettre des réponses, et l'export Copilot n'identifie pas
  les conversations : elles sont reconstituées d'après leur titre. Si vous importez l'un
  de ces exports, un retour dans une
  [issue](https://github.com/darkxander/EnergIA/issues) est bienvenu.
- **Mistral : lecture non vérifiée sur un vrai export.** Mistral propose bien un export,
  mais n'en documente pas le format : il est repris de deux programmes libres qui lisent
  ces archives (un fichier par conversation, une liste de messages). L'export ne dit pas
  quel modèle a répondu ; la catégorie « standard » et un prix indicatif sont appliqués.

## Organisation du code

| Chemin | Rôle |
|---|---|
| `index.html`, `styles.css`, `src/app.js` | La page et son interface |
| `src/parsers.js`, `src/zip.js` | Lecture des exports ChatGPT, Claude, Gemini, Mistral et Copilot, et des relevés d'usage |
| `src/i18n.js` | Textes de l'interface en français et en anglais |
| `src/csv.js` | Écriture de l'export CSV |
| `src/card.js` | Dessin de l'image de résumé |
| `src/visits.js` | Compteur de visites de la version en ligne |
| `src/report.js` | Document du rapport mensuel |
| `src/model.js` | Calcul de l'énergie, du CO₂, de l'eau et du coût |
| `src/defaults.json`, `src/prices.json`, `src/carbon.json` | Hypothèses par défaut, prix des modèles, intensité carbone par pays |
| `METHOD.fr.md`, `METHOD.md` | Méthode et sources |
| `install.sh`, `install.ps1` | Installation en une commande (macOS et Linux ; Windows) |
| `EnergIA.py`, `menubar/` | Plugin SwiftBar et mode « serveur seul » : journaux Claude Code, serveur local, taux de change, icône Windows |
| `tools/make_icons.py` | Dessine les deux icônes Windows |
| `tools/stamp.mjs` | Numérote les fichiers de la page à chaque version |
| `tools/prices.mjs`, `.github/workflows/prices.yml` | Met à jour les prix des modèles, chaque semaine sur GitHub |
| `test/` | Tests |

Aucune dépendance : JavaScript sans étape de construction, Python avec la bibliothèque
standard seule.

## Tests

```sh
node --test
python3 test/test_menubar.py
```

Après une modification de `styles.css` ou d'un fichier de `src/`, lancez
`node tools/stamp.mjs`. Il inscrit dans `index.html` un numéro de version calculé d'après
ces fichiers, pour que les navigateurs ne mélangent jamais une nouvelle page avec un ancien
script gardé en mémoire. Les tests échouent si le numéro n'est plus à jour.

## Feuille de route

Ce sont des intentions, sans date ni engagement. Ce qui était prévu est écrit ; ce qui
reste, c'est surtout de le vérifier en conditions réelles et de le faire connaître.

1. **Vérifier ce qui n'a pas pu l'être.** Plusieurs parties ont été écrites sans pouvoir
   être essayées en conditions réelles. Si vous êtes dans l'un de ces cas, un retour dans
   une [issue](https://github.com/darkxander/EnergIA/issues) aide vraiment :
   - **Windows** : rien n'y a été essayé. L'installation en une commande, le mode
     « serveur seul », son icône dans la zone de notification et l'emplacement des
     sessions Cowork ;
   - **de vrais exports** Gemini, Mistral, Copilot et Claude : seul l'export ChatGPT a été
     lu en vrai ;
   - **de vrais relevés d'usage** d'Anthropic et d'OpenAI : réponses des API et fichiers
     `.csv` des consoles. Le fichier d'activité actuel d'OpenAI est le plus incertain ;
   - **la version équipe** avec de vraies personnes, et l'impression du rapport en PDF ;
   - **la mise à jour des prix** : la tâche hebdomadaire tourne, mais aucun prix n'a encore
     changé depuis sa mise en place ; sa publication automatique n'a donc jamais servi ;
   - l'installation en une commande sur un Mac où SwiftBar n'a jamais été lancé ;
   - un navigateur ancien.
2. **Faire connaître EnergIA.** Le but est de sensibiliser à ce que représente l'usage de
   l'IA ; les dons de celles et ceux qui trouvent l'appli utile financent son
   développement. Cela passe par des présentations de l'appli là où l'on parle d'IA et
   d'environnement.

Puis, sans ordre arrêté :

- **Méthode** : elle est [documentée avec ses sources](METHOD.fr.md). Une valeur par défaut
  reste sans source : le poids des tokens relus du cache, qui compte surtout pour Claude
  Code.
- **Équipes** : aujourd'hui, chaque personne envoie son fichier à la main. Une collecte
  qui ne demande rien à personne serait plus utile, mais elle suppose un serveur, donc une
  autre façon de garantir la confidentialité : à ne faire que si des équipes s'en servent.
- **Autres sources** : d'autres outils de code, selon ce que permettent leurs exports.

Déjà fait, pour mémoire : le mode « serveur seul », l'anglais (page, plugin, README,
commentaires, messages de commit, noms internes du code), le choix du pays, les seuils
d'alerte, les exports CSV et image, les imports qui se cumulent, Gemini, Mistral et Copilot,
l'installation en une commande (macOS, Linux, Windows), la version équipe, le rapport
mensuel, la lecture des relevés d'usage (API et fichiers des consoles) et la mise à jour
automatique des prix.

## Soutenir le projet

EnergIA est gratuite et ouverte. Si elle vous est utile, vous pouvez soutenir son
développement par un don sur [GitHub Sponsors](https://github.com/sponsors/darkxander).

## Licence

EnergIA est distribuée sous la licence publique générale GNU, version 3 (GPL-3.0). Voir
[LICENSE](LICENSE).

Copyright © 2026 Alexandre MATHIEU
