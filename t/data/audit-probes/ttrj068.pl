sub t { my ($f, $x) = @_; $x ? "n" : $f->() } my @a = t(sub { () }, 0); my @b = t(sub { () }, 1); print scalar(@a), scalar(@b), "\n";
