# Hier erstellt ihr alle Befehle damit die komplette Entwicklungsumgebung, installiert und gestartet werden kann
# Die einzelnen Schrite um die Anwedungen zu starten findet ihr im README.md

test:
	cd backend && mvn test

.PHONY: eslint checkstyle pmd spotbugs

eslint: frontend/node_modules
	cd frontend && npm run lint

frontend/node_modules: frontend/package-lock.json frontend/package.json
	cd frontend && npm ci

checkstyle:
	cd backend && mvn checkstyle:check

pmd:
	cd backend && mvn pmd:check

spotbugs:
	cd backend && mvn compile spotbugs:check

clean:
	cd backend && mvn clean

coverage:
	cd backend && mvn "-Dmaven.repo.local=E:/DevCache/repository" verify
	cd backend && mvn "-Dmaven.repo.local=E:/DevCache/repository" dependency:copy-dependencies "-DoutputDirectory=target/dependency"

linting: coverage
	docker run --rm --network sonar-net -e SONAR_HOST_URL=http://sonarqube:9000 -e SONAR_TOKEN -v "$(CURDIR):/usr/src" sonarsource/sonar-scanner-cli

.PHONY: docker

docker:
	docker build -t grade-compass-backend:latest ./backend

.PHONY: docker-clean
docker-clean:
	docker rm -f notenkompass-backend
	docker compose -f backend/compose.yaml down
	docker rmi grade-compass-backend:latest
