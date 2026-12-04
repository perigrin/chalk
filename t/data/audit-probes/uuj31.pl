use v5.38; use experimental 'class'; my $g = 0; sub note { $g += shift } class P { ADJUST { main::note(5) } } P->new; P->new; say $g;
