.PHONY: render

render:
	@echo "Building website..."
	calepin compile docs
	@echo "Done."
