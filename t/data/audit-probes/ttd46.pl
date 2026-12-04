use v5.38; use experimental 'class'; my $d = 0; class P { field $x :param; ADJUST { $d += $x } } my @o = map { P->new(x => $_) } 1..3; @o = (); say $d;
