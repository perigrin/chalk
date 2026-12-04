use v5.38; use experimental 'class'; my ($a, $b) = (0, 0); class P { ADJUST { $a++ } method m { $b++ } } P->new->m; say "$a$b";
