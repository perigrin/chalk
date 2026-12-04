use v5.38; use experimental 'class'; class P { field $cb; ADJUST { $cb = sub { "cb" . shift } } method call($x) { $cb->($x) } } say P->new->call(3);
