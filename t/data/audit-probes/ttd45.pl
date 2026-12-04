use v5.38; use experimental 'class'; my $d = 0; class P { method DESTROY { $d++ } } { my $o = P->new; } say $d;
