# CHECKERS
.PHONY: checkers 



# Check the project code security with bandit
check-security:
	uv run bandit --recursive --configfile=pyproject.toml src/


# Run all the checkers
checkers: check-security 
