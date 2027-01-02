# Rendu — SmartHotel AI

**Étudiante : Emna Mkhinini**  
**Projet : Déploiement IA sur AWS Academy**  
**Thème final : concierge intelligent du Tunis Marriott Hotel**  
**Dépôt :** [smarthotel-ai](https://github.com/emna-mkhinini/smarthotel-ai)  
**Date de rédaction :** 2 janvier 2027

SmartHotel AI est un projet étudiant indépendant, non affilié à Marriott. Il répond aux questions à partir d'une base documentaire issue du site officiel de l'hôtel. Il ne réalise pas de réservations. Les premiers essais RAG ont utilisé un hôtel fictif; les mesures de ces essais sont distinguées des tests sur les données réelles. Les deux modèles GGUF versionnés sont fournis par l'enseignant (voie B), et non entraînés personnellement sur les données Marriott.

## 1. Lab 4 — Infrastructure CloudFormation

La pile `llm-lab` est active (`UPDATE_COMPLETE`). Le serveur héberge Docker Compose, Ollama et l'API FastAPI. La capture suivante montre la pile et l'état du service. La seconde capture montre la sortie `Outputs`, relevée le 2 janvier 2027 : l'identifiant de l'instance et l'adresse de l'interface. La capture de l'interface au moment de la création initiale n'est pas disponible; l'interface en service est présentée à la section 8.


**État de la pile et de l’API**

![État de la pile et de l’API](captures/01-cloudformation.png)

**Sorties de la pile : InstanceId et Url**

![Sorties de la pile : InstanceId et Url](captures/44-cloudformation-outputs.png)

## 2. Lab 5 — Intégration et déploiement continus

Le pipeline GitHub Actions exécute les tests avant le déploiement, construit l'image Docker, la publie dans ECR et déploie l'application sur EC2. Le commit `3af95bd` a été déployé avec succès. Le blocage du déploiement sur échec de test a été vérifié avec le commit `719cb22` : la limite de taille des messages, portée à 400 000 caractères, fait échouer le job `test`, et `deploy` est ignoré. Le commit `542f364` rétablit la limite de 4 000 et le pipeline repasse au vert. Un second blocage est présenté à la section 8.


**Pipeline réussi : tests et déploiement**

![Pipeline réussi : tests et déploiement](captures/02-cicd.png)


**Workflow #6 : test échoué, déploiement ignoré**

![Workflow #6 : test échoué, déploiement ignoré](captures/43-lab5-test-rouge.png)

## 3. Lab 6 — Modèle affiné

Importation du modèle EPS fourni par le professeur, puis comparaison sur cinq questions EPS (et non hôtelières).

| Modèle | Rappel moyen | Rappel > 80 % | Débit | Durée |
|---|---:|---:|---:|---:|
| llama3.2:3b | 40,7 % | 0/5 | 3 tokens/s | 150 s |
| eps-assistant | 100 % | 5/5 | 3 tokens/s | 89 s |

Le modèle affiné améliore le rappel sur ce petit jeu de test. Il reste susceptible de produire des réponses incorrectes, en particulier hors de son domaine. Le pipeline conserve le modèle après mise à jour de l'application.


**Importation du modèle dans Ollama**

![Importation du modèle dans Ollama](captures/03-ollama.png)


**API : modèle affiné prêt**

![API : modèle affiné prêt](captures/04-affine-actif.png)


**Résultats mesurés avant et après fine-tuning**

![Résultats mesurés avant et après fine-tuning](captures/05-evaluation-eps.png)


**Limites du modèle EPS avec le prompt hôtelier**

![Limites du modèle EPS avec le prompt hôtelier](captures/06-limites.png)


**Conservation du modèle après CI/CD**

![Conservation du modèle après CI/CD](captures/07-modele-conserve.png)

## 4. Lab 7 — RAG

Le modèle d'embedding `bge-m3` est installé. La base de l'enseignant (53 passages) a été remplacée par une base de démonstration SmartHotel, puis par les informations du Tunis Marriott Hotel.


**Activation initiale du RAG sur 53 passages EPS**

![Activation initiale du RAG sur 53 passages EPS](captures/08-rag-init.png)


**Réponses et sources sur les données fictives**

![Réponses et sources sur les données fictives](captures/09-sources-hotel.png)


**Recherche documentaire : tarif de la chambre double fictive**

![Recherche documentaire : tarif de la chambre double fictive](captures/10-recherche-tarif.png)


**Recherche documentaire : horaires de la piscine fictive**

![Recherche documentaire : horaires de la piscine fictive](captures/11-recherche-piscine.png)


**Recherche hors domaine : passages peu pertinents**

![Recherche hors domaine : passages peu pertinents](captures/12-hors-domaine.png)

### Comparaison des quatre configurations (cinq questions sur l'hôtel fictif)

| Modèle | RAG | Rappel moyen | Rappel > 80 % | Durée totale |
|---|---|---:|---:|---:|
| llama3.2:3b | Non | 14 % | 0/5 | 269 s |
| llama3.2:3b | Oui | 90 % | 3/5 | 97 s |
| eps-assistant | Non | 23 % | 0/5 | 52 s |
| eps-assistant | Oui | 85 % | 3/5 | 92 s |

Le gain du RAG est de 76 points pour Llama et 62 points pour EPS. Le rappel n'est pas une mesure exhaustive de l'exactitude. Ces chiffres ne constituent pas une évaluation du modèle final sur les données Marriott.


**Évaluation Llama avec et sans RAG**

![Évaluation Llama avec et sans RAG](captures/13-evaluation-llama.png)


**Évaluation EPS avec et sans RAG**

![Évaluation EPS avec et sans RAG](captures/14-evaluation-affine.png)

### Actualisation sans réentraînement

Une soirée musicale fictive a été ajoutée à la base de démonstration. Après mise à jour, la réponse retrouve la date, les horaires et le passage 26. Cet événement ne concerne pas l'hôtel réel et n'est pas présenté comme un événement Marriott.


**Avant actualisation : information absente**

![Avant actualisation : information absente](captures/15-avant-actualisation.png)


**Après actualisation : nouvelle information retrouvée**

![Après actualisation : nouvelle information retrouvée](captures/16-apres-actualisation.png)

## 5. Évaluation — Registre S3 et modèle v1 (parties 1 à 5)

Le bucket `llm-lab-modeles-115345364139` est versionné. Le modèle v1 (1,9 Gio) est publié sous `eps-assistant/v1/model.gguf`. Le fichier `deploy/modele.env` décrit le modèle; `deploy/deployer_modele.sh` le télécharge, vérifie SHA-256 et le crée dans Ollama si nécessaire. Le pipeline redémarre l'application et vérifie la version et le modèle actif.


**Versionnement S3 activé**

![Versionnement S3 activé](captures/17-s3-versionnage.png)


**Vérification de l’empreinte v1**

![Vérification de l’empreinte v1](captures/18-v1-sha.png)


**Publication v1 dans S3**

![Publication v1 dans S3](captures/19-v1-s3.png)


**Configuration du modèle versionné**

![Configuration du modèle versionné](captures/20-modele-env.png)


**Pipeline v1 réussi après correction**

![Pipeline v1 réussi après correction](captures/21-pipeline-v1.png)


**API et Ollama : eps-assistant:v1 prêt**

![API et Ollama : eps-assistant:v1 prêt](captures/22-v1-actif.png)

Le premier téléchargement automatique de v1 a eu lieu pendant le workflow #13 (commit `a2d5469`) : téléchargement depuis S3, empreinte `OK`, puis création dans Ollama, en 41 s. Ce workflow a ensuite échoué à l'étape de vérification (section 7). Le workflow #14 a donc trouvé v1 déjà présent. L'API confirme le modèle versionné en service. L'en-tête web avec `eps-assistant:v1` a été capturé plus tard, lors de la bascule directe (section 11).

**Premier téléchargement automatique de v1 : SHA-256 OK**

![Premier téléchargement automatique de v1 : SHA-256 OK](captures/42-v1-premier-telechargement.png)

### Questions de lecture du script (partie 4)

1. Le modèle déjà installé est réutilisé pour éviter un transfert volumineux et accélérer le rollback.
2. Si le SHA-256 du nouveau téléchargement est incorrect, le script s'arrête avant de modifier `.env`. Le fichier temporaire est nettoyé par le `trap`.
3. Le tag `:v1` identifie précisément la version et permet de conserver plusieurs modèles côte à côte.

## 6. Évaluation — Modèle v2 et rollback (parties 6 et 7)

Voie B : deuxième modèle fourni par l'enseignant, `mon-assistant:v2`. Le prompt et le RAG restent adaptés à l'hôtel. Les deux objets de 1,9 Gio sont conservés dans S3.


**Deux versions présentes dans le registre**

![Deux versions présentes dans le registre](captures/23-deux-modeles-s3.png)


**Premier déploiement v2 : téléchargement et SHA-256 OK**

![Premier déploiement v2 : téléchargement et SHA-256 OK](captures/24-v2-premier-deploiement.png)


**Vérification API et modèles Ollama**

![Vérification API et modèles Ollama](captures/25-v2-actif.png)


**Relance réussie du workflow #14**

![Relance réussie du workflow #14](captures/26-rollback-run.png)


**Retour v1 sans nouveau téléchargement**

![Retour v1 sans nouveau téléchargement](captures/27-rollback-cache.png)


**Confirmation : 9323d73 et eps-assistant:v1 en service**

![Confirmation : 9323d73 et eps-assistant:v1 en service](captures/28-rollback-verification.png)


**Retour v2 avec réutilisation du modèle**

![Retour v2 avec réutilisation du modèle](captures/29-retour-v2.png)


**Confirmation : 3e88c42 et mon-assistant:v2 en service**

![Confirmation : 3e88c42 et mon-assistant:v2 en service](captures/30-retour-v2-verification.png)

Le retour à v1 s'effectue par relance du workflow #14 (29 s). Le retour final à v2 est démontré par le workflow #19, et non par une nouvelle relance du #15. Ce choix conserve l'interface finale personnalisée. Les premières vérifications ont parfois rencontré un JSON vide pendant le redémarrage; une tentative suivante a réussi.

## 7. Difficulté technique et correction du pipeline

Le workflow #13 échouait après modification du pipeline. L'étape de redémarrage de l'application a été rétablie; le workflow #14 a réussi. Le contrôle de l'API utilise le JSON et vérifie le commit et le modèle attendus.


**Échec du workflow #13**

![Échec du workflow #13](captures/31-pipeline-echec.png)

## 8. Interface personnalisée et tests

L'interface finale présente une palette verte et dorée, un bandeau, un logo, des bulles arrondies, un accueil, des questions suggérées et une mention de non-affiliation à Marriott. Le test `test_page_accueil` vérifie le titre de la page. Dans notre réalisation, le test a été modifié avant le titre, contrairement à l'ordre suggéré dans le guide; le résultat démontre néanmoins le blocage du déploiement lors d'une incohérence.


**Interface SmartHotel avant personnalisation finale Marriott**

![Interface SmartHotel avant personnalisation finale Marriott](captures/32-interface-avant.png)


**Workflow #18 : test échoué, déploiement bloqué**

![Workflow #18 : test échoué, déploiement bloqué](captures/33-test-rouge.png)


**Journal : un test échoué, onze réussis**

![Journal : un test échoué, onze réussis](captures/34-test-log.png)


**Workflow #19 : tests et déploiement réussis**

![Workflow #19 : tests et déploiement réussis](captures/35-test-vert.png)


**Interface finale avec mon-assistant:v2 et RAG prêt**

![Interface finale avec mon-assistant:v2 et RAG prêt](captures/36-interface-finale.png)

## 9. Questions de synthèse

**1. Pourquoi le fichier du modèle n'est-il pas dans Git ?** Le GGUF est volumineux (environ 1,9 Gio). S3 stocke le binaire; Git conserve le code et `deploy/modele.env` (nom, version, URI S3, SHA-256 et prompt système).

**2. À quoi sert SHA-256 ?** L'empreinte attendue est comparée à celle du fichier téléchargé. Une différence arrête le déploiement avant modification de `.env`. Si un tag existe déjà localement, notre script le réutilise sans revérifier l'objet distant; il faut donc traiter les versions publiées comme immuables.

**3. Pourquoi une URL présignée pour Colab ?** Elle autorise temporairement l'envoi d'un objet déterminé vers S3 sans communiquer les clés AWS au notebook. Le lien doit rester confidentiel pendant sa validité. Cette technique est expliquée dans le notebook; nous avons choisi la voie B et n'avons pas effectué d'envoi depuis Colab.

**4. Pourquoi versionner le bucket malgré les chemins v1/v2 ?** Les chemins identifient les versions fonctionnelles; le versionnement S3 conserve les versions successives d'un même objet, notamment en cas d'écrasement ou de suppression ordinaire, et permet une récupération si les permissions et la rétention le permettent.

**5. Pourquoi le rollback est-il rapide ?** Le modèle v1 est déjà dans Ollama, sans nouveau transfert de 1,9 Gio. Avec vingt versions, prévoir une politique de rétention dans S3 et de nettoyage du cache Ollama, en conservant les versions nécessaires au retour arrière et en tenant compte de la capacité du disque.

## 10. Validation finale — Hôtel réel

La base de connaissances finale concerne le Tunis Marriott Hotel. Les sources déclarées sont les pages officielles [présentation](https://www.marriott.com/fr/hotels/tunmc-tunis-marriott-hotel/overview/), [chambres](https://www.marriott.com/fr/hotels/tunmc-tunis-marriott-hotel/rooms/) et [restaurants](https://www.marriott.com/fr/hotels/tunmc-tunis-marriott-hotel/dining/). Les données de simulation antérieures sont à exclure de la base finale. Les tarifs des chambres ne sont pas fixes.


**Base documentaire déployée dans le conteneur**

![Base documentaire déployée dans le conteneur](captures/37-base-reelle.png)


**Test initial : check-in incorrect**

![Test initial : check-in incorrect](captures/38-avant-correction.png)


**Tests : restaurant et adresse**

![Tests : restaurant et adresse](captures/39-test-resto-adresse.png)


**Tests : check-in corrigé et nombre de chambres**

![Tests : check-in corrigé et nombre de chambres](captures/40-test-checkin-chambres.png)


**Tests : navette et petit-déjeuner**

![Tests : navette et petit-déjeuner](captures/41-test-navette-petit-dejeuner.png)

**Navette après correction de la base documentaire**

![Navette après correction de la base documentaire](captures/45-test-navette-corrigee.png)

| Question | Réponse principale observée | Meilleur score |
|---|---|---:|
| L'Onzième Grill | 19h–23h30 | 0,76 |
| Adresse | Centre Urbain Nord, Zohra Faiza, 1082 Tunis | 0,62 |
| Check-in | 15h | 0,74 |
| Nombre de chambres et suites | 199 | 0,61 |
| Navette | 55 DT par trajet | 0,73 |
| Petit-déjeuner | Payant | 0,74 |

**Limite :** la réponse sur la navette a ajouté des coordonnées non confirmées; elles ne figurent pas dans la base documentaire. Le passage sur la navette a ensuite été complété avec le numéro de l'hôtel (commit `ccde577`). Lors d'un nouveau test, la réponse donne 55 DT et le numéro de la base, sans coordonnées ajoutées. Un seul essai ne garantit pas toutes les réponses. Les scores de similarité ne garantissent pas la vérité de chaque phrase. Les six réponses sont des observations du chatbot; la base complète et les conditions tarifaires doivent rester vérifiables sur le site officiel.

## 11. Bonus A — Bascule directe entre v1 et v2

L'API renvoie le nom du modèle dans l'en-tête `X-Modele`, et l'interface l'affiche sous chaque réponse. Les profils `deploy/v1.env` et `deploy/v2.env` décrivent les deux modèles, avec le même prompt hôtelier. Le script `deploy/deployer_modele.sh` accepte un profil en argument; sans argument, il lit toujours `deploy/modele.env`.

```bash
bash deploy/deployer_modele.sh deploy/v1.env && (cd /opt/llm && docker compose up -d --no-build)
```

Les deux modèles étaient déjà dans Ollama : aucun téléchargement n'a eu lieu et le conteneur de l'application a redémarré en 1,1 s (v1) et 1,3 s (v2). Il faut ensuite attendre le calcul de l'index du RAG. Les commandes ont été lancées depuis le dossier de travail du runner, qui contient la dernière version du dépôt.

**Bascule vers v1 puis vers v2 depuis l'instance**

![Bascule vers v1 puis vers v2 depuis l'instance](captures/46-bascule-directe.png)

**Réponse signée mon-assistant:v2**

![Réponse signée mon-assistant:v2](captures/47-reponse-signee-v2.png)

**Même question, réponse signée eps-assistant:v1**

![Même question, réponse signée eps-assistant:v1](captures/48-reponse-signee-v1.png)

Les deux réponses sont identiques et s'appuient sur les mêmes passages : sur cette question, l'information vient du RAG et non du modèle.

**Quel modèle était en service après le commit suivant ?** v1 était actif par bascule directe (dernière capture). Le commit `ff5d1bf` a modifié seulement `RENDU.md` et les captures. Après le pipeline, `mon-assistant:v2` était de nouveau en service : le job `deploy` relit `deploy/modele.env`, qui décrit toujours v2, et réécrit le fichier `.env` de l'instance. L'étape « Vérifier la version et le modèle » a réussi; elle échoue si le modèle actif n'est pas celui de `deploy/modele.env`.

**Pourquoi préférer la bascule par commit en production ?** Le commit garde une trace (auteur, date, modèle), passe par les tests et le contrôle du pipeline, et peut être rejoué pour un retour arrière. La bascule directe modifie seulement le fichier `.env` de l'instance : Git ne la connaît pas, et le déploiement suivant l'écrase. Elle reste utile pour une démonstration ou une comparaison rapide.

## 12. État du rendu

Le travail technique est démontré par les captures disponibles, avec les réserves de preuve signalées aux sections 1 et 3 (interface à la création initiale, en-tête web du Lab 6). Le bonus A (bascule directe) est présenté à la section 11. Le bonus B (fine-tuning personnel sur Colab) n'est pas revendiqué. Les sources et consignes de référence sont dans le [guide officiel d'évaluation](https://github.com/nevermind78/llm-lab/blob/main/docs/evaluation/README.md).
