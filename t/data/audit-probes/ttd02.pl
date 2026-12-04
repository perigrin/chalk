use v5.38; use experimental 'class'; my @log; class P { field $x :param; ADJUST { push @log, "a$x" } method x { push @log, "m"; $x } } P->new(x => 1)->x; say "@log";
