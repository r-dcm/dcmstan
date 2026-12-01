# dcmstan (development version)

* dcmstan no longer depends on 'dagitty' or 'ggdag' (and therefore 'V8'). Attribute hierarchies are now parsed internally, using the same syntax as before (#18, #20).

* Attribute hierarchies with undirected edges (`--`) now give an informative error, rather than being silently accepted, and hierarchies with invalid syntax now give an informative error message.

# dcmstan 0.1.1

* Model identifiers are read-only after construction, including assignment of the existing value.

* Updated documentation for S7 updates.

# dcmstan 0.1.0

* Initial CRAN submission.
