my $x = "a1"; my $f = sub { join(",", map { $_ // "u" } @_) }; print $f->(($x =~ /(\d)/), ($x = "b2")), "\n";
