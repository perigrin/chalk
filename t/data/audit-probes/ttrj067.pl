sub t { my ($f, $x) = @_; if ($x) { return "n" } else { return $f->() } } my @a = t(sub { () }, 0); print scalar(@a), "\n";
