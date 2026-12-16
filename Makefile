up: 
	bundle exec jekyll serve --future --livereload --trace

up-prod:
	bundle exec jekyll serve

upgrade:
	bundle update

talk-pages:  ## fetch missing slide covers, then regenerate talk/ from _data/talk_catalogue.yml and _data/talks.yml (run after adding a talk or a delivery)
	ruby scripts/fetch_slide_covers.rb
	ruby scripts/generate_talk_pages.rb

upgrade-ruby:
	@echo "Fetching GitHub Pages Ruby version..."
	@curl -s https://pages.github.com/versions.json | grep -o '"ruby":"[^"]*"' | cut -d'"' -f4 > .ruby-version
	@echo "Updated .ruby-version to $$(cat .ruby-version)"
	@echo "Installing Ruby (this takes several minutes)..."
	rbenv install --skip-existing

upgrade-all: upgrade-ruby upgrade

draft:  ## push current branch to the private drafts repo
	git push private HEAD

draft-all:  ## back up all branches to the private drafts repo
	git push private --all

rebase:  ## rebase current draft branch onto latest master
	git fetch origin master:master
	git rebase master
