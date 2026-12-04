use v5.38; use experimental 'class'; class P { field $x = 3; method x { $x } } my $o = P->new; say ref($o), $o isa P ? "y" : "n", builtin::blessed($o);
