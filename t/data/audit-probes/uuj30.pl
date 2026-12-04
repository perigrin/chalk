use v5.38; use experimental 'class'; my $out = ""; class P { field $x :param; ADJUST { $out .= ref($self) . $x } } class D :isa(P) { } D->new(x => 1); say $out;
