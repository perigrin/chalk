use v5.38; use experimental 'class'; my %seen; class P { field $x :param; ADJUST { $seen{$x}++ } } P->new(x => $_) for qw(a b a); say join ",", map { "$_$seen{$_}" } sort keys %seen;
