my $o = { cache => {} }; sub get { my ($s, $k) = @_; return $s->{cache}{$k} //= do { $s->{n}++; uc $k } } get($o, 'a'); get($o, 'a'); print get($o, 'b'), " $o->{n}\n";
