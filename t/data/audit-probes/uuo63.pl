use v5.38; use experimental 'class'; my @log; class P { ADJUST { push @log, "a" } method m { push @log, "m" } } P->new->m; say "@log";
