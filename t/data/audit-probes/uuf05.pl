use v5.38; use experimental 'class'; my $log = ""; class P { field $x :param; ADJUST { $log .= "a$x" } method x { $x } } P->new(x => 1); P->new(x => 2); say $log;
