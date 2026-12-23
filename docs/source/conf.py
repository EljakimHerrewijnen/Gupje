# Configuration file for the Sphinx documentation builder.
#
# For the full list of built-in configuration values, see the documentation:
# https://www.sphinx-doc.org/en/master/usage/configuration.html

# -- Project information -----------------------------------------------------
# https://www.sphinx-doc.org/en/master/usage/configuration.html#project-information

from pathlib import Path

project = 'Gupje'
copyright = '2024, Eljakim'
author = 'Eljakim'

# -- General configuration ---------------------------------------------------
# https://www.sphinx-doc.org/en/master/usage/configuration.html#general-configuration

extensions = [
    'myst_parser',
    'sphinx.ext.todo',
    'sphinxcontrib.confluencebuilder',
    'sphinxcontrib.drawio',
    'sphinx_copybutton',
]

templates_path = ['_templates']
# Sphinx also publishes pages outside the toctree. Limit only the target section.
public_targets = {'rpi4.rst', 'nvidia_shield.rst'}
exclude_patterns = [
    page.as_posix() for page in Path('targets').iterdir()
    if page.name not in public_targets
]

# -- Options for HTML output -------------------------------------------------
# https://www.sphinx-doc.org/en/master/usage/configuration.html#options-for-html-output

html_theme_path = ['../themes']
html_theme = 'sonar'
html_title = 'Gupje documentation'
html_theme_options = {'repository': 'https://github.com/EljakimHerrewijnen/Gupje'}
