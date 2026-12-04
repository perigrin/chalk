my @a = (1, 5); my $f = sub { join(",", @_) }; print $f->($a[0], (@a[0, 1] = @a[1, 0])), "\n";
