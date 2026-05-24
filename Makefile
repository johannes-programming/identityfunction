.ONESHELL:
.NOTPARALLEL:
.PHONY: all add amend beautiful beautiful-other beautiful-py beautiful-toml black build canonicalize clean commit commit-version dist echo isort jacobus jacobus-other jacobus-py jacobus-toml logs make-identityfunction py311 py312 py313 py314 py315 pypi pyproject-fmt rebase reset ruff ruff-unsafe test test-version toml-sorted upload version
SHELL := /bin/zsh
.SHELLFLAGS := -ec

all: beautiful
	$(MAKE) commit-version;

add:
	git add -A;

amend: add
	git commit --amend --no-edit;

beautiful: beautiful-other beautiful-py beautiful-toml

beautiful-other: jacobus-other

beautiful-py: jacobus-py ruff

beautiful-toml: canonicalize toml-sorted pyproject-fmt

black: make-identityfunction
	conda run -n make-identityfunction pip install 'black<26,>=24.5' >/dev/null;
	conda run -n make-identityfunction black --line-length=79 . ;

build: beautiful make-identityfunction
	conda run -n make-identityfunction pip install 'build<2,>=1.3' >/dev/null;
	conda run -n make-identityfunction python -m build >/dev/null;

canonicalize: make-identityfunction
	conda run -n make-identityfunction pip install -e make/toml-utils >/dev/null;
	conda run -n make-identityfunction python -m toml_utils canonicalize -- '**/pyproject.toml' ;

clean:
	rm -fr 'dist/';
	rm -fr 'logs/';

commit: add
	git commit --allow-empty $(PARAMS);

commit-version: add make-identityfunction
	conda run -n make-identityfunction pip install -e make/toml-utils >/dev/null;
	git commit --allow-empty "$$(conda run -n make-identityfunction python -m toml_utils get @make/toml-get.txt)";

dist: clean build

echo:
	echo $(PARAMS);

isort: make-identityfunction
	conda run -n make-identityfunction pip install 'isort<7,>=6.0' >/dev/null;
	conda run -n make-identityfunction isort . ;

jacobus: jacobus-other jacobus-py jacobus-toml

jacobus-other: make-identityfunction
	conda run -n make-identityfunction pip install 'jacobus<3,>=2.5' >/dev/null;
	conda run -n make-identityfunction python -m jacobus @make/jacobus-double.txt;
	conda run -n make-identityfunction python -m jacobus @make/jacobus-empty.txt;
	cat make/manifest.txt >> MANIFEST.in;
	conda run -n make-identityfunction python -m jacobus @make/jacobus-sort.txt;
	conda run -n make-identityfunction python -m jacobus @make/jacobus-other-indent.txt;

jacobus-py: make-identityfunction
	conda run -n make-identityfunction pip install 'jacobus<3,>=2.5' >/dev/null;
	conda run -n make-identityfunction python -m jacobus @make/jacobus-py.txt;

jacobus-toml: make-identityfunction
	conda run -n make-identityfunction pip install 'jacobus<3,>=2.5' >/dev/null;
	conda run -n make-identityfunction python -m jacobus @make/jacobus-toml.txt;

logs:
	mkdir -p logs/;

make-identityfunction:
	conda run -n base python make/env.py --python=3.11 -- make-identityfunction;

py311:
	conda run -n base python make/env.py --python=3.11 -- py311;

py312:
	conda run -n base python make/env.py --python=3.12 -- py312;

py313:
	conda run -n base python make/env.py --python=3.13 -- py313;

py314:
	conda run -n base python make/env.py --python=3.14 -- py314;

py315:
	conda run -n base python make/env.py --python=3.15 -- py315;

pypi: dist
	$(MAKE) upload;

pyproject-fmt: logs make-identityfunction
	conda run -n make-identityfunction pip install "filelisting<3,>=2.0";
	conda run -n make-identityfunction pip install "pyproject-fmt<3,>=2.30";
	conda run -n make-identityfunction filelisting -- '**/pyproject.toml' >logs/pyproject.txt;
	conda run -n make-identityfunction pyproject-fmt -- $${(f)"$$(<logs/pyproject.txt)"} >logs/pyproject-fmt.out.txt 2>logs/pyproject-fmt.err.txt || conda run -n make-identityfunction pyproject-fmt --check -- $${(f)"$$(<logs/pyproject.txt)"};

rebase:
	git rebase --empty=drop --interactive $(PARAMS);

reset:
	git reset HEAD~1;

ruff: make-identityfunction logs
	conda run -n make-identityfunction python -m pip install "ruff<1,>=0.17";
	conda run -n make-identityfunction ruff check --fix --exit-zero . >/dev/null 2>/dev/null || true;
	conda run -n make-identityfunction ruff format . >/dev/null 2>/dev/null || true;

ruff-unsafe: make-identityfunction
	conda run -n make-identityfunction ruff check --fix --unsafe-fixes .;

test: IGNORE_FAILURE := || true
test-version: IGNORE_FAILURE :=

test test-version: dist make-identityfunction logs
	conda run -n make-identityfunction python -m pip install "ruff<1,>=0.17";
	conda run -n make-identityfunction ruff check --no-fix --exit-zero . >logs/ruff-check.out.txt 2>logs/ruff-check.err.txt $(IGNORE_FAILURE);
	conda run -n make-identityfunction ruff format --check . >logs/ruff-format.out.txt 2>logs/ruff-format.err.txt $(IGNORE_FAILURE);
	conda run -n make-identityfunction pip install "style-checker<0.3,>=0.2.46";
	conda run -n make-identityfunction python -m style_checker -- "**/*.py" > logs/style.out.txt 2> logs/style.err.txt $(IGNORE_FAILURE);
	conda run -n base python make/env.py --python=3.11 --recreate -- mypy-identityfunction >/dev/null;
	conda run -n mypy-identityfunction pip install dist/*.tar.gz >/dev/null;
	conda run -n mypy-identityfunction python run_introspection.py > logs/introspection.out.txt 2> logs/introspection.err.txt $(IGNORE_FAILURE);
	conda run -n mypy-identityfunction pip install "mypy<3,>=2.4" >/dev/null;
	conda run -n mypy-identityfunction python -m mypy --strict -p identityfunction > logs/mypy-pkg.out.txt 2> logs/mypy-pkg.err.txt $(IGNORE_FAILURE);
	conda run -n mypy-identityfunction python -m mypy --exclude build --exclude dist --exclude make --strict . > logs/mypy-dir.out.txt 2> logs/mypy-dir.err.txt $(IGNORE_FAILURE);
	conda run -n make-identityfunction pip install "mypy<3,>=2.4" >/dev/null;
	conda run -n make-identityfunction python -m mypy --strict -- make > logs/mypy-make.out.txt 2> logs/mypy-make.err.txt $(IGNORE_FAILURE);
	conda run -n base python make/env.py --python=3.11 --recreate tests-identityfunction >/dev/null;
	conda run -n tests-identityfunction pip install dist/*.tar.gz >/dev/null;
	conda run -n tests-identityfunction python run_tests.py > logs/tests.out.txt 2> logs/tests.err.txt $(IGNORE_FAILURE);

toml-sorted: make-identityfunction
	conda run -n make-identityfunction pip install -e make/toml-utils >/dev/null;
	conda run -n make-identityfunction python -m toml_utils sort @make/toml-sorted-all.txt;
	conda run -n make-identityfunction python -m toml_utils sort @make/toml-sorted-cfg.txt;
	conda run -n make-identityfunction python -m toml_utils sort @make/toml-sorted-pyproject.txt;
	conda run -n make-identityfunction python -m toml_utils sort @make/toml-sorted-testdata.txt;

upload: make-identityfunction
	conda run -n make-identityfunction pip install 'twine<7,>=5.2' >/dev/null;
	conda run -n make-identityfunction twine upload 'dist/*';

version:
	$(MAKE) test-version;
	$(MAKE) commit-version;
	$(MAKE) upload;
