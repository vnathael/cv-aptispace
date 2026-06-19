.PHONY: build docker-build docker-run clean help

# Target build: compile CV using Pandoc + Weasyprint
build:
	pandoc --template=template.html --css=style.css --pdf-engine=weasyprint -o cv.pdf cv.md

# Target docker-build: build the docker image
docker-build:
	docker build -t cv-builder .

# Target docker-run: run the docker container mounting the current directory to export cv.pdf
docker-run:
	docker run --rm -v "$$(pwd)":/cv cv-builder

# Target clean: remove the generated pdf
clean:
	rm -f cv.pdf

# Target help: show available commands
help:
	@echo "Commandes disponibles :"
	@echo "  make build         - Générer le CV en PDF localement avec Pandoc et WeasyPrint"
	@echo "  make docker-build  - Construire l'image Docker 'cv-builder'"
	@echo "  make docker-run    - Compiler le CV via le container Docker et exporter cv.pdf"
	@echo "  make clean         - Supprimer le fichier cv.pdf généré"
	@echo "  make help          - Afficher cette aide"
