# Fonti primarie e confini delle indicazioni

Raccolta: 17 dicembre 2026. Per Sculta il riferimento è il **tag v0.4.7**, non `main`. I collegamenti Godot `stable` sono mobili: seleziona la minor release effettivamente installata prima di intervenire sul gioco. Le fonti documentano comandi e concetti, non provano che gli esempi locali siano stati eseguiti.

## Sculta · CLI nativa

- **S1** [Release v0.4.7](https://github.com/wrong-nebula/sculta/releases/tag/v0.4.7) · binari nativi e cambiamenti della release. In caso di installazione manuale a cura dell'utente, confrontare con il checksum ufficiale. Nessun download automatico nella skill.
- **S2** [Language, units, and formats](https://github.com/wrong-nebula/sculta/blob/v0.4.7/docs/reference/language-and-formats.md) · sezioni Coordinate system, Group origins, Invariant metrics e What survives a GLB round trip. Origine della trasformazione `(x,z,-y)`, regole di `loft`, `revolve`, `pivot`, perdite di dati e limiti di import.
- **S3** [CLI reference](https://github.com/wrong-nebula/sculta/blob/v0.4.7/docs/reference/cli.md) · `eval`, `render --camera`, profili di lint, codici d'uscita e differenza tra CLI nativa e WASM. `inspect` è richiesto qui, non si usa il wrapper web.
- **S4** [Implementazione CLI nativa](https://github.com/wrong-nebula/sculta/blob/v0.4.7/crates/sculta-cli/src/main.rs) · `command_usage`, ramo `inspect`, analisi opzioni, emissione di `lint` e `--json`. `parts` viene aggiunto nel caso multinodo. `--out` divide per virgole; `--no-fs` limita gli import dello script, non la lettura del sorgente o le uscite CLI.
- **S5** [MeshInvariants](https://github.com/wrong-nebula/sculta/blob/v0.4.7/crates/sculta-core/src/invariants.rs) · nomi dei campi, significato di watertight, winding, triangoli e anomalie. Il validatore usa un sottoinsieme per il GLB riletto, non una seconda implementazione dell'algoritmo.
- **S6** [Skill upstream della release](https://github.com/wrong-nebula/sculta/blob/v0.4.7/SKILL.md) e testo `---.txt` fornito dall'utente · prefissi locali, macro, materiali e criteri CSG. La raccomandazione upstream di preferire MCP **non** è adottata. In caso di firme ambigue usare `spec` del binario e i documenti del tag, non esempi della versione di sviluppo.

## Godot e interoperabilità

- **G1** [Model export considerations](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/model_export_considerations.html) e [import configuration](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/import_configuration.html) · convenzioni degli asset e importazione.
- **G2** [Collision shapes 3D](https://docs.godotengine.org/en/stable/tutorials/physics/collision_shapes_3d.html) e [suffissi dei nodi](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/node_type_customization.html) · separazione visuale/fisica, primitive e limiti delle mesh concave.
- **G3** [StandardMaterial3D e ORMMaterial3D](https://docs.godotengine.org/en/stable/tutorials/3d/standard_material_3d.html) · modalità di ombreggiatura, roughness, mappe, trasparenza ed emissione.
- **G4** [Mesh LOD, documento sorgente 4.4](https://github.com/godotengine/godot-docs/blob/4.4/tutorials/3d/mesh_lod.rst) · generazione all'import, metrica in spazio schermo, confronto wireframe e LOD per MultiMesh.
- **G5** [Visibility ranges / HLOD](https://docs.godotengine.org/en/stable/tutorials/3d/visibility_ranges.html) · sostituzione di gruppi e differenza rispetto a LOD di una mesh.
- **G6** [Using MultiMesh](https://github.com/godotengine/godot-docs/blob/master/tutorials/performance/using_multimesh.rst) e [optimizing 3D performance](https://github.com/godotengine/godot-docs/blob/master/tutorials/performance/optimizing_3d_performance.rst) · visibilità di gruppo e costi di rendering. Pagine del ramo di sviluppo, non vincolo API per una minor specifica.
- **G7** [Command line tutorial](https://docs.godotengine.org/en/stable/tutorials/editor/command_line_tutorial.html) e [OS](https://docs.godotengine.org/en/stable/classes/class_os.html) · `--headless`, `--import`, `--script`, separatore `--` e argomenti utente.
- **G8** [Transform3D, XML 4.4-stable](https://github.com/godotengine/godot/blob/4.4-stable/doc/classes/Transform3D.xml) e [AABB](https://docs.godotengine.org/en/stable/classes/class_aabb.html) · ordine di composizione `Transform3D * AABB` e trasformazioni dei nodi.
- **G9** [MeshInstance3D](https://docs.godotengine.org/en/stable/classes/class_meshinstance3d.html) · lettura della mesh e materiale attivo per superficie.
- **G10** [Importing 3D scenes](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/index.html) · panoramica delle risorse e delle opzioni d'importazione.
- **K1** [Khronos, glTF 2.0 Specification](https://registry.khronos.org/glTF/specs/2.0/glTF-2.0.html) · riferimento normativo per coordinate, trasformazioni, primitive e PBR metallic-roughness. Il fatto che il formato preveda una funzione non implica che ogni importer la implementi.

## Principi di modellazione e art direction

- **A1** [Riot Games, Clarity in League](https://www.leagueoflegends.com/en-us/news/dev/clarity-in-league/) · sezioni Silhouettes, Abilities e Maps. Gerarchia, carattere primario stabile, corrispondenza tra indizi e gioco. L'estensione ai prop è una proposta della skill.
- **A2** [Joel Burgess e Nathan Purkeypile, Fallout 4’s Modular Level Design, GDC 2016](https://gdcvault.com/play/1023202/-Fallout-4-s-Modular) · descrizione ufficiale su kit e iterazione del level design.
- **A3** [Jason Mitchell, Stylization with a Purpose, GDC 2008](https://gdcvault.com/play/279/Stylization-with-a-Purpose-The) · riferimento per approfondire la resa illustrativa.
- **A4** [Junya C. Motomura, GuiltyGearXrd’s Art Style, GDC 2015](https://gdcvault.com/play/1022031/GuiltyGearXrd-s-Art-Style-The) · passaggio tra disegno 2D e resa 3D. A2–A4 sono rimandi alle schede/descrizioni, non attestazioni di visione integrale né repliche di tecniche proprietarie.
- **B1** Blender Manual, [Bevel](https://docs.blender.org/manual/en/latest/modeling/modifiers/generate/bevel.html) e [Weighted Normal](https://docs.blender.org/manual/en/latest/modeling/modifiers/normals/weighted_normal.html) · distinguere geometria da normali di shading.
- **B2** [Editing UVs](https://docs.blender.org/manual/en/latest/modeling/meshes/uv/editing.html) · distribuzione, orientamento, distorsione e densità UV.
- **B3** [Render Baking](https://docs.blender.org/manual/en/latest/render/cycles/baking.html) · approfondimento esterno su proiezione e bake. Nessun requisito di eseguire Blender nella skill.

## Come leggere queste citazioni

Per Sculta sono stati consultati la documentazione e i rami rilevanti dei sorgenti del tag. Per Godot si è fatto riferimento anche alle pagine e agli estratti ufficiali disponibili, con verifica specifica dell'operatore AABB e della guida mesh LOD 4.4. Le schede GDC e i manuali collegati sono riferimenti tecnici e approfondimenti, non prove di compatibilità con un particolare PC. Formule geometriche, palette, tolleranze, profili artistici, disegni e contratti della suite sono costruzioni di questo pacchetto. Non sono limiti universali né benchmark degli autori citati.
