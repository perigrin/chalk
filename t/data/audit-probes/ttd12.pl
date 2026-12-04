use v5.38; use experimental 'class'; my $n = 0; class B1 { ADJUST { $n .= "b" } } class D1 :isa(B1) { ADJUST { $n .= "d" } } D1->new; say $n;
