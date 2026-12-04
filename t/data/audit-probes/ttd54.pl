use v5.38; use experimental 'class'; my $s = "x"; class P { field $f :param; ADJUST { $s = "$s$f" } } P->new(f => "a"); P->new(f => "b"); say $s;
