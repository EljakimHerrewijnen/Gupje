# Sonar

Sonar is Gupje's default Sphinx theme. The guppy's periscope nods to
[U-Boot's submarine](https://docs.u-boot.org/en/latest/learn/logo.html).
The amber cursor and the circuit traces along the seabed connect the
illustration to the debugger.

## Build the documentation

From the repository root, in a Python virtual environment, run

```sh
python3 -m pip install -r docs/requirements.txt
make -C docs html
```

Open `docs/build/html/index.html`.

For live previews, install `sphinx-autobuild` in the same environment.
Run the following command and open <http://127.0.0.1:34343/> to see
changes to both the theme and the documentation.

```sh
make -C docs livehtml
```

## Design

- Keep the illustration on the cover. Use the guppy alone in the header and favicon.
- Use navy (`#07263b`) for the cover, teal (`#046e79`) for links on white
  and amber (`#ffbf3e`) for the cursor and primary action.
- Use a system sans serif for text and monospace for code and offsets.
  Give technical diagrams a white background in both color schemes.

The theme [inherits Sphinx's basic templates](https://www.sphinx-doc.org/en/master/development/html_themes/index.html).
Edit the cover text in the `:description:` field of `docs/source/index.rst`.
Sonar also uses it for the HTML page description. The three groups below
the cover come from the same file's navigation trees. Keep the icons in
`static/chapters.svg` in the same order.
