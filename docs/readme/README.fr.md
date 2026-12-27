<div align="center">

<img src="../../assets/icon/hop-icon-app.svg" width="96" alt="Icône de l'app Hop – astérisque à quatre traits">

# Hop

**2.6.3**

- Presse-papiers : une liste dépliée peut toujours être repliée.
- Moniteur : sur Apple Silicon, la température du processeur provient des capteurs des cœurs, comme dans la fenêtre de refroidissement, et la puce graphique a sa propre mesure.
- Moniteur : la ligne du disque peut afficher l'espace libre au lieu de l'espace utilisé.

**2.6.2**

- Assistant de premier lancement : « Passer » mène à un écran récapitulatif de tout ce qui est activé, et la nouvelle étape des raccourcis a un interrupteur général, donc la touche du panneau peut être désactivée.
- Réglages → Automatisation connecte un agent IA (Claude Code, Codex, Cursor, VS Code et d'autres programmes) : Hop affiche la commande ou le bloc de configuration prêt à l'emploi, puis l'agent peut lancer des minuteurs, ajouter des tâches et activer le suivi. Cela passe par hopctl mcp, un serveur MCP.
- Suivi : exportez votre historique en CSV ou en JSON.
- Les réglages et le manuel ont une recherche, et il y a une palette de commandes.
- Détails : les noms sur l'étagère tiennent sous leurs icônes et le pont des agents sollicite moins le processeur.

**2.6.1**

- Le mode capot garde le Mac éveillé même si une autre app réautorise la veille.
- Le moniteur indique combien de cœurs du processeur sont occupés, par exemple 8/10.
- Minuteur : à la fin, ajoutez 5 minutes depuis la notification. Le suivi affiche votre série de jours actifs.
- Maj-clic ouvre une entrée du presse-papiers, l'étagère accepte fichiers et dossiers, et un module masqué retrouve sa place. Dans les captures d'écran, la barre de réglages du flou reste toujours à l'écran.

**2.6.0**

- Nouveau module prompteur : affiche un texte à lire par-dessus l’écran pendant un direct ou une présentation.
- Erreurs corrigées : capot fermé, refroidissement.
- Le désinstalleur supprime les apps de l’App Store : il demande le mot de passe administrateur au lieu de l’accès complet au disque.
- Autres petites erreurs corrigées.

**2.5.10**

- Le mode capot reste actif quand vous rouvrez le capot, quelle que soit la durée de fermeture.

**2.5.9**

- Le mode capot reste actif jusqu'à ce que vous le coupiez, que son délai expire ou que le Mac se mette en veille ou s'éteigne.
- Le menu de suppression d'un torrent tient sur une ligne. L'alerte refroidissement n'apparaît qu'à la fin d'un mode ventilateur manuel.

**2.5.8**

- Les commandes des agents IA arrivent toujours à Hop, même si une version de test de Hop est installée à côté.

**2.5.7**

- Capot fermé et écran éteint, Awake et le bouton du capot ne s’arrêtent plus au bout d’une minute et demie. Si une protection désactive le bouton du capot, Awake continue.

**2.5.6**

- Lancer le mixeur audio et arrêter Hop Mix ne figent plus Hop. Le mixeur affiche son démarrage dès le clic.

**2.5.5**

- Les commandes réagissent au clic : bouton capot fermé, refroidissement, VPN, filtre réseau, verrouillage du clavier, ouverture à la connexion et arrêt du test de débit. Un changement refusé revient en arrière avec sa raison.
- Supprimer des apps, vider la corbeille, installer une mise à jour et disposer les fenêtres ne figent plus Hop.

**2.5.3**

- Plugins personnels : importez vos fichiers dans les réglages. Chaque plugin est désactivé au départ et demande un accès avant de s’exécuter.
- Les modes de refroidissement s’appliquent dès leur sélection ; le moniteur affiche le mode confirmé. Les Mac sans ventilateur l’indiquent.
- Le bouton du capot et le minuteur Awake fonctionnent indépendamment.
- Survolez une entrée du presse-papiers pour voir son texte ou son image. Son raccourci est désactivé par défaut.

[SDK](../plugins/sdk-v1.md) · [créer son plugin](../plugins/authoring.md)

**Un petit compagnon pour la barre de menus de macOS : minuteur, suivi du
temps, liste de tâches, anti-veille, moniteur système, historique du
presse-papiers, convertisseur de fichiers, gestionnaire de fenêtres, client
torrent léger, captures d'écran, dessin sur l'écran, reconnaissance de texte et
plus encore. Vous activez ceux dont vous avez besoin et vous les
répartissez sur jusqu'à quatre onglets de l'icône. Un clic – et tout ce
qu'il vous faut est là.**

[![Latest release](https://img.shields.io/github/v/release/antonyshakirov/hop)](https://github.com/antonyshakirov/hop/releases/latest)
[![Downloads](https://img.shields.io/endpoint?url=https%3A%2F%2Fhop.tools%2Fapi%2Fhop%2Fdownloads&color=ffd60a)](https://hop.tools/api/hop/downloads)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue)](../../LICENSE)
![Platform](https://img.shields.io/badge/macOS-14%2B-black)
[![Stars](https://img.shields.io/github/stars/antonyshakirov/hop?style=social)](https://github.com/antonyshakirov/hop/stargazers)

[Local verification](../local-verification/README.md)

<a href="https://trendshift.io/repositories/213776"><img src="https://trendshift.io/api/badge/trendshift/repositories/213776/daily?language=Swift" alt="Trendshift: Swift repository of the day" width="250" height="55"></a>

⭐ Hop a besoin de 225 étoiles pour entrer dans le catalogue officiel de Homebrew, et chaque étoile l'en rapproche.

📣 Suivez Hop sur [Instagram](https://www.instagram.com/hop.tools/) et [X](https://x.com/hoptools).

[![Support the project](https://img.shields.io/badge/support%20the%20project-555?logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0iI0ZGNDUzQSI%2BPHBhdGggZD0iTTEyIDIxLjM1bC0xLjQ1LTEuMzJDNS40IDE1LjM2IDIgMTIuMjggMiA4LjUgMiA1LjQyIDQuNDIgMyA3LjUgM2MxLjc0IDAgMy40MS44MSA0LjUgMi4wOUMxMy4wOSAzLjgxIDE0Ljc2IDMgMTYuNSAzIDE5LjU4IDMgMjIgNS40MiAyMiA4LjVjMCAzLjc4LTMuNCA2Ljg2LTguNTUgMTEuNTRMMTIgMjEuMzV6Ii8%2BPC9zdmc%2B)](https://web.tribute.tg/d/Nvk)

[Bahasa Indonesia](README.id.md) · [Deutsch](README.de.md) · [English](../../README.md) · [Español](README.es.md) · **Français** · [Italiano](README.it.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Português](README.pt.md) · [Türkçe](README.tr.md) · [Tiếng Việt](README.vi.md) · [Русский](README.ru.md) · [Српски](README.sr.md) · [עברית](README.he.md) · [العربية](README.ar.md) · [فارسی](README.fa.md) · [اردو](README.ur.md) · [हिन्दी](README.hi.md) · [ไทย](README.th.md) · [한국어](README.ko.md) · [中文](README.zh.md) · [日本語](README.ja.md)

<img src="https://hop.tools/screens/fr/overview.webp" width="360" alt="Panneau Hop – minuteur dans la barre de menus avec affichage à matrice de points, préréglages et cycles travail-pause">

</div>

Hop vit dans la barre de menus de votre Mac et remplace une poignée de petits
utilitaires : un minuteur façon Pomodoro, un suivi du temps avec liste de
tâches, un bloqueur de veille façon caffeinate, un moniteur système, un
gestionnaire de presse-papiers, un convertisseur de fichiers par
glisser-déposer, un outil d'ancrage de fenêtres, un pare-feu applicatif et un client torrent léger –
une seule app native et légère, dont les modules se répartissent sur jusqu'à
quatre onglets de l'icône.


## Téléchargement

- **[Hop.dmg](https://github.com/antonyshakirov/hop/releases/latest/download/Hop.dmg)** – ouvrez-le et glissez `Hop.app` dans Applications (recommandé)
- Homebrew : `brew install --cask antonyshakirov/tap/hop`
- `Hop-x.y.z.zip` – la même app en archive simple (utilisée par le système de mise à jour intégré) ; voir la [dernière release](https://github.com/antonyshakirov/hop/releases/latest)
- Miroir rapide : [hop-dl.b-cdn.net/products/hop/Hop.dmg](https://hop-dl.b-cdn.net/products/hop/Hop.dmg)

Hop est signée avec un Apple Developer ID et notariée par Apple : macOS
l'ouvre comme n'importe quelle autre app. Le code source est public et les
mises à jour intégrées sont vérifiées avec Ed25519. Nécessite macOS 14 ou
plus récent.

### 2.4.6

### 2.4.5

- barre des menus : choisissez espace disque, mémoire, batterie et autres valeurs
- réglages : les modules sont regroupés par fonction
- panneau : hauteur adaptée à chaque onglet

### 2.4.4

- Suivi du temps : correction de la saisie au clavier des durées enregistrées.
- Les champs de temps acceptent uniquement les chiffres et les deux-points. Le texte et l’indication ont le même alignement.

### 2.4.3

- Torrents : les fichiers non sélectionnés ne sont plus créés ni modifiés.
- Suivi du temps : modifier la durée préserve l’heure exacte de début.

### 2.4.1

- Un second clic sur l’icône de la barre des menus masque le panneau.
- Les champs numériques conservent la saisie au passage à un autre réglage.
- Avec un seul onglet, la ligne des réglages et de fermeture est masquée. Ces actions restent dans le menu contextuel de l’icône.

### 2.3.2

- Moniteur système : la mémoire et la charge graphique déclenchent l'alerte problème dans la barre, et la charge graphique a ses propres seuils.
- Éveil : la session et le mode capot fermé reviennent après une mise à jour.

### 2.3.1

- Avec deux écrans, le panneau reste sous la barre des menus quand son contenu est plus haut que l'écran.

### 2.3.0

- Hop trouve et supprime les restes des apps qui n'ont pas été supprimées entièrement.
- macOS 27 : compatibilité améliorée.
- Presse-papiers : un clic droit permet d'enregistrer une entrée en fichier.
- Torrents : on peut retirer un seul fichier d'un torrent, et un clic droit sur une ligne ouvre un menu.
- Blocage du trafic : un interrupteur du filtre dans sa fenêtre.
- Autres corrections de bugs et améliorations.

### 2.2.1

- Le module « blocage du trafic » n'affiche plus d'avis quand son filtre redémarre.

### 2.2.0

- Nouveau module « blocage du trafic » : voyez quels programmes vont sur internet et où, et bloquez d'un clic tout un programme ou une seule de ses adresses.
- Hop est adapté à macOS 27.
- Reconnaissance de texte : la première lecture après une mise à jour est immédiate, et un réglage décide si la fenêtre s'ouvre.
- Le test de débit peut être arrêté avant la fin.

### 2.1.8

- corrections de bugs

## Fonctionnalités

### Espaces

L'icône accueille jusqu'à quatre onglets, et vous glissez chaque module dans
l'onglet de votre choix : le minuteur sur l'un, le moniteur sur l'autre, ce
que vous ouvrez rarement à l'écart. Le bouton d'alimentation à côté d'un module
le désactive : il garde sa place et cesse de fonctionner – plus de raccourci,
plus de marque, plus rien en arrière-plan.

### Minuteur et cycles

Un compte à rebours à matrice de points que vous réglez d'un seul geste :
faites glisser les chiffres, tapez la durée comme sur un micro-ondes, ou
choisissez un préréglage. Des cycles travail-pause (Pomodoro 25/5, 52/17,
90/15 – ou les vôtres), un chronomètre, une mise de côté qui garde un
minuteur en cours pendant que vous en essayez un autre, et une alerte de fin
qui peut aussi mettre vos médias en pause. À la fin du compte à rebours, un
seul son retentit et les chiffres clignotent jusqu'à la réinitialisation.

<div align="center">
<img src="https://hop.tools/screens/fr/timer.webp" width="420" alt="Hop – Minuteur et cycles">
</div>

→ [Pomodoro timer for Mac](https://hop.tools/features/pomodoro-timer/)

### Suivi du temps et tâches

Les tâches se regroupent en projets, chacun portant sa propre somme, et un
sélecteur au-dessus de la liste montre le jour, la semaine ou tout. Une tâche
en cours compte la session en cours, à partir de zéro ; le ✓ à côté la clôt et
la ligne revient à la somme de la période. Ouvrez une tâche et tous ses
segments sont là : changer la durée ou le moment, ajouter une séance que
personne n'a chronométrée ou en supprimer une ; les corrections manuelles
figurent dans la même liste, si bien que les lignes font le total au-dessus.
Si l'une tourne trop longtemps, un bandeau vous le rappelle au bout de huit
heures. À côté, une liste de choses à faire distincte, où le terminé descend
en bas.

Plusieurs tâches peuvent tourner en même temps, et la barre de menus affiche
l'horloge lancée en dernier.

Cliquez sur une tâche : la ligne s'ouvre – le texte complet sur la première
ligne, une description en dessous, une étoile pour les favoris. Une tâche peut
porter un rappel – jour, heure et les jours de la semaine que vous voulez – et
Hop vous prévient : une bannière avec « reporter » et « terminé », un son, une
marque dans la barre des menus, chacun activable séparément.

**Votre agent IA peut aussi ajouter des tâches.** La liste est un simple fichier
JSON et Hop en suit les modifications en direct, si bien qu'un agent – ou un
script, ou vous-même dans un éditeur de texte – peut y ajouter une tâche et la
voir apparaître. Hop exécute également des commandes depuis un fichier et
comprend les liens `hop://` : ce même agent, ou un raccourci bâti autour d'un de
ces liens, peut lancer un minuteur, ajouter une tâche avec rappel ou lire ce qui
tourne. Voir [docs/automation.md](../automation.md).

<div align="center">
<img src="https://hop.tools/screens/fr/tracker.webp" width="420" alt="Hop – Suivi du temps et tâches">
</div>

→ [Time tracker for Mac](https://hop.tools/features/time-tracker/)

### Anti-veille

Garde le Mac éveillé de 15 minutes à ∞. «l’écran reste allumé» garde aussi l’écran éclairé.

Le bouton du capot active ou désactive le mode capot fermé indépendamment d’Awake. il ne sélectionne pas ∞ et ne modifie pas le minuteur. ambre signifie actif.

Capot fermé, le mode s’arrête après le délai de veille du système si aucune app ne garde le Mac éveillé. macOS décide ensuite de la veille ; le mode des ventilateurs est conservé.

Ce mode passe par un service d’arrière-plan autorisé une fois dans les Réglages Système. le service rétablit de lui-même la veille et le contrôle des ventilateurs : à 10% de batterie sans secteur, en cas d’alerte de chaleur de macOS, dès que Hop quitte ou plante, et après 90 secondes si Hop ne répond plus.

Les mises à jour attendent l’arrêt des deux contrôles. posez le Mac sur une surface ferme et ventilée.

<div align="center">
<img src="https://hop.tools/screens/fr/awake.webp" width="420" alt="Hop – Anti-veille">
</div>

→ [Keep your Mac awake](https://hop.tools/features/keep-mac-awake/)

### Moniteur système

Charge et température du CPU et du GPU, mémoire et swap, réseau, disque, santé
de la batterie et consommation électrique – des valeurs en direct avec des
graphiques sparkline, des seuils de couleur que vous définissez vous-même,
°C/°F, et une ligne d'uptime. Les mesures viennent directement de macOS et ne
se rafraîchissent que lorsque l'onglet est ouvert. La ligne mémoire prévient
aussi quand beaucoup de mémoire est partie sur le disque, et pas seulement
quand macOS signale lui-même une tension.

<div align="center">
<img src="https://hop.tools/screens/fr/system.webp" width="420" alt="Hop – Moniteur système">
</div>

→ [System monitor for Mac](https://hop.tools/features/system-monitor/)

refroidissement: automatique / maximum / vitesse fixe / selon température. Le contrôle manuel est disponible sur les Mac compatibles équipés de ventilateurs.

Un service autorisé par l’administrateur contrôle les ventilateurs et protège les sessions à capot fermé.

les mises à jour attendent l’arrêt des deux contrôles. posez le Mac sur une surface ferme et ventilée.

### Historique du presse-papiers

Les 100 derniers éléments copiés (jusqu'à 300) – texte, images et fichiers –
un clic pour les recopier ou les coller directement dans l'app précédente.
Les fichiers copiés sont retenus par leur nom (plusieurs à la fois
apparaissent en « nom +N »), et le collage ramène le fichier lui-même. Les
mots de passe et autres saisies masquées ne sont jamais enregistrés.

Le raccourci pour ouvrir l’historique est désactivé par défaut. Définissez-le dans réglages → raccourcis. ⌘1–⌘9 copie un résultat ; les flèches et entrée sélectionnent et copient. Échap ferme la fenêtre.

<div align="center">
<img src="https://hop.tools/screens/fr/clipboard.webp" width="420" alt="Hop – Historique du presse-papiers">
</div>

→ [Clipboard history for Mac](https://hop.tools/features/clipboard-history/)

### Convertisseur de fichiers

Déposez un lot d'images, de PDF, de vidéos ou d'audio sur le panneau : JPEG,
PNG, HEIC, AVIF et WebP en sortie ; compression de PDF ; réduction vidéo en
HEVC avec une estimation de taille honnête et en direct avant de convertir.
Tout est traité en local. La vidéo peut aussi être recadrée à la conversion –
9:16, 4:5, carré ou 16:9, rognée, avec des bandes ou sur une copie floutée –
et la compression a son propre niveau, si bien que la taille annoncée est
celle obtenue.

Un bouton prépare le clip pour sa destination – reels, feed, tiktok, shorts ou
youtube – en réglant le cadrage, la résolution et la compression d'après la
recommandation de la plateforme, avec le débit obtenu affiché près du curseur.
Les MKV et WebM sont d'abord réemballés en MP4 (macOS n'ouvre ni l'un ni
l'autre) par un petit utilitaire téléchargé une fois. Les documents Pages,
Numbers et Keynote sont exportés en lot par les apps elles-mêmes : en PDF, ou
en docx, xlsx et pptx.

Les pages web se convertissent aussi : collez une adresse ou déposez une page
enregistrée, elle ressort en PDF, docx, Markdown, RTF ou texte brut.

<div align="center">
<img src="https://hop.tools/screens/fr/converter.webp" width="480" alt="Hop – Convertisseur de fichiers">
</div>

→ [File converter for Mac](https://hop.tools/features/file-converter/)

### Gestionnaire de fenêtres

Ancrez les fenêtres en moitiés, quarts, tiers et au centre d'un clic sur un
glyphe de zone ou avec un raccourci ⌃⌥ – sans app supplémentaire.

<div align="center">
<img src="https://hop.tools/screens/fr/windows.webp" width="420" alt="Hop – Gestionnaire de fenêtres">
</div>

→ [Window manager for Mac](https://hop.tools/features/window-manager/)

### Torrents

Un client BitTorrent léger dans le même panneau : déposez un fichier
.torrent ou collez un lien magnet, choisissez précisément les fichiers à
télécharger – avant ou même pendant le téléchargement –, mettez en pause,
reprenez et laissez en seed, avec un arrêt optionnel au ratio 1.0. Le module
est désactivé par défaut ; l'activer récupère le moteur open source sous
forme d'un petit téléchargement séparé (~26 Mo, signature vérifiée) qui ne
communique avec Hop que par un port local. Hop peut aussi devenir l'app par
défaut pour les fichiers .torrent et les liens magnet.

<div align="center">
<img src="https://hop.tools/screens/fr/torrents.webp" width="420" alt="Torrents Hop – client BitTorrent léger dans le panneau de la barre de menus">
</div>

→ [Lightweight torrent client for Mac](https://hop.tools/features/torrent-client/)

### Archives de fichiers

La ligne du module ouvre une fenêtre, et c'est là qu'on dépose – ⌘V marche
aussi, plusieurs fichiers à la fois. Ce que vous ajoutez attend dans une liste
jusqu'à ce que vous appuyiez sur le bouton : les archives sont extraites, tout le
reste part dans une seule archive. Le résultat va sur le bureau par défaut, ou à
côté de l'original, ou dans le dossier de votre choix. Sont pris en charge zip,
rar, 7z, tar, tar.gz, tar.bz2, tar.xz et gz ; pour rar et 7z, un petit outil
(~6 Mo) à la signature vérifiée se télécharge la première fois. Hop extrait le
rar mais ne le crée jamais : le format est propriétaire. « Hop par défaut pour les archives »
dans les réglages ne propose que rar lorsqu’aucune app Apple ne le prend en charge,
et peut le reprendre aux apps tierces ; zip, 7z et les formats natifs restent à
Utilitaire d'archive. Ça marche avec le module masqué, et la carte affiche l'état
réel : elle ne prétend jamais que Hop ouvre un format par défaut quand le Finder
a déjà cédé ce rôle à une autre app. Un double-clic sur une archive dans le
Finder l'extrait juste à côté du fichier, dans sa propre petite fenêtre de
progression, et un échec ne laisse rien de caché derrière lui. Les fichiers
qu'ouvre Hop portent sa propre icône avec le format inscrit dessus : un dossier
se lit d'un coup d'œil.

<div align="center">
<img src="https://hop.tools/screens/fr/archives.webp" width="480" alt="Hop – Archives de fichiers">
</div>

→ [Unzip rar, 7z and zip on your Mac](https://hop.tools/features/archive-manager/)

### Documents

Le convertisseur sait faire des documents : markdown → PDF composé par Hop
lui-même, fichiers Word (.docx, .doc, .rtf) → PDF ou markdown, et le texte d'un
PDF en markdown – une page scannée est lue par Vision d'Apple. Natif et hors
ligne, sans suite bureautique embarquée ni téléchargement.

→ [Document conversion on Mac](https://hop.tools/features/file-converter/)

### Pipette à couleurs

Prélevez n'importe quelle couleur de l'écran avec la loupe du système : elle
reste dans une liste, chaque ligne portant hex, rgb et hsl dans sa propre
colonne – un clic copie cette notation-là. L'ordre ne change jamais sous le
curseur, le nombre de couleurs gardées et de lignes visibles se règle, et
aucune autorisation d'enregistrement d'écran n'est nécessaire : la loupe rend
une seule couleur.

<div align="center">
<img src="https://hop.tools/screens/fr/colors.webp" width="420" alt="Hop – Pipette à couleurs">
</div>

→ [Color picker for Mac](https://hop.tools/features/color-picker/)

### Reconnaissance de texte

Cadrez une zone de l'écran, ou déposez une image dans la fenêtre et collez-en une
avec ⌘V : le texte et les codes QR sortent dans une fenêtre qu'on peut lire,
corriger et copier, et rejoignent en même temps l'historique du presse-papiers.
Les retours à la ligne sont gardés, un tableau ou un bout de code reste donc
lisible. La reconnaissance, c'est Vision d'Apple, entièrement sur ce Mac.

Quand le résultat contient une adresse web, un bouton « ouvrir le lien »
apparaît : le lien d'un QR code sur une facture s'ouvre directement dans le
navigateur, sans passer par le téléphone. Uniquement des adresses web : un
code scanné est une entrée extérieure, donc un numéro, un mot de passe Wi-Fi
ou une carte de visite restent du texte.

<div align="center">
<img src="https://hop.tools/screens/fr/recognition.webp" width="480" alt="Hop – Reconnaissance de texte">
</div>

→ [Text recognition for Mac](https://hop.tools/features/text-recognition/)

→ [Scan a QR code on your Mac](https://hop.tools/features/scan-qr-code-on-mac/)

### Captures d'écran

Cadrez une zone, prenez la fenêtre sous le pointeur ou tout l'écran : l'éditeur
s'ouvre avec l'image déjà dedans. Annotez au crayon, au surligneur, avec des
flèches, des formes, des étapes numérotées et du texte, masquez ce que personne
n'a besoin de voir derrière un flou ou une mosaïque – ou floutez tout SAUF ce que
vous montrez. Puis enregistrez le fichier ou copiez-le dans le presse-papiers.

La même zone se reprend d'une touche, ce dont a généralement besoin une série de
captures d'un même écran. Une capture peut être habillée pour une page : fond,
air autour du cadre, coins arrondis, ombre, cadre du navigateur – et votre
propre filigrane, en texte ou en image.

<div align="center">
<img src="https://hop.tools/screens/fr/shot.webp" width="480" alt="Hop – Éditeur de captures d'écran">
</div>

→ [Screenshots on Mac](https://hop.tools/features/screenshots/)

### Dessiner sur l'écran

Dessinez directement sur l'écran pendant un appel, un enregistrement ou une
relecture : crayon, surligneur large qui laisse le texte lisible, flèches, formes
et étapes numérotées. L'encre qui s'efface disparaît d'elle-même quelques
secondes après que vous avez relevé le pointeur, sans rien à nettoyer au milieu
d'une phrase. La loupe et le flou fonctionnent aussi sur l'écran en direct :
agrandissez un détail pour que tout le monde le voie pendant l'appel, ou masquez
un nom qui n'aurait pas dû être là.

Un interrupteur rend les clics aux applications en dessous pendant que les
annotations restent à l'écran : vous continuez à travailler avec vos notes sous
les yeux. « Enregistrer » et « copier » capturent l'écran avec le dessin. Les
autres voient les annotations quand vous partagez l'écran entier ; une fenêtre
partagée seule est composée par macOS, et aucun calque ne peut s'y joindre.

<div align="center">
<img src="https://hop.tools/screens/fr/annotate.webp" width="480" alt="Hop – Dessiner sur l'écran">
</div>

→ [Draw on your screen](https://hop.tools/features/draw-on-screen/)

### Verrou clavier

Appuyez sur 1, 5 ou 15 minutes – ou ∞ – et tout le clavier cesse de répondre,
pour l'essuyer sans éteindre le Mac ni rabattre l'écran. Un cache explique ce
qui se passe et l'icône de la barre des menus devient un clavier. Quatre
sorties : le bouton du cache, le bouton du panneau, l'ouverture du panneau, ou
échap + maj maintenus cinq secondes. Une pression courte sur la touche d'alimentation
est avalée elle aussi ; la maintenir éteint toujours le Mac, car c'est le
matériel qui s'en charge.

<div align="center">
<img src="https://hop.tools/screens/fr/keyboard.webp" width="480" alt="Hop – Verrou clavier">
</div>

→ [Lock your Mac keyboard](https://hop.tools/features/keyboard-lock/)

### Test de débit

Une touche mesure la connexion avec le networkQuality de macOS, contre les serveurs d'Apple – descente, montée et réactivité, le dernier résultat restant dans la ligne.

<div align="center">
<img src="https://hop.tools/screens/fr/speed.webp" width="420" alt="Hop – Test de débit">
</div>

→ [Internet speed test for Mac](https://hop.tools/features/internet-speed-test/)

### L'icône de la barre des menus

L'icône porte de petites marques : le temps en cours, le mode sans veille, un rappel
qui a sonné, un point tant qu'un VPN est actif (orange s'il ne laisse plus rien
passer) et des flèches tant que les torrents bougent – en couleur ou en monochrome,
chacune désactivable. Les fenêtres de Hop apparaissent dans le Dock tant qu'elles sont
ouvertes, un clic en ramène une au lieu d'ouvrir le panneau, et l'icône s'en va avec
la dernière fenêtre.

### Thèmes, raccourcis et mode sans échec

Thèmes sombre et clair avec une texture de grain argentique, raccourcis globaux, lancement à l'ouverture de session et un mode sans échec qui sort l'app d'une boucle de plantages – le tout dans une seule fenêtre de réglages.

<div align="center">
<img src="https://hop.tools/screens/fr/settings.webp" width="480" alt="Hop – Réglages">
</div>

### VPN

Tous les VPN que votre Mac connaît, chacun avec son interrupteur, quel que soit
l'éditeur. Hop lit la liste directement dans les réglages système : un client
installé hier apparaît tout seul, un client supprimé disparaît. Rien à ajouter ni
à configurer ici, et pas de prise en charge éditeur par éditeur à attendre.

Connectez et déconnectez sans rien ouvrir. Tant qu'un tunnel tient, un petit point
s'allume dans le coin de l'icône de la barre des menus, à côté des autres voyants :
vert tant que quelque chose passe, orange quand le tunnel est actif mais que rien ne
revient par lui. Une connexion morte en silence cesse ainsi d'avoir l'air saine, et le
panneau indique la ligne concernée. Cliquez sur le nom et la fenêtre du VPN s'ouvre
quand vous en avez besoin, pour choisir un pays ou changer un réglage ; refermez-la
et Hop quitte de nouveau l'app, qui ne traîne donc jamais dans le Dock et la barre
des menus pour un interrupteur qu'on touche deux fois par semaine. La connexion
reste : le tunnel est tenu par le système, pas par l'app.

La ligne montre ce que le client rapporte lui-même : son nom et, entre
parenthèses, ce que la configuration ajoute, le plus souvent le pays. Hop ne
devine jamais le pays d'après l'adresse du serveur : le registre indique où la
plage est enregistrée, pas où se trouve la machine, et un mauvais pays affiché
avec aplomb est pire que pas de pays du tout.

Le point peut être désactivé dans les réglages : le module et ses interrupteurs fonctionnent très bien sans lui.

<div align="center">
<img src="https://hop.tools/screens/fr/vpn.webp" width="420" alt="Hop – Interrupteurs VPN">
</div>

→ [VPN switcher for Mac](https://hop.tools/features/vpn-switcher/)

### Blocage du trafic

Voyez quels programmes de votre Mac vont sur internet, et où – et bloquez n'importe lequel d'entre eux. Chaque programme qui se connecte apparaît avec les adresses qu'il a jointes. Un clic sur son nom coupe tout le programme du réseau ; ouvrez-le, et une seule adresse peut être bloquée à part – une vérification de licence, par exemple, pendant que le reste de son trafic passe. Une règle peut être fixée avant même qu'un programme se connecte : chaque application installée figure dans la liste, et une liste d'adresses chargée depuis un fichier (une par ligne, ou un fichier hosts) est bloquée pour tous les programmes à la fois. La ligne du panneau compte les blocages ; la fenêtre derrière garde le reste, et une ligne reste à sa place quand vous la changez.

Hop fait cela avec le filtre réseau que macOS fournit exactement pour ce travail, le même genre que LuLu et Little Snitch utilisent. La première fois, macOS vous demande de l'autoriser dans les réglages système. Le filtre décide au premier paquet d'une connexion et ne regarde jamais à l'intérieur : il bloque un serveur entier, jamais une seule page dessus, et Hop ne déchiffre rien. Si le filtre s'arrête un jour, internet continue de fonctionner – rien n'est bloqué avant son retour –, et désactiver le module arrête vos blocages, pas internet.

Le module est activé par défaut et reste discret : sans règle, tout passe. Demander pour les nouvelles connexions est un réglage – activé, une carte en haut à droite demande pour une connexion qu'aucune règle ne couvre, pour cette adresse ou tout le programme.

<div align="center">
<img src="https://hop.tools/screens/fr/network.webp" width="560" alt="Hop – blocage du trafic : programmes, leurs adresses, autorisé et bloqué">
</div>

→ [App firewall for Mac](https://hop.tools/features/app-firewall/)

### Apps

Une grille avec les programmes que vous ouvrez toute la journée, à un clic et
sans passer par le dossier Applications. Appuyez sur + et choisissez-les, ou
glissez-les depuis le Finder ; neuf par ligne, jusqu'à huit lignes.

Faites glisser une icône pour la déplacer : une ligne jaune montre entre quelles
deux icônes elle se posera et les autres s'écartent, comme sur un écran
d'accueil. Le bouton d'édition lance l'oscillation, chaque icône reçoit une ✕ et
la grille peut recevoir son propre nom ; on y coupe aussi les noms sous les
icônes, si vous reconnaissez vos apps au premier coup d'œil. Gardez autant de
grilles que vous voulez – le travail sur un espace, le reste sur un autre –
chacune avec ses apps.

Les grilles se créent et se suppriment là où vous rangez les modules : dans les
réglages ou dans le tableau des modules lui-même, où la ✕ de la pastille d'une
grille l'efface pour de bon. Une nouvelle grille démarre vide et le dit tant que
vous ne l'avez pas remplie.

<div align="center">
<img src="https://hop.tools/screens/fr/apps.webp" width="420" alt="Hop – Grille d'apps">
</div>

→ [App launcher for Mac](https://hop.tools/features/app-launcher/)

### Supprimer des apps

Déposez une app sur la ligne, ou choisissez-la dans la liste de tout ce qui est installé : elle part avec ce qu'elle a laissé dans une trentaine d'endroits – application support, caches, préférences, conteneurs, launch agents, modules, reçus et le reste. Chaque app de la liste indique son poids, le paquet et ses données séparément. Une app déjà à la corbeille est reconnue quand même : son identifiant vient du paquet qui s'y trouve, ou se déduit des restes qui le nomment.

Rien n'est effacé. Tout part à la corbeille, une erreur coûte donc une restauration et non un fichier, et ce que macOS refuse de rendre est nommé avec sa raison plutôt que passé sous silence.

<div align="center">
<img src="https://hop.tools/screens/fr/uninstall.webp" width="480" alt="Hop – Supprimer une app avec tout ce qu'elle a laissé">
</div>

Le même module fait le ménage sans rien supprimer : chaque app qui garde un cache, les plus grosses d'abord ; les installeurs restés dans Téléchargements, sur le bureau et dans Documents ; les données d'apps supprimées depuis longtemps ; et la corbeille avec sa taille. Une case prend toute une section. Ce qu'il laisse volontairement tranquille est listé aussi – un conteneur où cache et données partagent le même dossier, les vingt gigas d'une messagerie par exemple : seule cette app sait quelle moitié est jetable.

<div align="center">
<img src="https://hop.tools/screens/fr/clean.webp" width="480" alt="Hop – Vider caches, installeurs, restes et corbeille">
</div>

→ [Uninstall apps on your Mac](https://hop.tools/features/app-uninstaller/)

### Son

Choisit les appareils audio et règle leur volume. Seul ce microphone est coupé; les apps utilisant un autre microphone ne sont pas affectées

Enregistre jusqu’à 10 secondes. Arrêtez puis écoutez. L’extrait reste en mémoire jusqu’à la fermeture de cette fenêtre. Le choix par défaut suit les appareils sélectionnés dans macOS.

Démarrez le mixeur pour régler chaque app séparément. chaque entrée offre un gain jusqu’à 200%, une réduction du bruit et des graves. choisissez Hop Input dans votre app pour utiliser le mix traité. le mixeur reste actif après la fermeture de la fenêtre ; arrêtez-le pour libérer les entrées.

## Langues

Bahasa Indonesia, Deutsch, English, Español, Français, Italiano, Nederlands, Polski, Português, Türkçe, Tiếng Việt, Русский, Српски, עברית, العربية, فارسی, اردو, हिन्दी, ไทย, 한국어, 中文, 日本語 – l'app suit la langue de votre système dès
l'installation.

## Soutenir le projet

Hop est gratuit et le restera. S'il mérite sa place dans votre barre des menus, une
contribution volontaire aide à sortir de nouvelles fonctions et à peaufiner
celles qui existent : elle paie le temps que ça prend, rien d'autre.

**[→ Soutenir Hop](https://web.tribute.tg/d/Nvk)**

## Confidentialité – et pourquoi les autorisations sont sans risque

**Hop ne collecte rien. Ni maintenant, ni plus tard.** Pas de serveur à lui, pas
d'analytique, pas de télémétrie, pas de comptes, pas de rapports de plantage.
Chaque autorisation ci-dessous est demandée par macOS uniquement quand la
fonction qui en a besoin est utilisée, et elle sert exactement à ça – rien n'est
collecté au passage. Vous n'avez pas à me croire sur parole : l'app est open
source, le code qui collecterait n'existe tout simplement pas. Cherchez un SDK de
tracking ou un appel d'analytique dans ce dépôt : vous n'en trouverez aucun.

Tout tourne en local : pas de serveur, pas d'analytics, pas de compte. L'app
ne touche au réseau que pour vérifier les mises à jour, quand vous lancez le
test de débit intégré et – si vous activez le module torrent – pour
récupérer le moteur une seule fois et acheminer le trafic torrent lui-même.
Cette vérification des mises à jour envoie la version que vous utilisez, et
rien qui vous identifie, vous ou votre Mac. Les mises à jour et le moteur
torrent sont livrés sous forme d'archives signées et vérifiés avec une
signature Ed25519 avant l'installation.

Le badge `downloads` en haut additionne chaque téléchargement de chaque fichier
de version — les images disque Apple Silicon et Intel ainsi que les archives
zip. Chaque téléchargement compte : un Mac sur lequel cinq versions ont été
téléchargées à la main en vaut cinq, l'application y est arrivée cinq fois. Les
mises à jour automatiques n'y figurent pas, car le programme de mise à jour les
récupère sur hop.tools sans jamais toucher aux fichiers de version ; les
fichiers de signature qui accompagnent une archive zip non plus. Le comptage
est celui de GitHub, fichier par fichier, si bien que rien de vous n'est mesuré
pour l'obtenir : l'application n'envoie aucun identifiant et aucun journal de
ce site n'entre dans le chiffre.

## Autorisations

Hop ne demande une autorisation qu'au moment où la fonction concernée est
vraiment utilisée ; la fenêtre des réglages les liste toutes avec leur état :

- **microphone** – autorisez le microphone dans les réglages macOS pour mesurer son niveau

- **réseau – hop.tools** – chercher et télécharger les mises à jour,
  plus les deux outils optionnels (moteur torrent et archiveur 7-Zip)
- **réseau – torrents, test de débit** – trafic vers les autres pairs quand le
  module torrent est activé ; le test utilise networkQuality de macOS vers les
  serveurs d'Apple
- **accessibilité** – coller dans l'app en dessous, le gestionnaire de fenêtres
  et le verrou clavier
- **enregistrement de l'écran** – la reconnaissance de texte au cadrage d'une
  zone, les captures, la loupe et le flou du calque de dessin ; la pipette n'en
  a pas besoin
- **notifications** – l'alerte du minuteur et un torrent terminé
- **filtre réseau** – une fois, pour l'blocage du trafic : macOS vous demande d'autoriser le filtre de Hop dans les réglages système ; ce qu'il voit reste sur ce Mac
- **mot de passe administrateur** – une fois, pour le mode écran rabattu (pmset
  est réservé à root)
- **ouvrir à la session** – désactivé tant que vous ne l'activez pas

Rien n'est demandé pour un module que vous n'avez pas activé. La seule demande qui peut apparaître au lancement est le filtre réseau, une fois, après la mise à jour qui apporte l'blocage du trafic : ce module est activé par défaut. Pas d'analytique, pas de télémétrie, pas de compte, pas de rapport de
plantage : hop.tools n'est contacté que pour demander s'il existe une
version plus récente – et pour la télécharger, ou l'un des deux outils
optionnels, si vous acceptez. Tout le reste reste sur ce Mac : l'historique du
presse-papiers, le temps suivi, la liste de tâches, le texte reconnu, les
couleurs prélevées.

Chaque autorisation ci-dessus sert à faire fonctionner une fonction – et à rien
d'autre. Vous n'avez pas à me croire sur parole : Hop est open source, le code qui
collecterait n'existe tout simplement pas – lisez-le dans ce dépôt. La fenêtre
des réglages de l'app a une page « autorisations de l'app » avec la même
liste et l'état actuel de chacune.

La mise à jour vers 1.10.0 efface toutes les autorisations une fois et les
redemande. Une autorisation appartient à une signature, et celle de Hop a
changé quand Apple l'a signée : celles accordées à l'ancienne restaient dans la
liste sans plus fonctionner. À partir de 1.10.0 elles survivent à une mise à jour.

Site web : [hop.tools](https://hop.tools)

## Gratuit, et pourquoi

Hop est entièrement gratuit : pas d'essai, pas de version pro, pas d'achats
intégrés. Pas de publicité, pas de collecte de données, pas de comptes – il
n'y a rien à monétiser ni rien à vendre. C'est un projet personnel : j'ai créé
Hop pour moi, je l'utilise chaque jour et je le partage, tout simplement. S'il
vous est utile, faites-le passer. Et si vous voulez contribuer, il est
désormais possible de soutenir Hop – un simple cadeau, sans contrepartie.

## Compiler depuis les sources

Swift Package Manager, macOS 14+, aucune dépendance externe :

```bash
git clone https://github.com/antonyshakirov/hop.git
cd hop
swift build
./scripts/build-app.sh
```

Le workflow de développement, le pipeline de release et la spécification
comportementale se trouvent dans [docs/development.md](../development.md) et
[docs/spec.md](../spec.md).

## Soutenir le projet

Trois façons, toutes bienvenues :

- **[Soutenir Hop par une contribution](https://web.tribute.tg/d/Nvk)** – elle va
  droit dans les nouvelles fonctions et les correctifs. Volontaire, sans
  contrepartie, rien derrière un paywall : chaque module est le même pour tous.
- **[Mettre une étoile au dépôt](https://github.com/antonyshakirov/hop/stargazers)** –
  c'est par les étoiles que les autres le trouvent.
- **[Ouvrir une issue](https://github.com/antonyshakirov/hop/issues)** – un
  rapport de bug ou une idée valent autant.

## Auteur et licence

Créé par [Anton Shakirov](https://www.antonshakirov.com/en). Publié sous
[licence MIT](../../LICENSE) : utilisez et modifiez librement, conservez la
mention de copyright – présenter l'app comme votre propre travail est une
violation de la licence.
