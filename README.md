# CV as Code – Nathaël VIGNE

Ce projet permet de générer un CV au format PDF à partir d'un fichier Markdown (`cv.md`) grâce à un pipeline automatisé utilisant **Pandoc** et **WeasyPrint**, le tout encapsulé dans un environnement conteneurisé **Docker** avec intégration **GitHub Actions**.

## Instructions de compilation locale

Pour compiler le projet localement, assurez-vous d'avoir installé Docker.

### 1. Construction de l'image Docker
Cette commande prépare l'environnement de build en installant toutes les dépendances requises (Pandoc, WeasyPrint et les bibliothèques système) :
```bash
docker build -t cv-builder .
```

### 2. Génération du PDF via Docker
Cette commande exécute le conteneur Docker en montant le répertoire courant. Le fichier `cv.pdf` compilé apparaîtra directement dans votre répertoire local. 

> [!IMPORTANT]
> Assurez-vous que **Docker Desktop** est démarré sur votre machine. Si vous rencontrez l'erreur `failed to connect to the docker API`, lancez l'application Docker Desktop et attendez qu'elle soit active.

Selon votre terminal, utilisez la commande appropriée :
```bash
# Pour Linux, macOS, Git Bash et WSL
docker run --rm -v "$(pwd)":/cv cv-builder

# Pour Windows (PowerShell)
docker run --rm -v "${PWD}:/cv" cv-builder
```

### 3. Compilation locale (hors Docker)
Si vous disposez de Pandoc, WeasyPrint et de Make installés directement sur votre système hôte, vous pouvez générer le PDF avec :
```bash
make build
```

Pour supprimer le PDF généré :
```bash
make clean
```

---

## Arsenal IA

Ce projet a été entièrement conçu et généré à l'aide des technologies d'intelligence artificielle suivantes :
- **Gemini 3.5 Flash** : Modèle de langage utilisé pour l'orchestration du projet, la rédaction des configurations, l'optimisation sémantique du CSS et la structuration globale du code.
- **Outils Agentiques Antigravity** : Moteur d'exécution ayant permis l'automatisation des tests d'intégration locale et la validation des fichiers.

---

## Ingénierie de Prompt – CSS & WeasyPrint

WeasyPrint est un moteur de rendu HTML vers PDF basé sur CSS qui possède des particularités strictes par rapport aux navigateurs web modernes. Pour garantir un rendu parfait ("pixel-perfect"), la feuille de style respecte les contraintes suivantes :

1. **Règles `@page` dédiées à WeasyPrint** : Utilisation de `@page` pour définir le format standard de la feuille (`size: A4`) et des marges uniformes de `2cm`.
2. **Utilisation exclusive de variables CSS** : Toutes les dimensions, couleurs, polices et espacements sont centralisés dans des variables sous la pseudo-classe `:root`. Cela permet une maintenance aisée et évite toute valeur codée en dur dans le corps du style.
3. **Optimisation Flexbox pour WeasyPrint** :
   - Évitement de la propriété shorthand `gap` (qui peut générer des erreurs de positionnement sur certaines versions de WeasyPrint). Les espacements sont gérés via des marges (`margin-bottom` ou `padding`).
   - Utilisation de structures Flexbox simples à deux colonnes sans imbrication complexe pour éviter les comportements indéterminés de rendu PDF.
4. **Contrôle des sauts de page** : Application systématique de `page-break-inside: avoid` sur les éléments clés (sections, titres, éléments de liste) afin d'empêcher qu'un bloc de texte ne soit tronqué de manière inesthétique à cheval sur deux pages.
5. **Importation de polices distantes** : Intégration de polices professionnelles d'impression (Inter et Outfit) via `@import` depuis Google Fonts.

---

## Analyse Critique & Débogage

L'utilisation conjointe de Pandoc et WeasyPrint présente plusieurs pièges classiques résolus dans cette implémentation :

### 1. Marges `@page` ignorées ou rognées
- **Problème** : Si le conteneur principal dépasse `100%` de hauteur ou largeur en combinant des bordures et du padding sans `box-sizing: border-box`, WeasyPrint pousse le contenu en dehors de la zone imprimable, tronquant les bords ou créant des pages blanches indésirables.
- **Solution** : Utilisation stricte de `box-sizing: border-box` sur tous les blocs de mise en page et calcul précis de la hauteur disponible (`297mm - 40mm` de marges, soit `257mm`).

### 2. Polices Web non chargées
- **Problème** : WeasyPrint peut échouer à résoudre les polices Google Fonts importées en HTTPS s'il ne dispose pas de certificats SSL locaux à jour ou d'une bibliothèque réseau compatible dans le conteneur.
- **Solution** : Installation de `ca-certificates` et des bibliothèques système de rendu de texte (`fontconfig`, `fonts-liberation`) dans le `Dockerfile` pour permettre à Cairo et Pango de mapper correctement les polices système de secours en cas de problème réseau.

### 3. Sauts de page erratiques avec Flexbox
- **Problème** : Les conteneurs flexibles s'étendant sur plusieurs pages physiques sont souvent mal gérés par WeasyPrint, provoquant des superpositions de texte.
- **Solution** : Structurer le document pour qu'il tienne sur une seule page A4 à l'aide de tailles de police compactes et forcer l'interdiction de coupure sur les sous-sections (`page-break-inside: avoid`).

### 4. Conflit de dépendances graphiques (Alpine vs Debian-slim)
- **Problème** : Weasyprint dépend fortement de Pango et Cairo (liaisons C via CFFI). L'utilisation d'une image de base Alpine Linux (`alpine`) requiert la compilation manuelle de nombreuses dépendances C, menant à des erreurs de build complexes ou à des rendus de texte flous en l'absence de polices standards.
- **Solution** : Utilisation d'une image de base `python:3.11-slim` basée sur Debian, permettant d'installer des paquets système précompilés et stables via `apt`.
