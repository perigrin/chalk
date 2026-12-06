sub t { my ($f, $x) = @_; $x ? "n" : $f->() } my @a = t(sub { () }, 0); print scalar(@a), "\n";
