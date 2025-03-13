.PHONY: help deploy clean

help:  ## Display this help screen
	@echo -e "\033[1mAvailable commands:\033[0m\n"
	@grep -E '^[a-z.A-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-18s\033[0m %s\n", $$1, $$2}' | sort

deploy: render ## Copy the site to docs/ and delete temp files
	cp -rf _site/* docs/
	make clean

render: ## Render the site to _site/
	quarto render
	cp research/*pdf _site/research/

clean: ## Delete temp files
	rm -rf _site
