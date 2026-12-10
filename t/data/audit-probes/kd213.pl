my $b = { depth => 0 }; sub f { my ($n) = @_; local $b->{depth} = ($b->{depth} // 0) + 1; return $n ? f($n - 1) : $b->{depth} } print f(3), " $b->{depth}\n";
