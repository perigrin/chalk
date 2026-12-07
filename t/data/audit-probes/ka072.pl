use v5.38; use experimental 'class'; class G { field $k :param; method adder { return sub ($x) { $x + $k } } } my $f = G->new(k => 5)->adder; say $f->(1), $f->(2);
