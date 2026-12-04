use v5.38; use experimental 'class'; my %seen; class P { field $k :param; ADJUST { $seen{$k}++ } } P->new(k => "a") for 1..2; say $seen{a};
