use v5.38; use experimental 'class'; class P { my $next = 1; field $id; ADJUST { $id = $next++ } method id { $id } } say P->new->id;
