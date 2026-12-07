.PHONY: check
# Diffing against the empty tree, not HEAD, checks committed files too, not only uncommitted edits.
check:
	git diff --check $$(git hash-object -t tree /dev/null)
