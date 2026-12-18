# Verifiche prima della distribuzione · 17 dicembre 2026

Questa nota riguarda la confezione iniziale, non le future revisioni locali.

## Eseguito nella sandbox

- Letti come UTF-8 i testi generati. Controllati front matter YAML della skill, corrispondenza fra identificatore e cartella, presenza dei campi, validità dei JSON ed esempi JSON in Markdown.
- Controllato il bilanciamento elementare dei delimitatori dei sorgenti e script. Non è un parser di PowerShell, GDScript o Sculta-Pipe.
- Confrontati i dieci nomi di esempio con il manifesto. Un controllo analitico indipendente in Python ha ricavato dai parametri dei sorgenti gli ingombri nominali, la quota inferiore, i 36 nomi di parti pubbliche e le tre origini richieste. Tutti coerenti con `targets.json`. Per questo calcolo si assumono raggi nominali, raccordi e asole che non cambiano gli estremi; non è stata prodotta né ispezionata una mesh. La discretizzazione, la sintassi effettiva nella CLI e la gerarchia importata richiedono le prove successive.
- Verificato e osservato il PNG illustrativo 1680 × 1300. L'illustrazione rappresenta idee di stile, non una convalida di `beacon.sculta`.

## Non eseguito nella sandbox

Nessun binario PowerShell, Sculta o Godot è risultato reperibile con la ricerca degli eseguibili nel PATH. Non si può dedurne che non siano installati altrove. Non sono stati eseguiti i parser nativi, i test di export, il lint di Sculta, il render 3D, l'import di Godot o una prova sul dispositivo di gioco. Nessuna installazione e nessuna modifica alla skill attiva.

Per verificare sul PC di destinazione segui [i test locali](README.md) iniziando da `crate` e `door`. Prima di pubblicare conserva il risultato effettivo e completa il [rapporto visivo e di gioco](../templates/review.md). Se la CLI differisce da 0.4.7, il controllo di versione si ferma di proposito.
