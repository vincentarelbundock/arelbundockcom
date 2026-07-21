.PHONY: render

render:
	@echo "Building website..."
	uv run calepin compile docs
	@echo "Done."
