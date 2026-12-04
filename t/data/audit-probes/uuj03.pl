use v5.38; use experimental 'class'; our $n = 0; class P { ADJUST { $main::n++ } } P->new for 1..3; say $n;
