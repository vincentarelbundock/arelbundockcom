.PHONY: render

render:
	@echo "Building website..."
	calepin website -o docs
	@echo "Done."
