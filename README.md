# SmartHotel AI — concierge intelligent du Tunis Marriott Hotel

Projet de déploiement IA sur AWS Academy, réalisé par **Emna Mkhinini**. Enseignant : Monsieur Abdallah Khemais. Année universitaire 2026–2027.

**[Lire le rendu : RENDU.md](RENDU.md)**

SmartHotel AI répond aux questions sur l'hôtel à partir d'une base documentaire et affiche ses sources. C'est un projet étudiant, non affilié à Marriott : les informations sont à confirmer sur marriott.com.

![Interface de SmartHotel AI](captures/36-interface-finale.png)

| Élément | Réalisation |
| --- | --- |
| Application | API FastAPI et interface web, Ollama, Docker Compose sur EC2 |
| RAG | `bge-m3`, 19 passages dans [`app/connaissances.md`](app/connaissances.md) |
| Modèles | `smarthotel-marriott:v2`, entraîné sur les données de l'hôtel, en service ; `eps-assistant:v1` et `mon-assistant:v2`, fournis par l'enseignant (voie B) ; registre S3 versionné |
| Pipeline | Tests, image dans ECR, déploiement du modèle et de l'application, vérification : [`ci-cd.yml`](.github/workflows/ci-cd.yml) |
| Modèle en service | Décrit dans [`deploy/modele.env`](deploy/modele.env) ; retour arrière par relance d'un workflow |
| Bonus A | Bascule directe entre [`v1.env`](deploy/v1.env) et [`v2.env`](deploy/v2.env) |
| Bonus B | Fine-tuning LoRA personnel dans Colab : [notebook exécuté](rendu/hotel_fine_tuning_colab.ipynb) ; rappel moyen de 43,6 % à 96 % sur 10 questions de test |

Le projet est construit à partir du kit de TP [llm-lab](https://github.com/nevermind78/llm-lab), dont la présentation suit.

---

## Kit de TP d'origine : LLM Lab — AWS Academy

Un LLM ouvert servi par Ollama sur une instance EC2, une API FastAPI, une interface web de test,
un modèle CloudFormation et un pipeline GitHub Actions (tests, image dans ECR, déploiement).
En complément, un fine-tuning LoRA et une recherche documentaire (RAG) qui spécialisent l'assistant
sur Polytechnique Sousse.

![Schéma d'ensemble : préparation, AWS, utilisation, et trajet d'une question avec le RAG](docs/architecture.svg)

## Guides

| Guide | Contenu | Où |
| --- | --- | --- |
| [Formation pas à pas sur AWS](docs/formation/README.md) | Labs 0 à 8 dans AWS Academy Learner Lab, dont le modèle spécialisé (Lab 6) et le RAG (Lab 7), puis le guide de l'enseignant. Une page par lab | AWS |
| [Évaluation](docs/evaluation/README.md) | Projet noté : repartir de zéro et refaire les labs 4 à 7, puis registre de modèles S3, déploiement des modèles par le pipeline, retour arrière, interface ; bonus : bascule directe et fine-tuning prouvé | AWS et Colab |
| [Guide local et fine-tuning](docs/guide-local-fine-tuning.md) | Faire tourner l'application sur son poste, spécialiser le modèle par LoRA, puis essayer le RAG | Poste de l'étudiant |
| [Notebook Colab : votre propre assistant](https://colab.research.google.com/github/nevermind78/llm-lab/blob/main/finetune/fine_tuning_colab.ipynb) | Entraîner un modèle LoRA sur vos propres données, le mesurer, l'exporter en GGUF dans Google Drive, pour le Lab 6 | Google Colab, carte graphique gratuite |

La formation existe aussi [en un seul fichier](docs/formation-aws-pas-a-pas.md), pour l'imprimer.

Entraîner votre propre assistant sur vos données, dans Google Colab : [![Ouvrir dans Colab](https://colab.research.google.com/assets/colab-badge.svg)](https://colab.research.google.com/github/nevermind78/llm-lab/blob/main/finetune/fine_tuning_colab.ipynb)

## Contenu du dépôt

| Chemin | Rôle | Lab |
| --- | --- | --- |
| `app/main.py` | API : `/`, `/api/health`, `/api/chat` (réponse en flux), `/api/recherche` (RAG) | 2, 7 |
| `app/static/index.html` | Interface de discussion, avec les sources des réponses | 2, 7 |
| `app/connaissances.md` | Connaissances de l'assistant : 19 passages sur le Tunis Marriott Hotel, un par paragraphe | 7 |
| `app/Dockerfile`, `docker-compose.yml` | Image de l'API, pile Ollama + API | 2, 3 |
| `tests/` | 12 tests avec un faux serveur de modèle et de faux embeddings | 5 |
| `infra/stack.yaml` | CloudFormation : groupe de sécurité + instance auto-configurée | 4 |
| `pipeline/ci-cd.yml` | Pipeline : tests, image vers ECR, déploiement, vérification. À copier dans `.github/workflows/` au lab 5 | 5 |
| `docker-compose.local.yml`, `.env.exemple` | Travail sur son propre poste | Guide local |
| `finetune/` | Données, entraînement LoRA, fusion, conversion GGUF, création du modèle Ollama, évaluation | 6, 7, guide local |
| `finetune/fine_tuning_colab.ipynb` | Le même entraînement en notebook, pour Google Colab, sur les données de l'étudiant | 6 |
| `docs/` | Guides et schéma d'ensemble | |
