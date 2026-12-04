use v5.38; use experimental 'class'; my $n = 0; class P { ADJUST { $n++ } } my $o = P->new; my $m = $n; P->new; say "$m$n";
