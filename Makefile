.PHONY: help deploy clean

help:  ## Display this help screen
	@echo -e "\033[1mAvailable commands:\033[0m\n"
	@grep -E '^[a-z.A-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-18s\033[0m %s\n", $$1, $$2}' | sort

render: ## Render the site to _site/
	cp docs/CNAME ./
	rm -rf docs
	quarto render
	@if ls research/*.pdf >/dev/null 2>&1; then cp research/*.pdf _site/research/; fi
	mv _site docs
	mv CNAME docs/


dependencies: ## Install R dependencies
	Rscript -e "install.packages(unique(renv::dependencies()$$Package))"


clean: ## Delete temp files
	rm -rf _site
