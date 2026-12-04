use v5.38; use experimental 'class'; class P { field $x = 1; method x { $x } method swap($o) { my $t = $o->x; $t } } say P->new->swap(P->new);
