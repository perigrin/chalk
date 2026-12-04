use v5.38; use experimental 'class'; my $log = ""; class P { field $x :param; method note { $log .= "m$x" } } P->new(x => 1)->note; say $log;
