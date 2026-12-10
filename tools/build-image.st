"Charge AXΨL dans l'image en cours et l'enregistre.
Utilisé par la CI (.github/workflows/tests.yml, job image) :
  ./pharo AXPL.image st --quit tools/build-image.st
La variable d'environnement AXPL_REPO donne le dossier du dépôt."
| repo |
repo := Smalltalk os environment at: 'AXPL_REPO'.
[ Metacello new
    baseline: 'AXPL';
    repository: 'tonel://' , repo , '/src';
    onConflict: [ :ex | ex useIncoming ];
    onUpgrade: [ :ex | ex useIncoming ];
    load ] on: Warning do: [ :w | w resume ].
Stdio stdout nextPutAll: 'AXΨL chargé'; lf; flush.
Smalltalk snapshot: true andQuit: true.
