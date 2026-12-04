my $x = "ab"; my $f = sub { join(",", map { $_ // "u" } @_) }; print $f->($x, ($x =~ s/a/Q/)), "\n";
