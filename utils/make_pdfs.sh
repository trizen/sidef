#!/bin/bash

markdown2pdf='markdown2pdf.pl'
version=26.12
js_delay=10000

which $markdown2pdf
echo $version

$markdown2pdf NUMBER_THEORY_REFERENCE.md --title="Sidef Programming Language - Number Theory Reference ($version)" 'sidef-number-theory-reference.pdf' --mathjax --js-delay=$js_delay
$markdown2pdf NUMBER_THEORY_INTRODUCTION.md --title="Sidef Programming Language - Number Theory Introduction ($version)" 'sidef-number-theory-introduction.pdf' --mathjax --js-delay=$js_delay
$markdown2pdf NUMBER_THEORY_GUIDE.md --title="Sidef Programming Language - Number Theory Guide ($version)" 'sidef-number-theory-guide.pdf' --mathjax --js-delay=$js_delay
$markdown2pdf NUMBER_THEORY_CHEATSHEET.md --title="Sidef Programming Language - Number Theory CheatSheet ($version)" 'sidef-number-theory-cheatsheet.pdf' --mathjax --js-delay=$js_delay
$markdown2pdf COMPUTATIONAL_ALGEBRA_GUIDE.md --title="Sidef Programming Language - Computational Algebra Guide ($version)" 'sidef-computational-algebra-guide.pdf' --mathjax --js-delay=$js_delay
$markdown2pdf SIDEF_ADVANCED_GUIDE.md --title="Sidef Programming Language - Advanced Guide ($version)" 'sidef-advanced-guide.pdf' --mathjax --js-delay=$js_delay
$markdown2pdf SIDEF_BEGINNER_GUIDE.md --title="Sidef Programming Language - Beginner's Guide ($version)" 'sidef-beginner-guide.pdf' --mathjax --js-delay=$js_delay
