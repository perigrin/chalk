use v5.38; use experimental 'class'; my $t = ""; class P { ADJUST { $t .= "1" } ADJUST { $t .= "2" } } class D :isa(P) { ADJUST { $t .= "3" } } D->new; say $t;
