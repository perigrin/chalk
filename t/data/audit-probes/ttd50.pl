use v5.38; use experimental 'class'; my $n = 0; class P { ADJUST { $n = $n + 1 } } for my $i (1..2) { P->new; say $n }
